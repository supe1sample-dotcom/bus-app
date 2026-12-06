import '../../models/attendance_record.dart';
import '../../models/bus.dart';
import '../../models/bus_staff.dart';
import '../../models/bus_stop.dart';
import '../../models/conductor.dart';
import '../../models/driver.dart';
import '../../models/pending_sync_action.dart';
import '../../models/route.dart';
import '../../models/student.dart';
import '../../models/trip.dart';

/// Realistic local Phase 1 demo dataset for the SafeRide Bus App.
class BusDummyData {
  const BusDummyData._();

  static const BusStaff conductorStaff = BusStaff(
    id: 'STF-104',
    employeeCode: 'STF-104',
    name: 'Suresh Verma',
    mobile: '9876543210',
    role: 'Bus Conductor',
    assignedBusId: 'BUS-04',
  );

  static const Driver driver = Driver(
    id: 'DRV-201',
    name: 'Ramesh Kumar',
    phone: '+91 98261 44110',
    licenseNumber: 'CG07-2019-004821',
  );

  static const Conductor conductor = Conductor(
    id: 'CND-104',
    name: 'Suresh Verma',
    phone: '+91 98765 43210',
    badgeNumber: 'STF-104',
  );

  static const Bus assignedBus = Bus(
    id: 'BUS-04',
    busNumber: 'BUS-04',
    registrationNumber: 'CG07 AB 1234',
    capacity: 36,
    driverId: 'DRV-201',
    conductorId: 'CND-104',
    routeId: 'RT-02',
    status: BusOperationalStatus.running,
  );

  static const List<BusStop> routeStops = [
    BusStop(
      id: 'STP-01',
      name: 'City Garden',
      landmark: 'Opposite Central Fountain Gate',
      order: 1,
      pickupScheduledTime: '06:40 AM',
      dropScheduledTime: '02:45 PM',
    ),
    BusStop(
      id: 'STP-02',
      name: 'Silver Oak Square',
      landmark: 'Near Metro Pillar 14',
      order: 2,
      pickupScheduledTime: '06:48 AM',
      dropScheduledTime: '02:36 PM',
    ),
    BusStop(
      id: 'STP-03',
      name: 'Lotus Enclave',
      landmark: 'Block C Community Gate',
      order: 3,
      pickupScheduledTime: '06:56 AM',
      dropScheduledTime: '02:28 PM',
    ),
    BusStop(
      id: 'STP-04',
      name: 'Green Park Avenue',
      landmark: 'Beside Sunrise Pharmacy',
      order: 4,
      pickupScheduledTime: '07:04 AM',
      dropScheduledTime: '02:20 PM',
    ),
    BusStop(
      id: 'STP-05',
      name: 'Riverfront Gate',
      landmark: 'East Bridge Bus Bay',
      order: 5,
      pickupScheduledTime: '07:12 AM',
      dropScheduledTime: '02:12 PM',
    ),
    BusStop(
      id: 'STP-06',
      name: 'Sunrise Residency',
      landmark: 'Main Tower Security Post',
      order: 6,
      pickupScheduledTime: '07:20 AM',
      dropScheduledTime: '02:04 PM',
    ),
  ];

  static const BusRoute assignedRoute = BusRoute(
    id: 'RT-02',
    name: 'East Sector Express',
    code: 'RT-02',
    stops: routeStops,
  );

