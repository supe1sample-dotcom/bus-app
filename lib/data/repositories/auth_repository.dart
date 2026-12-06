import '../../models/bus_staff.dart';
import '../dummy_data/bus_dummy_data.dart';
import '../local_storage/local_storage_service.dart';

class AuthResult {
  const AuthResult({
    required this.success,
    this.staff,
    this.errorMessage,
  });

  final bool success;
  final BusStaff? staff;
  final String? errorMessage;
}

/// Authentication contract keeping Phase 1 demo auth strictly separated from
/// future Phase 4 server authentication.
abstract class AuthRepository {
  Future<AuthResult> login({
    required String identifier,
    required String password,
  });

  Future<BusStaff?> restoreSession();

  Future<void> clearSession();
}

/// Phase 1 local demo authentication implementation.
///
/// Replace with an API-backed [AuthRepository] implementation in Phase 4
/// without modifying UI widgets or controllers.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository({required LocalStorageService storage})
      : _storage = storage;

  final LocalStorageService _storage;

  // Documented local demo credentials for Phase 1 evaluation only.
  static const String demoStaffId = 'STF-104';
  static const String demoMobile = '9876543210';
  static const String demoPassword = 'bus1234';

  @override
  Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final trimmedId = identifier.trim();
    final trimmedPass = password.trim();

    final matchesId = trimmedId.toUpperCase() == demoStaffId ||
        trimmedId == demoMobile;
    if (!matchesId || trimmedPass != demoPassword) {
      return const AuthResult(
        success: false,
        errorMessage:
            'Invalid Staff ID/Mobile or password. Use demo credentials shown below.',
      );
    }

    final staff = BusDummyData.conductorStaff;
    await _storage.writeJson(StorageKeys.authSession, {
      'staff': staff.toJson(),
      'demoToken': 'phase1_local_session_${staff.id}',
      'authenticatedAt': DateTime.now().toIso8601String(),
    });

    return AuthResult(success: true, staff: staff);
  }

  @override
  Future<BusStaff?> restoreSession() async {
    final data = await _storage.readJson(StorageKeys.authSession);
    if (data is! Map<String, dynamic>) return null;
    final staffJson = data['staff'];
    if (staffJson is! Map<String, dynamic>) return null;
    try {
      return BusStaff.fromJson(staffJson);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearSession() async {
    await _storage.remove(StorageKeys.authSession);
  }
}
