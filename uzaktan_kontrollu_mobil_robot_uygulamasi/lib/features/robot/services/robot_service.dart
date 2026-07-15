import 'dart:async';

import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/network/auth_api.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/models/robot_summary.dart';

abstract class RobotService {
  Future<List<RobotSummary>> fetchRobots();
  Future<List<RobotSummary>> syncRobots({RobotSummary? selectedRobot});

  /// Robotu listeden silmez; durumunu [RobotStatus.inactive] yapar (pasife alir).
  Future<List<RobotSummary>> deactivateRobot(String robotName);

  /// Secilen robota baglanmak icin auth sunucusundan robota-ozel token alir.
  Future<String> requestRobotToken(String robotId);
}

/// Auth sunucusundan gercek robot listesini ceken servis.
///
/// `GET /robots` cevabini [RobotSummary]'e cevirir; pil/gecikme gibi canli
/// degerler robota baglanildiktan sonra WS telemetri ile gelir, bu yuzden
/// listede notr varsayilanlarla gosterilir.
class ApiRobotService implements RobotService {
  ApiRobotService(this._authApi);

  final AuthApi _authApi;

  @override
  Future<List<RobotSummary>> fetchRobots() async {
    final robots = await _authApi.getRobots();
    return robots.map(_toSummary).toList(growable: false);
  }

  @override
  Future<List<RobotSummary>> syncRobots({RobotSummary? selectedRobot}) =>
      fetchRobots();

  @override
  Future<List<RobotSummary>> deactivateRobot(String robotName) => fetchRobots();

  @override
  Future<String> requestRobotToken(String robotId) =>
      _authApi.getRobotToken(robotId);

  RobotSummary _toSummary(AuthRobot r) {
    // /robots yalnizca KAYIT bilgisini doner: online/offline durumu + adres.
    // Pil/hiz/gecikme gibi CANLI degerler burada YOK; onlar robota baglanildiktan
    // sonra WS telemetri (robot_status / sensor_status) ile gelir.
    final online = r.status.toLowerCase() == 'online';
    return RobotSummary(
      name: r.name,
      status: online ? RobotStatus.active : RobotStatus.inactive,
      connection: online ? RobotConnection.stable : RobotConnection.limited,
      battery: 0, // /robots pil dondurmuyor — kartta canli veri yok
      latencyMs: 0,
      speedText: '-',
      robotId: r.robotId,
      host: r.host,
      port: r.port,
    );
  }
}

/// Backend baglantisi gelene kadar robot verilerini bellekten sunar.
class InMemoryRobotService implements RobotService {
  final List<RobotSummary> _robots = [
    const RobotSummary(
      name: 'Atlas-01',
      status: RobotStatus.active,
      connection: RobotConnection.stable,
      battery: 88,
      latencyMs: 12.1,
      speedText: '0.42 m/s',
    ),
    const RobotSummary(
      name: 'Kasif-03',
      status: RobotStatus.ready,
      connection: RobotConnection.local,
      battery: 73,
      latencyMs: 18.4,
      speedText: '0.36 m/s',
    ),
    const RobotSummary(
      name: 'Termal-X',
      status: RobotStatus.maintenance,
      connection: RobotConnection.limited,
      battery: 42,
      latencyMs: 31.8,
      speedText: '0.12 m/s',
    ),
    const RobotSummary(
      name: 'Scout-07',
      status: RobotStatus.active,
      connection: RobotConnection.stable,
      battery: 96,
      latencyMs: 9.7,
      speedText: '0.58 m/s',
    ),
  ];

  @override
  Future<List<RobotSummary>> fetchRobots() async {
    await Future<void>.delayed(AppSpacing.normal);
    return List<RobotSummary>.unmodifiable(_robots);
  }

  @override
  Future<List<RobotSummary>> syncRobots({RobotSummary? selectedRobot}) async {
    await Future<void>.delayed(AppSpacing.normal);

    if (selectedRobot != null) {
      final index = _robots.indexWhere((robot) => robot.name == selectedRobot.name);
      final normalizedRobot = selectedRobot.copyWith(status: RobotStatus.active);

      if (index >= 0) {
        _robots[index] = normalizedRobot;
      } else {
        _robots.insert(0, normalizedRobot);
      }
    }

    return List<RobotSummary>.unmodifiable(_robots);
  }

  @override
  Future<List<RobotSummary>> deactivateRobot(String robotName) async {
    await Future<void>.delayed(AppSpacing.smooth);
    final index = _robots.indexWhere((robot) => robot.name == robotName);
    if (index >= 0) {
      _robots[index] = _robots[index].copyWith(status: RobotStatus.inactive);
    }
    return List<RobotSummary>.unmodifiable(_robots);
  }

  @override
  Future<String> requestRobotToken(String robotId) async {
    await Future<void>.delayed(AppSpacing.fast);
    return 'mock-robot-token';
  }
}
