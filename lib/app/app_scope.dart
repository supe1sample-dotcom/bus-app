import 'package:flutter/widgets.dart';

import '../controllers/attendance_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/settings_controller.dart';
import '../controllers/sync_controller.dart';
import '../controllers/trip_controller.dart';
import '../data/dummy_data/bus_dummy_data.dart';
import '../data/local_storage/local_storage_service.dart';
import '../data/repositories/auth_repository.dart';
import '../models/bus.dart';
import '../models/conductor.dart';
import '../models/driver.dart';
import '../models/route.dart';

/// Root ChangeNotifier coordinator hydrated at startup and shared via [AppScope].
class BusAppCoordinator extends ChangeNotifier {
  BusAppCoordinator({
    required LocalStorageService storage,
    AuthRepository? authRepository,
    bool enableElapsedTicker = true,
    Duration actionProcessingDelay = const Duration(milliseconds: 90),
    Duration syncStepDelay = const Duration(milliseconds: 220),
  })  : authController = AuthController(
          repository: authRepository ?? DemoAuthRepository(storage: storage),
        ),
        syncController = SyncController(
          storage: storage,
          stepDelay: syncStepDelay,
        ),
        settingsController = SettingsController(storage: storage) {
    attendanceController = AttendanceController(
      storage: storage,
      syncController: syncController,
      actionProcessingDelay: actionProcessingDelay,
    );
    tripController = TripController(
      storage: storage,
      attendanceController: attendanceController,
      enableElapsedTicker: enableElapsedTicker,
    );

    authController.addListener(notifyListeners);
    syncController.addListener(notifyListeners);
    attendanceController.addListener(notifyListeners);
    tripController.addListener(notifyListeners);
    settingsController.addListener(notifyListeners);
  }

  final AuthController authController;
  final SyncController syncController;
  final SettingsController settingsController;
  late final AttendanceController attendanceController;
  late final TripController tripController;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Bus get assignedBus =>
      BusDummyData.assignedBus.copyWith(status: tripController.busStatus);
  BusRoute get assignedRoute => BusDummyData.assignedRoute;
  Driver get driver => BusDummyData.driver;
  Conductor get conductor => BusDummyData.conductor;

  Future<void> initialize() async {
    await Future.wait([
      settingsController.hydrate(),
      authController.restoreSession(),
      syncController.hydrate(),
    ]);
    await tripController.hydrate();
    _isInitialized = true;
    notifyListeners();
  }

  @override
  void dispose() {
    authController.removeListener(notifyListeners);
    syncController.removeListener(notifyListeners);
    attendanceController.removeListener(notifyListeners);
    tripController.removeListener(notifyListeners);
    settingsController.removeListener(notifyListeners);

    authController.dispose();
    syncController.dispose();
    attendanceController.dispose();
    tripController.dispose();
    settingsController.dispose();
    super.dispose();
  }
}

/// Parent App-aligned InheritedNotifier scope exposing [BusAppCoordinator].
class AppScope extends InheritedNotifier<BusAppCoordinator> {
  const AppScope({
    super.key,
    required BusAppCoordinator coordinator,
    required super.child,
  }) : super(notifier: coordinator);

  static BusAppCoordinator of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree.');
    return scope!.notifier!;
  }
}