  /// 22 assigned students across 6 ordered stops for search, filtering,
  /// stop-wise counts, and scroll verification.
  static const List<Student> students = [
    // Stop 1: City Garden (4 students)
    Student(
      id: 'STU-101',
      name: 'Aarav Sharma',
      className: 'Class 5',
      section: 'A',
      stopId: 'STP-01',
      stopName: 'City Garden',
      guardianPhone: '+91 98260 11221',
    ),
    Student(
      id: 'STU-102',
      name: 'Ananya Sharma',
      className: 'Class 2',
      section: 'B',
      stopId: 'STP-01',
      stopName: 'City Garden',
      guardianPhone: '+91 98260 11221',
    ),
    Student(
      id: 'STU-103',
      name: 'Kabir Verma',
      className: 'Class 7',
      section: 'C',
      stopId: 'STP-01',
      stopName: 'City Garden',
      guardianPhone: '+91 98260 11224',
    ),
    Student(
      id: 'STU-104',
      name: 'Meera Nair',
      className: 'Class 4',
      section: 'A',
      stopId: 'STP-01',
      stopName: 'City Garden',
      guardianPhone: '+91 98260 11228',
    ),

    // Stop 2: Silver Oak Square (4 students)
    Student(
      id: 'STU-105',
      name: 'Rohan Deshmukh',
      className: 'Class 8',
      section: 'B',
      stopId: 'STP-02',
      stopName: 'Silver Oak Square',
      guardianPhone: '+91 98260 22301',
    ),
    Student(
      id: 'STU-106',
      name: 'Diya Kulkarni',
      className: 'Class 6',
      section: 'A',
      stopId: 'STP-02',
      stopName: 'Silver Oak Square',
      guardianPhone: '+91 98260 22304',
    ),
    Student(
      id: 'STU-107',
      name: 'Vihaan Patel',
      className: 'Class 3',
      section: 'C',
      stopId: 'STP-02',
      stopName: 'Silver Oak Square',
      guardianPhone: '+91 98260 22309',
    ),
    Student(
      id: 'STU-108',
      name: 'Ishita Joshi',
      className: 'Class 9',
      section: 'A',
      stopId: 'STP-02',
      stopName: 'Silver Oak Square',
      guardianPhone: '+91 98260 22312',
    ),

    // Stop 3: Lotus Enclave (4 students)
    Student(
      id: 'STU-109',
      name: 'Arjun Menon',
      className: 'Class 10',
      section: 'B',
      stopId: 'STP-03',
      stopName: 'Lotus Enclave',
      guardianPhone: '+91 98260 33410',
    ),
    Student(
      id: 'STU-110',
      name: 'Saanvi Gupta',
      className: 'Class 4',
      section: 'B',
      stopId: 'STP-03',
      stopName: 'Lotus Enclave',
      guardianPhone: '+91 98260 33415',
    ),
    Student(
      id: 'STU-111',
      name: 'Reyansh Mishra',
      className: 'Class 1',
      section: 'A',
      stopId: 'STP-03',
      stopName: 'Lotus Enclave',
      guardianPhone: '+91 98260 33418',
    ),
    Student(
      id: 'STU-112',
      name: 'Kavya Reddy',
      className: 'Class 6',
      section: 'C',
      stopId: 'STP-03',
      stopName: 'Lotus Enclave',
      guardianPhone: '+91 98260 33422',
    ),

    // Stop 4: Green Park Avenue (3 students)
    Student(
      id: 'STU-113',
      name: 'Aditya Tiwari',
      className: 'Class 7',
      section: 'A',
      stopId: 'STP-04',
      stopName: 'Green Park Avenue',
      guardianPhone: '+91 98260 44501',
    ),
    Student(
      id: 'STU-114',
      name: 'Nisha Choudhary',
      className: 'Class 5',
      section: 'C',
      stopId: 'STP-04',
      stopName: 'Green Park Avenue',
      guardianPhone: '+91 98260 44506',
    ),
    Student(
      id: 'STU-115',
      name: 'Pranav Iyer',
      className: 'Class 8',
      section: 'A',
      stopId: 'STP-04',
      stopName: 'Green Park Avenue',
      guardianPhone: '+91 98260 44509',
    ),

    // Stop 5: Riverfront Gate (4 students)
    Student(
      id: 'STU-116',
      name: 'Myra Banerjee',
      className: 'Class 3',
      section: 'B',
      stopId: 'STP-05',
      stopName: 'Riverfront Gate',
      guardianPhone: '+91 98260 55601',
    ),
    Student(
      id: 'STU-117',
      name: 'Siddharth Rao',
      className: 'Class 9',
      section: 'B',
      stopId: 'STP-05',
      stopName: 'Riverfront Gate',
      guardianPhone: '+91 98260 55604',
    ),
    Student(
      id: 'STU-118',
      name: 'Tara Kapoor',
      className: 'Class 2',
      section: 'A',
      stopId: 'STP-05',
      stopName: 'Riverfront Gate',
      guardianPhone: '+91 98260 55608',
    ),
    Student(
      id: 'STU-119',
      name: 'Devansh Bansal',
      className: 'Class 6',
      section: 'B',
      stopId: 'STP-05',
      stopName: 'Riverfront Gate',
      guardianPhone: '+91 98260 55611',
    ),

    // Stop 6: Sunrise Residency (3 students)
    Student(
      id: 'STU-120',
      name: 'Zoya Khan',
      className: 'Class 4',
      section: 'C',
      stopId: 'STP-06',
      stopName: 'Sunrise Residency',
      guardianPhone: '+91 98260 66702',
    ),
    Student(
      id: 'STU-121',
      name: 'Harshvardhan Joshi',
      className: 'Class 10',
      section: 'A',
      stopId: 'STP-06',
      stopName: 'Sunrise Residency',
      guardianPhone: '+91 98260 66705',
    ),
    Student(
      id: 'STU-122',
      name: 'Pari Saxena',
      className: 'Class 5',
      section: 'B',
      stopId: 'STP-06',
      stopName: 'Sunrise Residency',
      guardianPhone: '+91 98260 66709',
    ),
  ];

