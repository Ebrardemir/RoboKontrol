import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/auth/auth_session.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/config/app_config.dart';

/// Auth sunucusu istekleri sirasinda olusan tiplenmis hata. [messageKey] sunum
/// katmaninda cevrilecek anahtardir.
class AuthApiException implements Exception {
  const AuthApiException(this.messageKey, {this.statusCode});

  final String messageKey;
  final int? statusCode;

  @override
  String toString() => 'AuthApiException($messageKey, status: $statusCode)';
}

/// Auth sunucusundan donen robot kaydi (`GET /robots`).
class AuthRobot {
  const AuthRobot({
    required this.id,
    required this.robotId,
    required this.name,
    required this.host,
    required this.port,
    required this.status,
  });

  final int id;
  final String robotId; // "robot_1" gibi — robot-token bununla istenir
  final String name;
  final String host; // ayni agdaki IP (orn. 192.168.1.50)
  final int port; // orn. 8081
  final String status; // "online" | "offline"

  factory AuthRobot.fromJson(Map<String, dynamic> json) {
    return AuthRobot(
      id: (json['id'] as num).toInt(),
      robotId: json['robot_id'] as String,
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? json['name'] as String
          : json['robot_id'] as String,
      host: (json['host'] as String?) ?? '127.0.0.1',
      port: (json['port'] as num?)?.toInt() ?? 8081,
      status: (json['status'] as String?) ?? 'offline',
    );
  }
}

/// Auth sunucusundan donen kullanici kaydi (`GET /users` — yalnizca admin).
class AdminUser {
  const AdminUser({
    required this.id,
    required this.username,
    required this.role,
    required this.isActive,
  });

  final int id;
  final String username;
  final String role; // "admin" | "operator"
  final bool isActive;

  bool get isAdmin => role == 'admin';

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: (json['id'] as num).toInt(),
      username: (json['username'] as String?) ?? '',
      role: (json['role'] as String?) ?? 'operator',
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }
}

/// Operator-robot atamasi (`GET /assignments` — yalnizca admin).
/// Buradaki `userId`/`robotId` veritabani id'leridir (string robot_id degil).
class AdminAssignment {
  const AdminAssignment({
    required this.id,
    required this.userId,
    required this.robotId,
  });

  final int id;
  final int userId;
  final int robotId;

  factory AdminAssignment.fromJson(Map<String, dynamic> json) {
    return AdminAssignment(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      robotId: (json['robot_id'] as num).toInt(),
    );
  }
}

/// Auth sunucusu (ngrok) REST istemcisi. Token saklama [AuthSession] ile yapilir;
/// access token suresi dolunca (401) otomatik `refresh` denenir.
class AuthApi {
  AuthApi(this._session, {http.Client? client})
      : _client = client ?? http.Client();

