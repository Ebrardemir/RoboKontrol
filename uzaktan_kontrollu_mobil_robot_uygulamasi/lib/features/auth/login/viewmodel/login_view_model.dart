import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/auth/login/services/auth_service.dart';

/// Login ekraninin form gonderimi ve hata durumlarini yonetir.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._authService);

  final AuthService _authService;

  bool _isLoading = false;
  String? _errorMessageKey;

  bool get isLoading => _isLoading;
  String? get errorMessageKey => _errorMessageKey;

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessageKey = null;

    bool success = false;
    try {
      success = await _authService.login(
        username: username,
        password: password,
      );
      if (!success) {
        _errorMessageKey = 'invalid_credentials';
      }
    } catch (_) {
      // Aga/sunucuya ulasilamadi (AuthApiException vb.).
      _errorMessageKey = 'connection_error';
    }

    _setLoading(false);
    return success;
  }

  void clearError() {
    if (_errorMessageKey == null) return;
    _errorMessageKey = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