  static Trip createInitialActiveTrip([DateTime? referenceNow]) {
    final now = referenceNow ?? DateTime.now();
    final startedAt = now.subtract(const Duration(minutes: 24));
    return Trip(
      id: 'TRP-LIVE-101',
      busId: assignedBus.id,
      busNumber: assignedBus.busNumber,
      routeId: assignedRoute.id,
      routeName: assignedRoute.name,
      direction: TripDirection.pickup,
      tripDate: DateTime(now.year, now.month, now.day),
      status: TripStatus.running,
      startTime: startedAt,
    );
  }

  /// Creates mixed initial attendance statuses (Boarded, Deboarded, Absent,
  /// and Pending) for the initial active trip.
  static Map<String, AttendanceRecord> createInitialAttendanceRecords(
    String tripId, [
    DateTime? referenceNow,
  ]) {
    final now = referenceNow ?? DateTime.now();
    final Map<String, AttendanceRecord> records = {};

    DateTime minsAgo(int mins) => now.subtract(Duration(minutes: mins));

    AttendanceRecord seededBoarded(String studentId, int mins) {
      final ts = minsAgo(mins);
      return AttendanceRecord(
        studentId: studentId,
        tripId: tripId,
        status: AttendanceStatus.boarded,
        lastActionType: AttendanceActionType.boarded,
        lastActionTimestamp: ts,
        history: [
          AttendanceAction(
            id: 'ACT-$studentId-1',
            tripId: tripId,
            studentId: studentId,
            previousStatus: AttendanceStatus.pending,
            previousLastActionType: null,
            previousTimestamp: null,
            actionType: AttendanceActionType.boarded,
            newStatus: AttendanceStatus.boarded,
            actionTimestamp: ts,
          ),
        ],
      );
    }

    AttendanceRecord seededDeboarded(
      String studentId,
      int boardedMins,
      int deboardedMins,
    ) {
      final t1 = minsAgo(boardedMins);
      final t2 = minsAgo(deboardedMins);
      return AttendanceRecord(
        studentId: studentId,
        tripId: tripId,
        status: AttendanceStatus.deboarded,
        lastActionType: AttendanceActionType.deboarded,
        lastActionTimestamp: t2,
        history: [
          AttendanceAction(
            id: 'ACT-$studentId-1',
            tripId: tripId,
            studentId: studentId,
            previousStatus: AttendanceStatus.pending,
            previousLastActionType: null,
            previousTimestamp: null,
            actionType: AttendanceActionType.boarded,
            newStatus: AttendanceStatus.boarded,
            actionTimestamp: t1,
          ),
          AttendanceAction(
            id: 'ACT-$studentId-2',
            tripId: tripId,
            studentId: studentId,
            previousStatus: AttendanceStatus.boarded,
            previousLastActionType: AttendanceActionType.boarded,
            previousTimestamp: t1,
            actionType: AttendanceActionType.deboarded,
            newStatus: AttendanceStatus.deboarded,
            actionTimestamp: t2,
          ),
        ],
      );
    }

    AttendanceRecord seededAbsent(String studentId, int mins) {
      final ts = minsAgo(mins);
      return AttendanceRecord(
        studentId: studentId,
        tripId: tripId,
        status: AttendanceStatus.absent,
        lastActionType: AttendanceActionType.absent,
        lastActionTimestamp: ts,
        history: [
          AttendanceAction(
            id: 'ACT-$studentId-1',
            tripId: tripId,
            studentId: studentId,
            previousStatus: AttendanceStatus.pending,
            previousLastActionType: null,
            previousTimestamp: null,
            actionType: AttendanceActionType.absent,
            newStatus: AttendanceStatus.absent,
            actionTimestamp: ts,
          ),
        ],
      );
    }

    // Stop 1 (3 Boarded, 1 Absent)
    records['STU-101'] = seededBoarded('STU-101', 22);
    records['STU-102'] = seededBoarded('STU-102', 21);
    records['STU-103'] = seededAbsent('STU-103', 20);
    records['STU-104'] = seededBoarded('STU-104', 19);

    // Stop 2 (2 Deboarded, 2 Boarded)
    records['STU-105'] = seededDeboarded('STU-105', 16, 4);
    records['STU-106'] = seededDeboarded('STU-106', 15, 3);
    records['STU-107'] = seededBoarded('STU-107', 14);
    records['STU-108'] = seededBoarded('STU-108', 13);

    // Stop 3 (2 Boarded, 1 Deboarded, 1 Absent)
    records['STU-109'] = seededDeboarded('STU-109', 11, 2);
    records['STU-110'] = seededBoarded('STU-110', 10);
    records['STU-111'] = seededAbsent('STU-111', 9);
    records['STU-112'] = seededBoarded('STU-112', 8);

    // Stop 4 (1 Boarded, 1 Deboarded, 1 Pending)
    records['STU-113'] = seededDeboarded('STU-113', 7, 1);
    records['STU-114'] = seededBoarded('STU-114', 6);
    records['STU-115'] = AttendanceRecord(
      studentId: 'STU-115',
      tripId: tripId,
      status: AttendanceStatus.pending,
    );

    // Stops 5 & 6 (7 Pending students ready for live recording)
    for (final student in students.skip(15)) {
      records[student.id] = AttendanceRecord(
        studentId: student.id,
        tripId: tripId,
        status: AttendanceStatus.pending,
      );
    }

    return records;
  }

