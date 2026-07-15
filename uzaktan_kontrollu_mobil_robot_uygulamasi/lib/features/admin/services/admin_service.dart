import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/network/auth_api.dart';

/// Admin panelinin backend ile konustugu servis. Auth sunucusunun admin
/// uclarini ([AuthApi]) sarmalar; tum cagrilar `role=admin` token gerektirir.
abstract class AdminService {
  // Kullanicilar
  Future<List<AdminUser>> fetchUsers();
  Future<AdminUser> createUser({
    required String username,
    required String password,
    required String role,
  });
  Future<void> deleteUser(int id);
  Future<void> updateUser(int id, {String? role, bool? isActive, String? password});

  // Robotlar
  Future<List<AuthRobot>> fetchRobots();
  Future<AuthRobot> createRobot({
    required String robotId,
    required String name,
    required String host,
    required int port,
  });
  Future<void> deleteRobot(int id);
  Future<void> updateRobot(int id, {String? status, String? name, String? host, int? port});

  // Atamalar
  Future<List<AdminAssignment>> fetchAssignments();
  Future<void> createAssignment({required int userId, required int robotId});
  Future<void> deleteAssignment({required int userId, required int robotId});
}

/// [AuthApi] uzerinden gercek admin servisi.
class ApiAdminService implements AdminService {
  ApiAdminService(this._api);

  final AuthApi _api;

  @override
  Future<List<AdminUser>> fetchUsers() => _api.getUsers();

  @override
  Future<AdminUser> createUser({
    required String username,
    required String password,
    required String role,
  }) =>
      _api.createUser(username: username, password: password, role: role);

  @override
  Future<void> deleteUser(int id) => _api.deleteUser(id);

  @override
  Future<void> updateUser(int id, {String? role, bool? isActive, String? password}) =>
      _api.updateUser(id, role: role, isActive: isActive, password: password);

  @override
  Future<List<AuthRobot>> fetchRobots() => _api.getRobots();

  @override
  Future<AuthRobot> createRobot({
    required String robotId,
    required String name,
    required String host,
    required int port,
  }) =>
      _api.createRobot(robotId: robotId, name: name, host: host, port: port);

  @override
  Future<void> deleteRobot(int id) => _api.deleteRobot(id);

  @override
  Future<void> updateRobot(int id, {String? status, String? name, String? host, int? port}) =>
      _api.updateRobot(id, status: status, name: name, host: host, port: port);

  @override
  Future<List<AdminAssignment>> fetchAssignments() => _api.getAssignments();

  @override
  Future<void> createAssignment({required int userId, required int robotId}) =>
      _api.createAssignment(userId: userId, robotId: robotId);

  @override
  Future<void> deleteAssignment({required int userId, required int robotId}) =>
      _api.deleteAssignment(userId: userId, robotId: robotId);
}
