import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/app_scope.dart';
import 'data/local_storage/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = SharedPreferencesStorageService();
  final coordinator = BusAppCoordinator(storage: storage);
  await coordinator.initialize();

  runApp(SafeRideBusApp(coordinator: coordinator));
}