  static List<String> initialUndoOrder() => const [
        'STU-101',
        'STU-102',
        'STU-103',
        'STU-104',
        'STU-107',
        'STU-108',
        'STU-110',
        'STU-111',
        'STU-112',
        'STU-114',
        'STU-105',
        'STU-106',
        'STU-109',
        'STU-113',
      ];

  /// Seeded unsynchronised offline actions demonstrating queued items and an
  /// individual sync failure ready for retry.
  static List<PendingSyncAction> createInitialPendingSyncQueue([
    DateTime? referenceNow,
  ]) {
    final now = referenceNow ?? DateTime.now();
    return [
      PendingSyncAction(
        id: 'SYNC-001',
        idempotencyKey: 'TRP-LIVE-101_STU-109_ACT-STU-109-2',
        tripId: 'TRP-LIVE-101',
        tripDirection: TripDirection.pickup,
        studentId: 'STU-109',
        studentName: 'Arjun Menon',
        actionType: AttendanceActionType.deboarded,
        capturedAt: now.subtract(const Duration(minutes: 2)),
        status: SyncItemStatus.failed,
        errorMessage: 'Simulated timeout: tap Retry to re-queue.',
        retryCount: 1,
      ),
      PendingSyncAction(
        id: 'SYNC-002',
        idempotencyKey: 'TRP-LIVE-101_STU-113_ACT-STU-113-2',
        tripId: 'TRP-LIVE-101',
        tripDirection: TripDirection.pickup,
        studentId: 'STU-113',
        studentName: 'Aditya Tiwari',
        actionType: AttendanceActionType.deboarded,
        capturedAt: now.subtract(const Duration(minutes: 1)),
        status: SyncItemStatus.queued,
      ),
      PendingSyncAction(
        id: 'SYNC-003',
        idempotencyKey: 'TRP-LIVE-101_STU-114_ACT-STU-114-1',
        tripId: 'TRP-LIVE-101',
        tripDirection: TripDirection.pickup,
        studentId: 'STU-114',
        studentName: 'Nisha Choudhary',
        actionType: AttendanceActionType.boarded,
        capturedAt: now.subtract(const Duration(minutes: 6)),
        status: SyncItemStatus.queued,
      ),
    ];
  }

