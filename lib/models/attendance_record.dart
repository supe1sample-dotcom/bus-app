enum AttendanceStatus {
  pending('Pending'),
  boarded('Boarded'),
  deboarded('Deboarded'),
  absent('Absent');

  const AttendanceStatus(this.label);
  final String label;

  static AttendanceStatus fromName(String? value) {
    return AttendanceStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AttendanceStatus.pending,
    );
  }
}

enum AttendanceActionType {
  boarded('Boarded'),
  deboarded('Deboarded'),
  absent('Absent');

  const AttendanceActionType(this.label);
  final String label;

  AttendanceStatus toStatus() {
    switch (this) {
      case AttendanceActionType.boarded:
        return AttendanceStatus.boarded;
      case AttendanceActionType.deboarded:
        return AttendanceStatus.deboarded;
      case AttendanceActionType.absent:
        return AttendanceStatus.absent;
    }
  }

  static AttendanceActionType fromName(String? value) {
    return AttendanceActionType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AttendanceActionType.boarded,
    );
  }
}

class AttendanceAction {
  const AttendanceAction({
    required this.id,
    required this.tripId,
    required this.studentId,
    required this.previousStatus,
    required this.previousLastActionType,
    required this.previousTimestamp,
    required this.actionType,
    required this.newStatus,
    required this.actionTimestamp,
  });

  final String id;
  final String tripId;
  final String studentId;
  final AttendanceStatus previousStatus;
  final AttendanceActionType? previousLastActionType;
  final DateTime? previousTimestamp;
  final AttendanceActionType actionType;
  final AttendanceStatus newStatus;
  final DateTime actionTimestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'tripId': tripId,
        'studentId': studentId,
        'previousStatus': previousStatus.name,
        'previousLastActionType': previousLastActionType?.name,
        'previousTimestamp': previousTimestamp?.toIso8601String(),
        'actionType': actionType.name,
        'newStatus': newStatus.name,
        'actionTimestamp': actionTimestamp.toIso8601String(),
      };

  factory AttendanceAction.fromJson(Map<String, dynamic> json) =>
      AttendanceAction(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        studentId: json['studentId'] as String,
        previousStatus:
            AttendanceStatus.fromName(json['previousStatus'] as String?),
        previousLastActionType: json['previousLastActionType'] != null
            ? AttendanceActionType.fromName(
                json['previousLastActionType'] as String?,
              )
            : null,
        previousTimestamp: json['previousTimestamp'] != null
            ? DateTime.parse(json['previousTimestamp'] as String)
            : null,
        actionType:
            AttendanceActionType.fromName(json['actionType'] as String?),
        newStatus: AttendanceStatus.fromName(json['newStatus'] as String?),
        actionTimestamp: DateTime.parse(json['actionTimestamp'] as String),
      );
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.studentId,
    required this.tripId,
    required this.status,
    this.lastActionType,
    this.lastActionTimestamp,
    this.history = const [],
  });

  final String studentId;
  final String tripId;
  final AttendanceStatus status;
  final AttendanceActionType? lastActionType;
  final DateTime? lastActionTimestamp;
  final List<AttendanceAction> history;

  bool get canUndo => history.isNotEmpty;

  AttendanceRecord copyWith({
    AttendanceStatus? status,
    AttendanceActionType? lastActionType,
    bool clearLastActionType = false,
    DateTime? lastActionTimestamp,
    bool clearLastActionTimestamp = false,
    List<AttendanceAction>? history,
  }) {
    return AttendanceRecord(
      studentId: studentId,
      tripId: tripId,
      status: status ?? this.status,
      lastActionType: clearLastActionType
          ? null
          : (lastActionType ?? this.lastActionType),
      lastActionTimestamp: clearLastActionTimestamp
          ? null
          : (lastActionTimestamp ?? this.lastActionTimestamp),
      history: history ?? this.history,
    );
  }

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'tripId': tripId,
        'status': status.name,
        'lastActionType': lastActionType?.name,
        'lastActionTimestamp': lastActionTimestamp?.toIso8601String(),
        'history': history.map((e) => e.toJson()).toList(),
      };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        studentId: json['studentId'] as String,
        tripId: json['tripId'] as String,
        status: AttendanceStatus.fromName(json['status'] as String?),
        lastActionType: json['lastActionType'] != null
            ? AttendanceActionType.fromName(json['lastActionType'] as String?)
            : null,
        lastActionTimestamp: json['lastActionTimestamp'] != null
            ? DateTime.parse(json['lastActionTimestamp'] as String)
            : null,
        history: (json['history'] as List<dynamic>? ?? [])
            .map((e) => AttendanceAction.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
