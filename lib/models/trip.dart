import 'route.dart';

enum TripStatus {
  notStarted('Not Started'),
  running('Running'),
  completed('Completed');

  const TripStatus(this.label);
  final String label;

  static TripStatus fromName(String? value) {
    return TripStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TripStatus.notStarted,
    );
  }
}

class TripSummarySnapshot {
  const TripSummarySnapshot({
    required this.totalStudents,
    required this.boardedCount,
    required this.deboardedCount,
    required this.absentCount,
    required this.pendingCount,
  });

  final int totalStudents;
  final int boardedCount;
  final int deboardedCount;
  final int absentCount;
  final int pendingCount;

  Map<String, dynamic> toJson() => {
        'totalStudents': totalStudents,
        'boardedCount': boardedCount,
        'deboardedCount': deboardedCount,
        'absentCount': absentCount,
        'pendingCount': pendingCount,
      };

  factory TripSummarySnapshot.fromJson(Map<String, dynamic> json) =>
      TripSummarySnapshot(
        totalStudents: json['totalStudents'] as int,
        boardedCount: json['boardedCount'] as int,
        deboardedCount: json['deboardedCount'] as int,
        absentCount: json['absentCount'] as int,
        pendingCount: json['pendingCount'] as int,
      );
}

class Trip {
  const Trip({
    required this.id,
    required this.busId,
    required this.busNumber,
    required this.routeId,
    required this.routeName,
    required this.direction,
    required this.tripDate,
    required this.status,
    this.startTime,
    this.endTime,
    this.summary,
  });

  final String id;
  final String busId;
  final String busNumber;
  final String routeId;
  final String routeName;
  final TripDirection direction;
  final DateTime tripDate;
  final TripStatus status;
  final DateTime? startTime;
  final DateTime? endTime;
  final TripSummarySnapshot? summary;

  bool get isRunning => status == TripStatus.running;
  bool get isCompleted => status == TripStatus.completed;

  Duration elapsedAt(DateTime now) {
    if (startTime == null) return Duration.zero;
    final referenceEnd = endTime ?? now;
    final diff = referenceEnd.difference(startTime!);
    return diff.isNegative ? Duration.zero : diff;
  }

  Trip copyWith({
    TripDirection? direction,
    TripStatus? status,
    DateTime? startTime,
    DateTime? endTime,
    TripSummarySnapshot? summary,
  }) {
    return Trip(
      id: id,
      busId: busId,
      busNumber: busNumber,
      routeId: routeId,
      routeName: routeName,
      direction: direction ?? this.direction,
      tripDate: tripDate,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      summary: summary ?? this.summary,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'busId': busId,
        'busNumber': busNumber,
        'routeId': routeId,
        'routeName': routeName,
        'direction': direction.name,
        'tripDate': tripDate.toIso8601String(),
        'status': status.name,
        'startTime': startTime?.toIso8601String(),
        'endTime': endTime?.toIso8601String(),
        'summary': summary?.toJson(),
      };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        busId: json['busId'] as String,
        busNumber: json['busNumber'] as String,
        routeId: json['routeId'] as String,
        routeName: json['routeName'] as String,
        direction: TripDirection.fromName(json['direction'] as String?),
        tripDate: DateTime.parse(json['tripDate'] as String),
        status: TripStatus.fromName(json['status'] as String?),
        startTime: json['startTime'] != null
            ? DateTime.parse(json['startTime'] as String)
            : null,
        endTime: json['endTime'] != null
            ? DateTime.parse(json['endTime'] as String)
            : null,
        summary: json['summary'] != null
            ? TripSummarySnapshot.fromJson(
                json['summary'] as Map<String, dynamic>,
              )
            : null,
      );
}
