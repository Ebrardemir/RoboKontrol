import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/network/auth_api.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';

abstract class AuthService {
  /// Basarili giriste true; kimlik hatasinda false doner. Aga ulasilamamasi gibi
  /// durumlarda [AuthApiException] firlatir (cagiran taraf mesaji cevirir).
  Future<bool> login({
    required String username,
    required String password,
  });
}

/// Auth sunucusunun `/auth/login` ucuna baglanan gercek servis. Token cifti
/// [AuthApi] uzerinden [AuthSession]'a yazilir.
class ApiAuthService implements AuthService {
  ApiAuthService(this._authApi);

  final AuthApi _authApi;

  @override
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    try {
      await _authApi.login(username.trim(), password);
      return true;
    } on AuthApiException catch (e) {
      // 401 → kimlik hatali (false). Diger hatalar (ag/sunucu) yukari tasinir.
      if (e.statusCode == 401) return false;
      rethrow;
    }
  }
}

/// Gercek API baglantisi olmadan login akislarini taklit eder (gelistirme/test).
class MockAuthService implements AuthService {
  @override
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(AppSpacing.slow + AppSpacing.fast);
    return username.trim().isNotEmpty && password.trim().length >= 4;
  }
}
