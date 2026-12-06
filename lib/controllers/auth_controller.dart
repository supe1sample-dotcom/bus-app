import 'package:flutter/foundation.dart';

import '../data/repositories/auth_repository.dart';
import '../models/bus_staff.dart';

class AuthController extends ChangeNotifier {
  AuthController({required AuthRepository repository})
      : _repository = repository;

  final AuthRepository _repository;

  BusStaff? _currentStaff;
  bool _isLoading = false;
  String? _errorMessage;

  BusStaff? get currentStaff => _currentStaff;
  bool get isAuthenticated => _currentStaff != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> restoreSession() async {
    _currentStaff = await _repository.restoreSession();
    notifyListeners();
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.login(
      identifier: identifier,
      password: password,
    );

    _isLoading = false;
    if (result.success && result.staff != null) {
      _currentStaff = result.staff;
      _errorMessage = null;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result.errorMessage ?? 'Login failed. Please try again.';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentStaff = null;
    _errorMessage = null;
    await _repository.clearSession();
    notifyListeners();
  }
}
