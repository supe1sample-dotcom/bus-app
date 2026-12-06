import 'package:flutter/foundation.dart';

import '../data/dummy_data/bus_dummy_data.dart';
import '../data/local_storage/local_storage_service.dart';
import '../models/attendance_record.dart';
import '../models/bus_stop.dart';
import '../models/pending_sync_action.dart';
import '../models/route.dart';
import '../models/student.dart';
import '../models/trip.dart';
import 'sync_controller.dart';

enum AttendanceFilterOption {
  all('All'),
  pending('Pending'),
  boarded('Boarded'),
  deboarded('Deboarded'),
  absent('Absent');

  const AttendanceFilterOption(this.label);
  final String label;
}

class StopAttendanceGroup {
  const StopAttendanceGroup({
    required this.stop,
    required this.totalAtStop,
    required this.pendingAtStop,
    required this.boardedAtStop,
    required this.deboardedAtStop,
    required this.absentAtStop,
    required this.visibleStudents,
  });

  final BusStop stop;
  final int totalAtStop;
  final int pendingAtStop;
  final int boardedAtStop;
  final int deboardedAtStop;
  final int absentAtStop;
  final List<Student> visibleStudents;
}

class LastRecordedAttendanceEvent {
  const LastRecordedAttendanceEvent({
    required this.studentId,
    required this.studentName,
    required this.actionType,
    required this.timestamp,
  });

  final String studentId;
  final String studentName;
  final AttendanceActionType actionType;
  final DateTime timestamp;
}

class AttendanceActionResult {
  const AttendanceActionResult({
    required this.success,
    required this.message,
    this.canOfferUndo = false,
    this.studentId,
  });

  final bool success;
  final String message;
  final bool canOfferUndo;
  final String? studentId;
}

class AttendanceController extends ChangeNotifier {
  AttendanceController({
    required LocalStorageService storage,
    required SyncController syncController,
    Duration actionProcessingDelay = const Duration(milliseconds: 90),
  })  : _storage = storage,
        _syncController = syncController,
        _actionProcessingDelay = actionProcessingDelay;

  final LocalStorageService _storage;
  final SyncController _syncController;
  final Duration _actionProcessingDelay;

  final List<Student> _students = BusDummyData.students;
  final BusRoute _route = BusDummyData.assignedRoute;

  Map<String, AttendanceRecord> _records = {};
  List<String> _globalUndoOrder = [];
  final Set<String> _processingStudentIds = {};

  String _searchQuery = '';
  AttendanceFilterOption _filter = AttendanceFilterOption.all;
  int _actionCounter = 100;

  List<Student> get students => _students;
  String get searchQuery => _searchQuery;
  AttendanceFilterOption get filter => _filter;
  bool get hasInFlightActions => _processingStudentIds.isNotEmpty;
  bool isStudentProcessing(String studentId) =>
      _processingStudentIds.contains(studentId);
  bool get canUndoLastGlobal => _globalUndoOrder.isNotEmpty;

  AttendanceRecord recordFor(String studentId, {String? tripId}) {
    return _records[studentId] ??
        AttendanceRecord(
          studentId: studentId,
          tripId: tripId ?? '',
          status: AttendanceStatus.pending,
        );
  }

  LastRecordedAttendanceEvent? get lastRecordedEvent {
    AttendanceAction? latest;
    for (final record in _records.values) {
      if (record.history.isEmpty) continue;
      final candidate = record.history.last;
      if (latest == null ||
          candidate.actionTimestamp.isAfter(latest.actionTimestamp)) {
        latest = candidate;
      }
    }
    if (latest == null) return null;
    final student = _students.firstWhere(
      (s) => s.id == latest!.studentId,
      orElse: () => _students.first,
    );
    return LastRecordedAttendanceEvent(
      studentId: student.id,
      studentName: student.name,
      actionType: latest.actionType,
      timestamp: latest.actionTimestamp,
    );
  }

  TripSummarySnapshot get summary {
    int boarded = 0;
    int deboarded = 0;
    int absent = 0;
    int pending = 0;

    for (final student in _students) {
      final status = recordFor(student.id).status;
      switch (status) {
        case AttendanceStatus.boarded:
          boarded++;
        case AttendanceStatus.deboarded:
          deboarded++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.pending:
          pending++;
      }
    }

    return TripSummarySnapshot(
      totalStudents: _students.length,
      boardedCount: boarded,
      deboardedCount: deboarded,
      absentCount: absent,
      pendingCount: pending,
    );
  }

  List<Student> get pendingStudents {
    return _students
        .where((s) => recordFor(s.id).status == AttendanceStatus.pending)
        .toList();
  }

