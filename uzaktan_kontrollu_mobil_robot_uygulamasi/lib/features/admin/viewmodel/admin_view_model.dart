import 'package:flutter/foundation.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/network/auth_api.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/services/admin_service.dart';

/// Admin panelinin tum durumunu yonetir: kullanicilar, robotlar ve atamalar
/// birlikte yuklenir (birbirine bagli ve kucuk veri kumeleri). Her bolum
/// (genel bakis / robot / kullanici / atama) ayni VM'i dinler.
class AdminViewModel extends ChangeNotifier {
  AdminViewModel(this._service);

  final AdminService _service;

  // ---- Gezinme / panel durumu ----
  int _selectedSection = 0; // 0: genel bakis, 1: robot, 2: kullanici, 3: atama
  bool _sidebarExpanded = true;

  int get selectedSection => _selectedSection;
  bool get sidebarExpanded => _sidebarExpanded;

  void selectSection(int index) {
    _selectedSection = index;
    notifyListeners();
  }

  void toggleSidebar() {
    _sidebarExpanded = !_sidebarExpanded;
    notifyListeners();
  }

  // ---- Veri ----
  bool _isLoading = false;
  String? _errorKey; // liste yukleme hatasi (tum panel)
  List<AdminUser> _users = const [];
  List<AuthRobot> _robots = const [];
  List<AdminAssignment> _assignments = const [];

  bool get isLoading => _isLoading;
  String? get errorKey => _errorKey;
  List<AdminUser> get users => _users;
  List<AuthRobot> get robots => _robots;
  List<AdminAssignment> get assignments => _assignments;

  // ---- Genel bakis ozetleri ----
  int get userCount => _users.length;
  int get robotCount => _robots.length;
  int get assignmentCount => _assignments.length;
  int get onlineRobotCount =>
      _robots.where((r) => r.status.toLowerCase() == 'online').length;

  // ---- Yardimci aramalar (atama listesi icin) ----
  String usernameForId(int userId) {
    for (final u in _users) {
      if (u.id == userId) return u.username;
    }
    return '#$userId';
  }

  String robotLabelForId(int robotDbId) {
    for (final r in _robots) {
      if (r.id == robotDbId) return r.name.isNotEmpty ? r.name : r.robotId;
    }
    return '#$robotDbId';
  }

  /// Bir operatore zaten atanmis robotlarin (db id) kumesi — atama eklerken
  /// cift atamayi engellemek icin.
  Set<int> robotIdsAssignedTo(int userId) => _assignments
      .where((a) => a.userId == userId)
      .map((a) => a.robotId)
      .toSet();

  /// Yalnizca operator rolundeki kullanicilar (atama hedefi).
  List<AdminUser> get operators =>
      _users.where((u) => u.role == 'operator').toList(growable: false);

  // ---- Yukleme ----
  Future<void> load() async {
    _isLoading = true;
    _errorKey = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.fetchRobots(),
        _service.fetchUsers(),
        _service.fetchAssignments(),
      ]);
      _robots = results[0] as List<AuthRobot>;
      _users = results[1] as List<AdminUser>;
      _assignments = results[2] as List<AdminAssignment>;
    } catch (e) {
      debugPrint('AdminViewModel.load error: $e');
      _errorKey = 'admin_load_failed';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---- Aksiyonlar (basari/hatayi bool ile doner; UI SnackBar gosterir) ----
  // İleri hazirlik: silme/guncelleme uclari backend'de gelince calisir.

  Future<bool> addUser({
    required String username,
    required String password,
    required String role,
  }) =>
      _run(() => _service.createUser(
            username: username,
            password: password,
            role: role,
          ));

  Future<bool> deleteUser(int id) => _run(() => _service.deleteUser(id));

  Future<bool> addRobot({
    required String robotId,
    required String name,
    required String host,
    required int port,
  }) =>
      _run(() => _service.createRobot(
            robotId: robotId,
            name: name,
            host: host,
            port: port,
          ));

  Future<bool> deleteRobot(int id) => _run(() => _service.deleteRobot(id));

  Future<bool> setRobotEnabled(int id, bool enabled) => _run(
        () => _service.updateRobot(id, status: enabled ? 'online' : 'offline'),
      );

  Future<bool> addAssignment({required int userId, required int robotId}) =>
      _run(() => _service.createAssignment(userId: userId, robotId: robotId));

  Future<bool> removeAssignment({required int userId, required int robotId}) =>
      _run(() => _service.deleteAssignment(userId: userId, robotId: robotId));

  /// Aksiyonu calistirir, basariliysa listeyi tazeler. Hata olursa false.
  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      await load();
      return true;
    } catch (e) {
      debugPrint('AdminViewModel action error: $e');
      return false;
    }
  }
}
