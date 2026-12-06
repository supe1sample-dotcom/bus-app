import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/dummy_data/bus_dummy_data.dart';
import '../data/local_storage/local_storage_service.dart';
import '../models/bus.dart';
import '../models/route.dart';
import '../models/trip.dart';
import 'attendance_controller.dart';

class TripOperationResult {
  const TripOperationResult({
    required this.success,
    required this.message,
    this.completedTrip,
  });

  final bool success;
  final String message;
  final Trip? completedTrip;
}

class TripController extends ChangeNotifier {
  TripController({
    required LocalStorageService storage,
    required AttendanceController attendanceController,
    bool enableElapsedTicker = true,
  })  : _storage = storage,
        _attendanceController = attendanceController,
        _enableElapsedTicker = enableElapsedTicker;

  final LocalStorageService _storage;
  final AttendanceController _attendanceController;
  final bool _enableElapsedTicker;

  Trip? _activeTrip;
  List<Trip> _tripHistory = [];
  TripDirection _selectedDirectionForNewTrip = TripDirection.drop;
  TripDirection? _historyDirectionFilter;
  bool _isTransitioning = false;
  Timer? _elapsedTicker;
  int _tripCounter = 200;

  Trip? get activeTrip => _activeTrip;
  List<Trip> get tripHistory => List.unmodifiable(_tripHistory);
  TripDirection get selectedDirectionForNewTrip =>
      _selectedDirectionForNewTrip;
  TripDirection? get historyDirectionFilter => _historyDirectionFilter;
  bool get hasActiveRunningTrip => _activeTrip?.isRunning ?? false;

  BusOperationalStatus get busStatus {
    if (_activeTrip == null) return BusOperationalStatus.notStarted;
    switch (_activeTrip!.status) {
      case TripStatus.notStarted:
        return BusOperationalStatus.notStarted;
      case TripStatus.running:
        return BusOperationalStatus.running;
      case TripStatus.completed:
        return BusOperationalStatus.completed;
    }
  }

  List<Trip> get filteredTripHistory {
    if (_historyDirectionFilter == null) return tripHistory;
    return _tripHistory
        .where((trip) => trip.direction == _historyDirectionFilter)
        .toList();
  }

  Future<void> hydrate() async {
    final storedTrip = await _storage.readJson(StorageKeys.activeTrip);
    if (storedTrip is Map<String, dynamic>) {
      _activeTrip = Trip.fromJson(storedTrip);
    } else if (storedTrip == null) {
      // First-launch initial state per user choice: Active Running trip with mixed statuses.
      _activeTrip = BusDummyData.createInitialActiveTrip();
      await _storage.writeJson(
        StorageKeys.activeTrip,
        _activeTrip!.toJson(),
      );
    }

    final storedHistory = await _storage.readJson(StorageKeys.tripHistory);
    if (storedHistory is List<dynamic>) {
      _tripHistory = storedHistory
          .map((e) => Trip.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      _tripHistory = BusDummyData.createInitialTripHistory();
      await _persistHistory();
    }

    await _attendanceController.hydrateForTrip(_activeTrip);

    if (_activeTrip?.isRunning ?? false) {
      // Next trip after a running Pickup defaults to Drop for convenience.
      _selectedDirectionForNewTrip =
          _activeTrip!.direction == TripDirection.pickup
              ? TripDirection.drop
              : TripDirection.pickup;
      _startTickerIfEnabled();
    }
    notifyListeners();
  }

  void setSelectedDirectionForNewTrip(TripDirection direction) {
    if (_selectedDirectionForNewTrip == direction) return;
    _selectedDirectionForNewTrip = direction;
    notifyListeners();
  }

  void setHistoryDirectionFilter(TripDirection? direction) {
    if (_historyDirectionFilter == direction) return;
    _historyDirectionFilter = direction;
    notifyListeners();
  }

  Future<TripOperationResult> startTrip({TripDirection? direction}) async {
    if (_isTransitioning) {
      return const TripOperationResult(
        success: false,
        message: 'Trip start is already in progress.',
      );
    }
    if (hasActiveRunningTrip) {
      return const TripOperationResult(
        success: false,
        message:
            'A trip is already active on BUS-04. End the current trip before starting another.',
      );
    }

    _isTransitioning = true;
    final chosenDirection = direction ?? _selectedDirectionForNewTrip;
    final now = DateTime.now();
    _tripCounter++;

    final newTrip = Trip(
      id: 'TRP-${now.millisecondsSinceEpoch}-$_tripCounter',
      busId: BusDummyData.assignedBus.id,
      busNumber: BusDummyData.assignedBus.busNumber,
      routeId: BusDummyData.assignedRoute.id,
      routeName: BusDummyData.assignedRoute.name,
      direction: chosenDirection,
      tripDate: DateTime(now.year, now.month, now.day),
      status: TripStatus.running,
      startTime: now,
    );

    _activeTrip = newTrip;
    await _storage.writeJson(StorageKeys.activeTrip, newTrip.toJson());
    await _attendanceController.initializeFreshTrip(newTrip.id);
    _startTickerIfEnabled();

    _isTransitioning = false;
    notifyListeners();
    return TripOperationResult(
      success: true,
      message: '${chosenDirection.label} trip started on ${newTrip.busNumber}.',
    );
  }

  Future<TripOperationResult> endTrip() async {
    if (_isTransitioning) {
      return const TripOperationResult(
        success: false,
        message: 'Trip completion is already in progress.',
      );
    }

    if (_activeTrip == null || !_activeTrip!.isRunning) {
      return const TripOperationResult(
        success: false,
        message: 'No active running trip to end. Completed trips are locked.',
      );
    }

    if (_attendanceController.hasInFlightActions) {
      return const TripOperationResult(
        success: false,
        message:
            'Cannot end trip while attendance actions are being processed. Please wait a moment.',
      );
    }

    _isTransitioning = true;
    _stopTicker();

    final now = DateTime.now();
    // Preserve exact attendance snapshot; never mark pending students absent.
    final finalSummary = _attendanceController.summary;
    final completedTrip = _activeTrip!.copyWith(
      status: TripStatus.completed,
      endTime: now,
      summary: finalSummary,
    );

    _activeTrip = completedTrip;
    _tripHistory = [completedTrip, ..._tripHistory];
    _selectedDirectionForNewTrip =
        completedTrip.direction == TripDirection.pickup
            ? TripDirection.drop
            : TripDirection.pickup;

    await _storage.writeJson(StorageKeys.activeTrip, completedTrip.toJson());
    await _persistHistory();

    _isTransitioning = false;
    notifyListeners();

    return TripOperationResult(
      success: true,
      completedTrip: completedTrip,
      message: '${completedTrip.direction.label} trip completed.',
    );
  }

  void _startTickerIfEnabled() {
    if (!_enableElapsedTicker) return;
    _elapsedTicker?.cancel();
    _elapsedTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (hasActiveRunningTrip) {
        notifyListeners();
      }
    });
  }

  void _stopTicker() {
    _elapsedTicker?.cancel();
    _elapsedTicker = null;
  }

  Future<void> _persistHistory() async {
    await _storage.writeJson(
      StorageKeys.tripHistory,
      _tripHistory.map((e) => e.toJson()).toList(),
    );
  }

  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }
}