  List<StopAttendanceGroup> groupedStudents({
    required TripDirection direction,
  }) {
    final orderedStops = _route.orderedStopsFor(direction);
    final query = _searchQuery.trim().toLowerCase();

    final List<StopAttendanceGroup> groups = [];
    for (final stop in orderedStops) {
      final stopStudents =
          _students.where((s) => s.stopId == stop.id).toList();

      int pendingCount = 0;
      int boardedCount = 0;
      int deboardedCount = 0;
      int absentCount = 0;

      final List<Student> visible = [];
      for (final student in stopStudents) {
        final status = recordFor(student.id).status;
        switch (status) {
          case AttendanceStatus.pending:
            pendingCount++;
          case AttendanceStatus.boarded:
            boardedCount++;
          case AttendanceStatus.deboarded:
            deboardedCount++;
          case AttendanceStatus.absent:
            absentCount++;
        }

        final matchesQuery = query.isEmpty ||
            student.name.toLowerCase().contains(query) ||
            student.id.toLowerCase().contains(query);

        final matchesFilter = switch (_filter) {
          AttendanceFilterOption.all => true,
          AttendanceFilterOption.pending => status == AttendanceStatus.pending,
          AttendanceFilterOption.boarded => status == AttendanceStatus.boarded,
          AttendanceFilterOption.deboarded =>
            status == AttendanceStatus.deboarded,
          AttendanceFilterOption.absent => status == AttendanceStatus.absent,
        };

        if (matchesQuery && matchesFilter) {
          visible.add(student);
        }
      }

      if (visible.isNotEmpty) {
        groups.add(
          StopAttendanceGroup(
            stop: stop,
            totalAtStop: stopStudents.length,
            pendingAtStop: pendingCount,
            boardedAtStop: boardedCount,
            deboardedAtStop: deboardedCount,
            absentAtStop: absentCount,
            visibleStudents: visible,
          ),
        );
      }
    }

    return groups;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(AttendanceFilterOption option) {
    if (_filter == option) return;
    _filter = option;
    notifyListeners();
  }

  Future<void> hydrateForTrip(Trip? activeTrip) async {
    final stored = await _storage.readJson(StorageKeys.attendanceRecords);
    final storedUndo = await _storage.readJson(StorageKeys.globalUndoOrder);

    if (stored is Map<String, dynamic> && stored.isNotEmpty) {
      final parsed = <String, AttendanceRecord>{};
      for (final entry in stored.entries) {
        parsed[entry.key] = AttendanceRecord.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
      _records = parsed;
      _globalUndoOrder = (storedUndo as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();
    } else if (activeTrip != null) {
      _records = BusDummyData.createInitialAttendanceRecords(activeTrip.id);
      _globalUndoOrder = List<String>.from(BusDummyData.initialUndoOrder());
      await _persist();
    } else {
      _records = {};
      _globalUndoOrder = [];
    }
    notifyListeners();
  }

  Future<void> initializeFreshTrip(String tripId) async {
    _records = {
      for (final student in _students)
        student.id: AttendanceRecord(
          studentId: student.id,
          tripId: tripId,
          status: AttendanceStatus.pending,
        ),
    };
    _globalUndoOrder = [];
    _searchQuery = '';
    _filter = AttendanceFilterOption.all;
    await _persist();
    notifyListeners();
  }

  Future<AttendanceActionResult> recordAction({
    required Trip? activeTrip,
    required Student student,
    required AttendanceActionType actionType,
    bool simulateSyncFailureOnce = false,
  }) async {
    if (activeTrip == null || !activeTrip.isRunning) {
      return const AttendanceActionResult(
        success: false,
        message: 'Attendance edits are disabled because no trip is active.',
      );
    }

    if (_processingStudentIds.contains(student.id)) {
      return const AttendanceActionResult(
        success: false,
        message: 'Please wait — action already in progress.',
      );
    }

    final current = recordFor(student.id, tripId: activeTrip.id);
    final validationError = _validateTransition(current.status, actionType);
    if (validationError != null) {
      return AttendanceActionResult(
        success: false,
        message: validationError,
      );
    }

    _processingStudentIds.add(student.id);
    notifyListeners();

    if (_actionProcessingDelay > Duration.zero) {
      await Future<void>.delayed(_actionProcessingDelay);
    }

    final now = DateTime.now();
    _actionCounter++;
    final actionId = 'ACT-${student.id}-$_actionCounter-${now.microsecondsSinceEpoch}';
    final newStatus = actionType.toStatus();

    final action = AttendanceAction(
      id: actionId,
      tripId: activeTrip.id,
      studentId: student.id,
      previousStatus: current.status,
      previousLastActionType: current.lastActionType,
      previousTimestamp: current.lastActionTimestamp,
      actionType: actionType,
      newStatus: newStatus,
      actionTimestamp: now,
    );

    _records[student.id] = current.copyWith(
      status: newStatus,
      lastActionType: actionType,
      lastActionTimestamp: now,
      history: [...current.history, action],
    );
    _globalUndoOrder.add(student.id);

    _processingStudentIds.remove(student.id);
    await _persist();

    await _syncController.enqueueAction(
      PendingSyncAction(
        id: 'SYNC-$actionId',
        idempotencyKey: '${activeTrip.id}_${student.id}_$actionId',
        tripId: activeTrip.id,
        tripDirection: activeTrip.direction,
        studentId: student.id,
        studentName: student.name,
        actionType: actionType,
        capturedAt: now,
        simulateFailureOnce: simulateSyncFailureOnce,
      ),
    );

    notifyListeners();
    return AttendanceActionResult(
      success: true,
      canOfferUndo: true,
      studentId: student.id,
      message: '${student.name} marked ${actionType.label}.',
    );
  }

  Future<AttendanceActionResult> undoLastAction({
    required Trip? activeTrip,
    String? studentId,
  }) async {
    if (activeTrip == null || !activeTrip.isRunning) {
      return const AttendanceActionResult(
        success: false,
        message: 'Cannot undo attendance after trip completion.',
      );
    }

    final targetStudentId =
        studentId ?? (_globalUndoOrder.isNotEmpty ? _globalUndoOrder.last : null);
    if (targetStudentId == null) {
      return const AttendanceActionResult(
        success: false,
        message: 'No recent attendance action to undo.',
      );
    }

    if (_processingStudentIds.contains(targetStudentId)) {
      return const AttendanceActionResult(
        success: false,
        message: 'Action in progress for this student. Please wait.',
      );
    }

    final record = _records[targetStudentId];
    if (record == null || record.history.isEmpty) {
      return const AttendanceActionResult(
        success: false,
        message: 'No action history available to restore.',
      );
    }

    final lastAction = record.history.last;
    final remainingHistory = List<AttendanceAction>.from(record.history)
      ..removeLast();

    _records[targetStudentId] = AttendanceRecord(
      studentId: record.studentId,
      tripId: record.tripId,
      status: lastAction.previousStatus,
      lastActionType: lastAction.previousLastActionType,
      lastActionTimestamp: lastAction.previousTimestamp,
      history: remainingHistory,
    );

    final undoIdx = _globalUndoOrder.lastIndexOf(targetStudentId);
    if (undoIdx != -1) {
      _globalUndoOrder.removeAt(undoIdx);
    }

    await _persist();

    // Remove the corresponding unsynchronised entry if still queued locally.
    await _syncController.removeActionByIdempotencyKey(
      '${lastAction.tripId}_${lastAction.studentId}_${lastAction.id}',
    );

    final student = _students.firstWhere(
      (s) => s.id == targetStudentId,
      orElse: () => _students.first,
    );

    notifyListeners();
    return AttendanceActionResult(
      success: true,
      studentId: targetStudentId,
      message:
          'Undid ${lastAction.actionType.label} for ${student.name} (restored ${lastAction.previousStatus.label}).',
    );
  }

  String? _validateTransition(
    AttendanceStatus current,
    AttendanceActionType nextAction,
  ) {
    switch (nextAction) {
      case AttendanceActionType.boarded:
        if (current == AttendanceStatus.boarded) {
          return 'Student is already marked Boarded.';
        }
        if (current == AttendanceStatus.deboarded) {
          return 'Student is already Deboarded. Tap Undo to reverse.';
        }
        if (current == AttendanceStatus.absent) {
          return 'Student is marked Absent. Use Undo first to change status.';
        }
        return null;
      case AttendanceActionType.deboarded:
        if (current == AttendanceStatus.deboarded) {
          return 'Student is already marked Deboarded.';
        }
        if (current != AttendanceStatus.boarded) {
          return 'Student must be marked Boarded before Deboarded.';
        }
        return null;
      case AttendanceActionType.absent:
        if (current == AttendanceStatus.absent) {
          return 'Student is already marked Absent.';
        }
        if (current == AttendanceStatus.boarded ||
            current == AttendanceStatus.deboarded) {
          return 'Cannot mark Absent while student has Boarded/Deboarded status. Use Undo first.';
        }
        return null;
    }
  }

  Future<void> _persist() async {
    final encoded = <String, dynamic>{
      for (final entry in _records.entries) entry.key: entry.value.toJson(),
    };
    await _storage.writeJson(StorageKeys.attendanceRecords, encoded);
    await _storage.writeJson(StorageKeys.globalUndoOrder, _globalUndoOrder);
  }
}