  static List<Trip> createInitialTripHistory([DateTime? referenceNow]) {
    final now = referenceNow ?? DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final twoDaysAgo = now.subtract(const Duration(days: 2));

    return [
      Trip(
        id: 'TRP-HIS-04',
        busId: assignedBus.id,
        busNumber: assignedBus.busNumber,
        routeId: assignedRoute.id,
        routeName: assignedRoute.name,
        direction: TripDirection.drop,
        tripDate: DateTime(yesterday.year, yesterday.month, yesterday.day),
        status: TripStatus.completed,
        startTime: DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          14,
          5,
        ),
        endTime: DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          14,
          58,
        ),
        summary: const TripSummarySnapshot(
          totalStudents: 22,
          boardedCount: 0,
          deboardedCount: 20,
          absentCount: 2,
          pendingCount: 0,
        ),
      ),
      Trip(
        id: 'TRP-HIS-03',
        busId: assignedBus.id,
        busNumber: assignedBus.busNumber,
        routeId: assignedRoute.id,
        routeName: assignedRoute.name,
        direction: TripDirection.pickup,
        tripDate: DateTime(yesterday.year, yesterday.month, yesterday.day),
        status: TripStatus.completed,
        startTime: DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          6,
          38,
        ),
        endTime: DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          7,
          32,
        ),
        summary: const TripSummarySnapshot(
          totalStudents: 22,
          boardedCount: 20,
          deboardedCount: 20,
          absentCount: 2,
          pendingCount: 0,
        ),
      ),
      Trip(
        id: 'TRP-HIS-02',
        busId: assignedBus.id,
        busNumber: assignedBus.busNumber,
        routeId: assignedRoute.id,
        routeName: assignedRoute.name,
        direction: TripDirection.drop,
        tripDate: DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day),
        status: TripStatus.completed,
        startTime: DateTime(
          twoDaysAgo.year,
          twoDaysAgo.month,
          twoDaysAgo.day,
          14,
          3,
        ),
        endTime: DateTime(
          twoDaysAgo.year,
          twoDaysAgo.month,
          twoDaysAgo.day,
          14,
          55,
        ),
        summary: const TripSummarySnapshot(
          totalStudents: 22,
          boardedCount: 0,
          deboardedCount: 21,
          absentCount: 1,
          pendingCount: 0,
        ),
      ),
      Trip(
        id: 'TRP-HIS-01',
        busId: assignedBus.id,
        busNumber: assignedBus.busNumber,
        routeId: assignedRoute.id,
        routeName: assignedRoute.name,
        direction: TripDirection.pickup,
        tripDate: DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day),
        status: TripStatus.completed,
        startTime: DateTime(
          twoDaysAgo.year,
          twoDaysAgo.month,
          twoDaysAgo.day,
          6,
          40,
        ),
        endTime: DateTime(
          twoDaysAgo.year,
          twoDaysAgo.month,
          twoDaysAgo.day,
          7,
          34,
        ),
        summary: const TripSummarySnapshot(
          totalStudents: 22,
          boardedCount: 21,
          deboardedCount: 21,
          absentCount: 1,
          pendingCount: 0,
        ),
      ),
    ];
  }
}
