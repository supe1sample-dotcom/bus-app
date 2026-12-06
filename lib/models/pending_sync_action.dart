import 'attendance_record.dart';
import 'route.dart';

enum SyncItemStatus {
  queued('Queued'),
  syncing('Syncing'),
  failed('Failed'),
  synced('Synced');

  const SyncItemStatus(this.label);
  final String label;

  static SyncItemStatus fromName(String? value) {
    return SyncItemStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SyncItemStatus.queued,
    );
  }
}

class PendingSyncAction {
  const PendingSyncAction({
    required this.id,
    required this.idempotencyKey,
    required this.tripId,
    required this.tripDirection,
    required this.studentId,
    required this.studentName,
    required this.actionType,
    required this.capturedAt,
    this.status = SyncItemStatus.queued,
    this.errorMessage,
    this.retryCount = 0,
    this.simulateFailureOnce = false,
  });

  final String id;
  final String idempotencyKey;
  final String tripId;
  final TripDirection tripDirection;
  final String studentId;
  final String studentName;
  final AttendanceActionType actionType;
  final DateTime capturedAt;
  final SyncItemStatus status;
  final String? errorMessage;
  final int retryCount;
  final bool simulateFailureOnce;

  bool get isUnsynchronised => status != SyncItemStatus.synced;

  PendingSyncAction copyWith({
    SyncItemStatus? status,
    String? errorMessage,
    bool clearErrorMessage = false,
    int? retryCount,
    bool? simulateFailureOnce,
  }) {
    return PendingSyncAction(
      id: id,
      idempotencyKey: idempotencyKey,
      tripId: tripId,
      tripDirection: tripDirection,
      studentId: studentId,
      studentName: studentName,
      actionType: actionType,
      capturedAt: capturedAt,
      status: status ?? this.status,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      retryCount: retryCount ?? this.retryCount,
      simulateFailureOnce: simulateFailureOnce ?? this.simulateFailureOnce,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'idempotencyKey': idempotencyKey,
        'tripId': tripId,
        'tripDirection': tripDirection.name,
        'studentId': studentId,
        'studentName': studentName,
        'actionType': actionType.name,
        'capturedAt': capturedAt.toIso8601String(),
        'status': status.name,
        'errorMessage': errorMessage,
        'retryCount': retryCount,
        'simulateFailureOnce': simulateFailureOnce,
      };

  factory PendingSyncAction.fromJson(Map<String, dynamic> json) =>
      PendingSyncAction(
        id: json['id'] as String,
        idempotencyKey: json['idempotencyKey'] as String,
        tripId: json['tripId'] as String,
        tripDirection: TripDirection.fromName(json['tripDirection'] as String?),
        studentId: json['studentId'] as String,
        studentName: json['studentName'] as String,
        actionType:
            AttendanceActionType.fromName(json['actionType'] as String?),
        capturedAt: DateTime.parse(json['capturedAt'] as String),
        status: SyncItemStatus.fromName(json['status'] as String?),
        errorMessage: json['errorMessage'] as String?,
        retryCount: json['retryCount'] as int? ?? 0,
        simulateFailureOnce: json['simulateFailureOnce'] as bool? ?? false,
      );
}
