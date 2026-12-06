import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saferide_bus_app/app/app.dart';
import 'package:saferide_bus_app/app/app_scope.dart';
import 'package:saferide_bus_app/data/dummy_data/bus_dummy_data.dart';
import 'package:saferide_bus_app/data/local_storage/local_storage_service.dart';
import 'package:saferide_bus_app/data/repositories/auth_repository.dart';
import 'package:saferide_bus_app/models/attendance_record.dart';
import 'package:saferide_bus_app/models/pending_sync_action.dart';
import 'package:saferide_bus_app/models/route.dart';
import 'package:saferide_bus_app/widgets/student_card.dart';

Future<BusAppCoordinator> _createInitializedCoordinator(
  LocalStorageService storage, {
  Duration actionDelay = Duration.zero,
  Duration syncDelay = Duration.zero,
}) async {
  final coordinator = BusAppCoordinator(
    storage: storage,
    enableElapsedTicker: false,
    actionProcessingDelay: actionDelay,
    syncStepDelay: syncDelay,
  );
  await coordinator.initialize();
  return coordinator;
}

void main() {
  group('Auth & Session Security', () {
    test('login validates demo credentials and logout clears session', () async {
      final storage = InMemoryStorageService();
      final coordinator = await _createInitializedCoordinator(storage);

      expect(coordinator.authController.isAuthenticated, isFalse);

      final badLogin = await coordinator.authController.login(
        identifier: 'WRONG',
        password: 'wrong',
      );
      expect(badLogin, isFalse);
      expect(coordinator.authController.errorMessage, isNotNull);

      final goodLogin = await coordinator.authController.login(
        identifier: DemoAuthRepository.demoStaffId,
        password: DemoAuthRepository.demoPassword,
      );
      expect(goodLogin, isTrue);
      expect(coordinator.authController.isAuthenticated, isTrue);
      expect(await storage.readJson(StorageKeys.authSession), isNotNull);

      await coordinator.authController.logout();
      expect(coordinator.authController.isAuthenticated, isFalse);
      expect(await storage.readJson(StorageKeys.authSession), isNull);
    });
  });

  group('Persistence Across App Restart', () {
    test('app restart during active trip restores trip direction, start time, and attendance',
        () async {
      final storage = InMemoryStorageService();
      final firstRun = await _createInitializedCoordinator(storage);
      await firstRun.authController.login(
        identifier: DemoAuthRepository.demoStaffId,
        password: DemoAuthRepository.demoPassword,
      );

      // Mark a pending student Boarded during active Pickup trip.
      final pendingStudent = BusDummyData.students.firstWhere(
        (s) => s.id == 'STU-115',
      );
      final actionResult = await firstRun.attendanceController.recordAction(
        activeTrip: firstRun.tripController.activeTrip,
        student: pendingStudent,
        actionType: AttendanceActionType.boarded,
      );
      expect(actionResult.success, isTrue);
      final expectedStartTime = firstRun.tripController.activeTrip!.startTime;
      firstRun.dispose();

      // Simulate app restart with a fresh coordinator using the same storage.
      final secondRun = await _createInitializedCoordinator(storage);
      expect(secondRun.authController.isAuthenticated, isTrue);
      expect(secondRun.tripController.hasActiveRunningTrip, isTrue);
      expect(
        secondRun.tripController.activeTrip?.direction,
        TripDirection.pickup,
      );
      expect(
        secondRun.tripController.activeTrip?.startTime,
        expectedStartTime,
      );
      expect(
        secondRun.attendanceController.recordFor('STU-115').status,
        AttendanceStatus.boarded,
      );
      secondRun.dispose();
    });

    test('app restart while offline preserves unsynchronised queue and timestamps',
        () async {
      final storage = InMemoryStorageService();
      final firstRun = await _createInitializedCoordinator(storage);
      firstRun.syncController.setConnectivity(false);

      final student = BusDummyData.students.firstWhere(
        (s) => s.id == 'STU-116',
      );
      final result = await firstRun.attendanceController.recordAction(
        activeTrip: firstRun.tripController.activeTrip,
        student: student,
        actionType: AttendanceActionType.boarded,
      );
      expect(result.success, isTrue);

      final queuedBeforeRestart = firstRun.syncController.unsynchronisedItems
          .firstWhere((e) => e.studentId == 'STU-116');
      final originalCapturedAt = queuedBeforeRestart.capturedAt;
      final countBeforeRestart = firstRun.syncController.unsynchronisedCount;
      firstRun.dispose();

      final secondRun = await _createInitializedCoordinator(storage);
      expect(secondRun.syncController.unsynchronisedCount, countBeforeRestart);
      final restoredItem = secondRun.syncController.unsynchronisedItems
          .firstWhere((e) => e.studentId == 'STU-116');
      expect(restoredItem.capturedAt, originalCapturedAt);
      expect(restoredItem.status, SyncItemStatus.queued);
      secondRun.dispose();
    });
  });

  group('Attendance Rules, Tap Guard & Multi-Step Undo', () {
    test('enforces Boarded -> Deboarded rule, blocks Absent while Boarded, and supports multi-step Undo',
        () async {
      final storage = InMemoryStorageService();
      final coordinator = await _createInitializedCoordinator(storage);
      final trip = coordinator.tripController.activeTrip!;
      final s117 = BusDummyData.students.firstWhere((s) => s.id == 'STU-117');
      final s118 = BusDummyData.students.firstWhere((s) => s.id == 'STU-118');

      // Cannot mark Deboarded before Boarded.
      final invalidDeboard = await coordinator.attendanceController.recordAction(
        activeTrip: trip,
        student: s117,
        actionType: AttendanceActionType.deboarded,
      );
      expect(invalidDeboard.success, isFalse);

      // Mark s117 Boarded.
      final board1 = await coordinator.attendanceController.recordAction(
        activeTrip: trip,
        student: s117,
        actionType: AttendanceActionType.boarded,
      );
      expect(board1.success, isTrue);
      expect(
        coordinator.attendanceController.recordFor('STU-117').status,
        AttendanceStatus.boarded,
      );

      // Cannot mark Boarded repeatedly.
      final duplicateBoard = await coordinator.attendanceController.recordAction(
        activeTrip: trip,
        student: s117,
        actionType: AttendanceActionType.boarded,
      );
      expect(duplicateBoard.success, isFalse);

      // Cannot mark Absent while Boarded.
      final absentWhileBoarded =
          await coordinator.attendanceController.recordAction(
        activeTrip: trip,
        student: s117,
        actionType: AttendanceActionType.absent,
      );
      expect(absentWhileBoarded.success, isFalse);

      // Mark s117 Deboarded and s118 Absent.
      final deboard1 = await coordinator.attendanceController.recordAction(
        activeTrip: trip,
        student: s117,
        actionType: AttendanceActionType.deboarded,
      );
      expect(deboard1.success, isTrue);

      final absent2 = await coordinator.attendanceController.recordAction(
        activeTrip: trip,
        student: s118,
        actionType: AttendanceActionType.absent,
      );
      expect(absent2.success, isTrue);

      // Multi-step Undo: 1) undo s118 Absent -> Pending, 2) undo s117 Deboarded -> Boarded, 3) undo s117 Boarded -> Pending.
      final undo1 = await coordinator.attendanceController.undoLastAction(
        activeTrip: trip,
      );
      expect(undo1.success, isTrue);
      expect(
        coordinator.attendanceController.recordFor('STU-118').status,
        AttendanceStatus.pending,
      );

      final undo2 = await coordinator.attendanceController.undoLastAction(
        activeTrip: trip,
      );
      expect(undo2.success, isTrue);
      expect(
        coordinator.attendanceController.recordFor('STU-117').status,
        AttendanceStatus.boarded,
      );

      final undo3 = await coordinator.attendanceController.undoLastAction(
        activeTrip: trip,
      );
      expect(undo3.success, isTrue);
      expect(
        coordinator.attendanceController.recordFor('STU-117').status,
        AttendanceStatus.pending,
      );
      coordinator.dispose();
    });

    test('prevents accidental repeated taps while processing and blocks End Trip mid-action',
        () async {
      final storage = InMemoryStorageService();
      final coordinator = await _createInitializedCoordinator(
        storage,
        actionDelay: const Duration(milliseconds: 60),
      );
      final trip = coordinator.tripController.activeTrip!;
      final s119 = BusDummyData.students.firstWhere((s) => s.id == 'STU-119');

      final firstTapFuture = coordinator.attendanceController.recordAction(
        activeTrip: trip,
        student: s119,
        actionType: AttendanceActionType.boarded,
      );

      // Immediately fire a second tap and an End Trip attempt while in flight.
      final secondTap = await coordinator.attendanceController.recordAction(
        activeTrip: trip,
        student: s119,
        actionType: AttendanceActionType.boarded,
      );
      expect(secondTap.success, isFalse);

      final blockedEndTrip = await coordinator.tripController.endTrip();
      expect(blockedEndTrip.success, isFalse);

      final firstTapResult = await firstTapFuture;
      expect(firstTapResult.success, isTrue);
      coordinator.dispose();
    });
  });

  group('Trip Direction Switching, End Trip Locking & Offline Sync', () {
    test('switches from Pickup to Drop trip and locks completed trip attendance',
        () async {
      final storage = InMemoryStorageService();
      final coordinator = await _createInitializedCoordinator(storage);

      expect(
        coordinator.tripController.activeTrip?.direction,
        TripDirection.pickup,
      );
      final initialHistoryLen = coordinator.tripController.tripHistory.length;

      // End Pickup trip — pending students remain Pending (never auto-absent).
      final pendingBeforeEnd = coordinator.attendanceController.summary.pendingCount;
      final absentBeforeEnd = coordinator.attendanceController.summary.absentCount;
      final endResult = await coordinator.tripController.endTrip();
      expect(endResult.success, isTrue);
      expect(endResult.completedTrip?.summary?.pendingCount, pendingBeforeEnd);
      expect(endResult.completedTrip?.summary?.absentCount, absentBeforeEnd);
      expect(
        coordinator.tripController.tripHistory.length,
        initialHistoryLen + 1,
      );

      // Attendance edits locked after completion.
      final s120 = BusDummyData.students.firstWhere((s) => s.id == 'STU-120');
      final blockedEdit = await coordinator.attendanceController.recordAction(
        activeTrip: coordinator.tripController.activeTrip,
        student: s120,
        actionType: AttendanceActionType.boarded,
      );
      expect(blockedEdit.success, isFalse);

      // Start Drop trip.
      final startDrop = await coordinator.tripController.startTrip(
        direction: TripDirection.drop,
      );
      expect(startDrop.success, isTrue);
      expect(
        coordinator.tripController.activeTrip?.direction,
        TripDirection.drop,
      );
      expect(coordinator.attendanceController.summary.pendingCount, 22);

      // Prevent starting a duplicate second active trip.
      final duplicateStart = await coordinator.tripController.startTrip(
        direction: TripDirection.pickup,
      );
      expect(duplicateStart.success, isFalse);
      coordinator.dispose();
    });

    test('prevents duplicate concurrent syncs and allows retrying individual failed items',
        () async {
      final storage = InMemoryStorageService();
      final coordinator = await _createInitializedCoordinator(
        storage,
        syncDelay: const Duration(milliseconds: 50),
      );

      // Seeded queue contains 1 failed item (SYNC-001) and 2 queued items.
      expect(coordinator.syncController.failedCount, 1);

      // Add an action configured to fail once during batch sync.
      final s121 = BusDummyData.students.firstWhere((s) => s.id == 'STU-121');
      await coordinator.attendanceController.recordAction(
        activeTrip: coordinator.tripController.activeTrip,
        student: s121,
        actionType: AttendanceActionType.boarded,
        simulateSyncFailureOnce: true,
      );

      final syncFuture = coordinator.syncController.syncAllPending();
      final duplicateSync = await coordinator.syncController.syncAllPending();
      expect(duplicateSync.skippedDuplicate, isTrue);

      final batchResult = await syncFuture;
      expect(batchResult.failedCount, 1);
      expect(coordinator.syncController.unsynchronisedCount, 1);

      final failedItem = coordinator.syncController.unsynchronisedItems.first;
      expect(failedItem.status, SyncItemStatus.failed);

      // Retry the single failed item.
      final retryResult =
          await coordinator.syncController.retrySingleAction(failedItem.id);
      expect(retryResult.success, isTrue);
      expect(coordinator.syncController.unsynchronisedCount, 0);
      coordinator.dispose();
    });
  });

  group('UI Widget, Navigation, Large Text & Small Screen Tests', () {
    testWidgets(
        'renders hidden password by default, logs in, confirms Absent, switches tabs, and handles 320x568 with large text without overflow',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final storage = InMemoryStorageService();
      final coordinator = await _createInitializedCoordinator(storage);
      addTearDown(coordinator.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(1.5),
          ),
          child: SafeRideBusApp(coordinator: coordinator),
        ),
      );
      await tester.pumpAndSettle();

      // Password field should hide text by default.
      final passwordField = tester.widget<EditableText>(
        find.byType(EditableText).last,
      );
      expect(passwordField.obscureText, isTrue);

      // Fill demo credentials & login.
      await tester.ensureVisible(find.text('Fill Demo Credentials'));
      await tester.tap(find.text('Fill Demo Credentials'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Login'));
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Dashboard shows active Pickup trip & persistent indicator.
      expect(find.text('Suresh Verma'), findsWidgets);
      expect(find.text('Pickup'), findsWidgets);

      // Navigate to Students tab & verify stop-wise grouping and search.
      await tester.tap(find.text('Students'));
      await tester.pumpAndSettle();
      expect(find.text('City Garden'), findsOneWidget);
      expect(find.byType(StudentCard), findsWidgets);

      // Tap Absent on a pending student (STU-115) -> confirmation dialog appears.
      await tester.enterText(find.byType(TextField), 'STU-115');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Absent').last);
      await tester.tap(find.text('Absent').last);
      await tester.pumpAndSettle();
      expect(find.text('Mark Student Absent?'), findsOneWidget);

      await tester.tap(find.text('Mark Absent'));
      await tester.pumpAndSettle();
      expect(
        coordinator.attendanceController.recordFor('STU-115').status,
        AttendanceStatus.absent,
      );

      // Navigate to Trips & Settings tabs and verify Logout confirmation.
      await tester.tap(find.text('Trips'));
      await tester.pumpAndSettle();
      expect(find.text('Trip History'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Logout'));
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();
      expect(find.text('Logout?'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
      await tester.pumpAndSettle();
      expect(find.text('Bus Staff Login'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
