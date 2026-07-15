import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Oturum durumunu (JWT access/refresh token + rol) tutar ve cihazda **sifreli**
/// saklar. Auth sunucusuna yapilan tum istekler buradaki access token'i kullanir.
///
/// Robot-token (secili robota ozel kisa omurlu token) burada DEGIL,
/// [AppConfig.robotToken] icinde tutulur; cunku o robotun adresine baglanirken
/// kullanilir ve kalici saklanmasi gerekmez.
class AuthSession {
  AuthSession({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _kAccess = 'auth_access_token';
  static const _kRefresh = 'auth_refresh_token';
  static const _kRole = 'auth_role';

  final FlutterSecureStorage _storage;

  String? _accessToken;
  String? _refreshToken;
  String? _role;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  String? get role => _role;

  bool get isLoggedIn => _accessToken != null && _accessToken!.isNotEmpty;
  bool get isAdmin => _role == 'admin';

  /// Uygulama acilisinda cagrilir; kalici token'lari bellege yukler.
  Future<void> load() async {
    _accessToken = await _storage.read(key: _kAccess);
    _refreshToken = await _storage.read(key: _kRefresh);
    _role = await _storage.read(key: _kRole);
  }

  /// Basarili giris/refresh sonrasi token cifti + rolu saklar.
  Future<void> save({
    required String accessToken,
    required String refreshToken,
    required String role,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _role = role;
    await _storage.write(key: _kAccess, value: accessToken);
    await _storage.write(key: _kRefresh, value: refreshToken);
    await _storage.write(key: _kRole, value: role);
  }

  /// Cikis: tum oturum verisini siler.
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    _role = null;
    await _storage.delete(key: _kAccess);
    await _storage.delete(key: _kRefresh);
    await _storage.delete(key: _kRole);
  }
}