  final AuthSession _session;
  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 20);

  String get _base => AppConfig.authBaseUrl;

  // ngrok ucretsiz tunel WS/HTTP'de tarayici uyari sayfasi dondurebilir;
  // bu baslik onu atlatir.
  Map<String, String> get _jsonHeaders => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      };

  Map<String, String> _authHeaders(String accessToken) => {
        ..._jsonHeaders,
        'Authorization': 'Bearer $accessToken',
      };

  // ── Giris ─────────────────────────────────────────────────────
  /// `POST /auth/login` → access + refresh + role. Basarili olursa oturumu
  /// saklar ve true doner. Hatali kimlik/aglarda [AuthApiException] firlatir.
  Future<void> login(String username, String password) async {
    final uri = Uri.parse('$_base/auth/login');
    debugPrint('LOGIN -> POST $uri');
    http.Response res;
    try {
      res = await _client
          .post(uri,
              headers: _jsonHeaders,
              body: jsonEncode({'username': username, 'password': password}))
          .timeout(_timeout);
    } on TimeoutException {
      debugPrint('LOGIN HATA: timeout (auth server\'a ulasilamadi)');
      throw const AuthApiException('auth_timeout');
    } catch (e) {
      debugPrint('LOGIN HATA (network): $e');
      throw const AuthApiException('auth_network_error');
    }

    debugPrint('LOGIN cevap: status=${res.statusCode} '
        'body(ilk 200)=${res.body.length > 200 ? res.body.substring(0, 200) : res.body}');

    if (res.statusCode == 401) {
      throw const AuthApiException('invalid_credentials', statusCode: 401);
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw AuthApiException('auth_server_error', statusCode: res.statusCode);
    }

    final data = _decodeMap(res.body);
    await _session.save(
      accessToken: data['access_token'] as String,
      refreshToken: data['refresh_token'] as String,
      role: (data['role'] as String?) ?? 'operator',
    );
  }

  // ── Token yenileme ────────────────────────────────────────────
  /// `POST /auth/refresh`. Basarili olursa yeni token cifti saklanir.
  Future<bool> _refresh() async {
    final refresh = _session.refreshToken;
    if (refresh == null || refresh.isEmpty) return false;

    final uri = Uri.parse('$_base/auth/refresh');
    http.Response res;
    try {
      res = await _client
          .post(uri,
              headers: _jsonHeaders,
              body: jsonEncode({'refresh_token': refresh}))
          .timeout(_timeout);
    } catch (_) {
      return false;
    }

    if (res.statusCode < 200 || res.statusCode >= 300) return false;

    final data = _decodeMap(res.body);
    await _session.save(
      accessToken: data['access_token'] as String,
      refreshToken: data['refresh_token'] as String,
      role: (data['role'] as String?) ?? _session.role ?? 'operator',
    );
    return true;
  }

  // ── Cikis ─────────────────────────────────────────────────────
  /// `POST /auth/logout` (refresh'i iptal eder) + yerel oturumu siler.
  Future<void> logout() async {
    final refresh = _session.refreshToken;
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await _client
            .post(Uri.parse('$_base/auth/logout'),
                headers: _jsonHeaders,
                body: jsonEncode({'refresh_token': refresh}))
            .timeout(_timeout);
      } catch (_) {
        // Aga ulasilamasa bile yerel oturum yine de temizlenir.
      }
    }
    await _session.clear();
  }

  // ── Robot listesi ─────────────────────────────────────────────
  /// `GET /robots` — yonetici: tum robotlar, operator: atanmis robotlar.
  Future<List<AuthRobot>> getRobots() async {
    final res = await _authedRequest(
      (token) => _client
          .get(Uri.parse('$_base/robots'), headers: _authHeaders(token))
          .timeout(_timeout),
    );
    final decoded = jsonDecode(res.body);
    if (decoded is! List) throw const AuthApiException('auth_bad_response');
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(AuthRobot.fromJson)
        .toList();
  }

  // ── Robota ozel token ─────────────────────────────────────────
  /// `POST /auth/robot-token {robot_id}` → robota baglanmak icin kullanilacak
  /// kisa omurlu access token doner.
  Future<String> getRobotToken(String robotId) async {
    final res = await _authedRequest(
      (token) => _client
          .post(Uri.parse('$_base/auth/robot-token'),
              headers: _authHeaders(token),
              body: jsonEncode({'robot_id': robotId}))
          .timeout(_timeout),
    );
    final data = _decodeMap(res.body);
    final token = data['access_token'] as String?;
    if (token == null || token.isEmpty) {
      throw const AuthApiException('auth_bad_response');
    }
    return token;
  }

  // ══════════════════════════════════════════════════════════════
  //  ADMIN — KULLANICILAR  (hepsi require_role("admin"))
  // ══════════════════════════════════════════════════════════════

  /// `GET /users` — tum kullanicilar.
  Future<List<AdminUser>> getUsers() async {
    final res = await _authedRequest(
      (t) => _client
          .get(Uri.parse('$_base/users'), headers: _authHeaders(t))
          .timeout(_timeout),
    );
    final decoded = jsonDecode(res.body);
    if (decoded is! List) throw const AuthApiException('auth_bad_response');
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(AdminUser.fromJson)
        .toList();
  }

  /// `POST /users {username, password, role}` — kullanici ekle.
  Future<AdminUser> createUser({
    required String username,
    required String password,
    required String role,
  }) async {
    final res = await _authedRequest(
      (t) => _client
          .post(Uri.parse('$_base/users'),
              headers: _authHeaders(t),
              body: jsonEncode({
                'username': username,
                'password': password,
                'role': role,
              }))
          .timeout(_timeout),
    );
    return AdminUser.fromJson(_decodeMap(res.body));
  }

  /// `DELETE /users/{id}` — kullanici sil. (Backend'de henuz olmayabilir.)
  Future<void> deleteUser(int id) async {
    await _authedRequest(
      (t) => _client
          .delete(Uri.parse('$_base/users/$id'), headers: _authHeaders(t))
          .timeout(_timeout),
    );
  }

  /// `PATCH /users/{id}` — rol / aktiflik / parola guncelle.
  /// (Backend'de henuz olmayabilir.)
  Future<void> updateUser(
    int id, {
    String? role,
    bool? isActive,
    String? password,
  }) async {
    final body = <String, dynamic>{};
    if (role != null) body['role'] = role;
    if (isActive != null) body['is_active'] = isActive;
    if (password != null) body['password'] = password;
    await _authedRequest(
      (t) => _client
          .patch(Uri.parse('$_base/users/$id'),
              headers: _authHeaders(t), body: jsonEncode(body))
          .timeout(_timeout),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  ADMIN — ROBOTLAR  (getRobots yukarida; ekleme/silme/guncelleme)
  // ══════════════════════════════════════════════════════════════

  /// `POST /robots {robot_id, name, host, port}` — robot ekle.
  Future<AuthRobot> createRobot({
    required String robotId,
    required String name,
    required String host,
    required int port,
  }) async {
    final res = await _authedRequest(
      (t) => _client
          .post(Uri.parse('$_base/robots'),
              headers: _authHeaders(t),
              body: jsonEncode({
                'robot_id': robotId,
                'name': name,
                'host': host,
                'port': port,
              }))
          .timeout(_timeout),
    );
    return AuthRobot.fromJson(_decodeMap(res.body));
  }

  /// `DELETE /robots/{id}` — robot sil. (Backend'de henuz olmayabilir.)
  Future<void> deleteRobot(int id) async {
    await _authedRequest(
      (t) => _client
          .delete(Uri.parse('$_base/robots/$id'), headers: _authHeaders(t))
          .timeout(_timeout),
    );
  }

  /// `PATCH /robots/{id}` — durum / ad / adres guncelle (devre disi birakma
  /// dahil). (Backend'de henuz olmayabilir.)
  Future<void> updateRobot(
    int id, {
    String? status,
    String? name,
    String? host,
    int? port,
  }) async {
    final body = <String, dynamic>{};
    if (status != null) body['status'] = status;
    if (name != null) body['name'] = name;
    if (host != null) body['host'] = host;
    if (port != null) body['port'] = port;
    await _authedRequest(
      (t) => _client
          .patch(Uri.parse('$_base/robots/$id'),
              headers: _authHeaders(t), body: jsonEncode(body))
          .timeout(_timeout),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  ADMIN — ATAMALAR  (operator ↔ robot)
  // ══════════════════════════════════════════════════════════════

  /// `GET /assignments` — tum atamalar.
  Future<List<AdminAssignment>> getAssignments() async {
    final res = await _authedRequest(
      (t) => _client
          .get(Uri.parse('$_base/assignments'), headers: _authHeaders(t))
          .timeout(_timeout),
    );
    final decoded = jsonDecode(res.body);
    if (decoded is! List) throw const AuthApiException('auth_bad_response');
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(AdminAssignment.fromJson)
        .toList();
  }

  /// `POST /assignments {user_id, robot_id}` — operatore robot ata.
  Future<void> createAssignment({
    required int userId,
    required int robotId,
  }) async {
    await _authedRequest(
      (t) => _client
          .post(Uri.parse('$_base/assignments'),
              headers: _authHeaders(t),
              body: jsonEncode({'user_id': userId, 'robot_id': robotId}))
          .timeout(_timeout),
    );
  }

  /// `DELETE /assignments {user_id, robot_id}` — atamayi kaldir.
  Future<void> deleteAssignment({
    required int userId,
    required int robotId,
  }) async {
    await _authedRequest(
      (t) => _client
          .delete(Uri.parse('$_base/assignments'),
              headers: _authHeaders(t),
              body: jsonEncode({'user_id': userId, 'robot_id': robotId}))
          .timeout(_timeout),
    );
  }

  // ── Ortak: bearer + 401'de bir kez refresh ────────────────────
  Future<http.Response> _authedRequest(
    Future<http.Response> Function(String token) run,
  ) async {
    final access = _session.accessToken;
    if (access == null || access.isEmpty) {
      throw const AuthApiException('auth_not_logged_in', statusCode: 401);
    }

    http.Response res;
    try {
      res = await run(access);
    } on TimeoutException {
      throw const AuthApiException('auth_timeout');
    } catch (_) {
      throw const AuthApiException('auth_network_error');
    }

    // Access token suresi dolmus olabilir → bir kez refresh deneyip tekrar dene.
    if (res.statusCode == 401) {
      final refreshed = await _refresh();
      if (refreshed) {
        try {
          res = await run(_session.accessToken!);
        } on TimeoutException {
          throw const AuthApiException('auth_timeout');
        } catch (_) {
          throw const AuthApiException('auth_network_error');
        }
      }
    }

    if (res.statusCode == 401 || res.statusCode == 403) {
      throw AuthApiException('auth_unauthorized', statusCode: res.statusCode);
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw AuthApiException('auth_server_error', statusCode: res.statusCode);
    }
    return res;
  }

  Map<String, dynamic> _decodeMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    throw const AuthApiException('auth_bad_response');
  }
}
