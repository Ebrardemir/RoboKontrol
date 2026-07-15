import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/config/app_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/models/robot_summary.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/services/robot_service.dart';

/// Ana kontrol ekranindaki robot, menu ve komut durumlarini yonetir.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel(
    this._robotService, {
    this.initialRobot,
  });

  final RobotService _robotService;
  final RobotSummary? initialRobot;

  final List<String> cameraModes = const ['rgb', 'thermal', 'night', 'depth'];

  bool _isLoading = false;
  String? _errorMessageKey;
  int _selectedMode = 0;
  int _selectedMenuIndex = 0;
  bool _sidebarExpanded = true;
  String _selectedAction = 'photo';
  List<RobotSummary> _robots = const [];
  RobotSummary? _activeRobot;

  bool get isLoading => _isLoading;
  String? get errorMessageKey => _errorMessageKey;
  int get selectedMode => _selectedMode;
  int get selectedMenuIndex => _selectedMenuIndex;
  bool get sidebarExpanded => _sidebarExpanded;
  String get selectedAction => _selectedAction;
  List<RobotSummary> get robots => _robots;
  RobotSummary? get activeRobot => _activeRobot;

  String get activeRobotName => _activeRobot?.name ?? '-';

  Future<void> load() async {
    _isLoading = true;
    _errorMessageKey = null;
    notifyListeners();

    try {
      _robots = await _robotService.syncRobots(selectedRobot: initialRobot);
      _activeRobot = _resolveInitialRobot(_robots, initialRobot);
    } catch (_) {
      _errorMessageKey = 'home_load_failed';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectMode(int index) {
    _selectedMode = index;
    notifyListeners();
  }

  void selectMenu(int index) {
    _selectedMenuIndex = index;
    notifyListeners();
  }

  void toggleSidebar() {
    _sidebarExpanded = !_sidebarExpanded;
    notifyListeners();
  }

  void selectAction(String value) {
    _selectedAction = value;
    notifyListeners();
  }

  void selectRobot(RobotSummary robot) {
    _activeRobot = robot;
    _selectedMenuIndex = 0;
    notifyListeners();
  }

  /// Baska bir robota GERCEKTEN gecis: yeni robot icin robot-token alir ve
  /// adresini ([AppConfig]) gunceller. Boylece WS/kamera yeni robota baglanir
  /// (sadece isim degismez). Basariliysa true; cagiran taraf ekrani yeniler.
  Future<bool> activateRobot(RobotSummary robot) async {
    try {
      final robotId = robot.robotId;
      if (robotId != null && robotId.isNotEmpty) {
        final token = await _robotService.requestRobotToken(robotId);
        AppConfig.setRobotToken(token);
      }
      if (robot.host != null && robot.port != null) {
        AppConfig.setRobotEndpoint(robot.host!, robot.port!);
      }
      _activeRobot = robot;
      _selectedMenuIndex = 0;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> deactivateRobot(String robotName) async {
    _robots = await _robotService.deactivateRobot(robotName);

    // Robot listeden silinmedigi icin aktif secim korunur; sadece aktif robot
    // pasife alindiysa elimizdeki referansi guncel (pasif) haliyle tazeleriz.
    if (_activeRobot?.name == robotName) {
      _activeRobot = _robots.firstWhere(
        (robot) => robot.name == robotName,
        orElse: () => _activeRobot!,
      );
    }

    notifyListeners();
  }

  RobotSummary? _resolveInitialRobot(
    List<RobotSummary> robots,
    RobotSummary? preferredRobot,
  ) {
    if (robots.isEmpty) return null;
    if (preferredRobot == null) return robots.first;

    return robots.firstWhere(
      (robot) => robot.name == preferredRobot.name,
      orElse: () => robots.first,
    );
  }
}
