import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/config/app_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/models/robot_summary.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/services/robot_service.dart';

/// Robot secim sayfasinda liste yukleme ve secilen robota baglanma hazirligini
/// (robot-token alma + adres ayarlama) yonetir.
class RobotSelectorViewModel extends ChangeNotifier {
  RobotSelectorViewModel(this._robotService);

  final RobotService _robotService;

  bool _isLoading = false;
  String? _errorMessageKey;
  List<RobotSummary> _robots = const [];

  // Robot secildiginde token alinirken hangi robotun hazirlandigini tutar.
  String? _preparingRobotName;

  bool get isLoading => _isLoading;
  String? get errorMessageKey => _errorMessageKey;
  List<RobotSummary> get robots => _robots;

  /// Su an token'i alinmakta olan robotun adi (yoksa null) — kartta spinner icin.
  String? get preparingRobotName => _preparingRobotName;
  bool get isPreparing => _preparingRobotName != null;

  Future<void> load() async {
    _isLoading = true;
    _errorMessageKey = null;
    notifyListeners();

    try {
      _robots = await _robotService.fetchRobots();
    } catch (_) {
      _errorMessageKey = 'robot_list_load_failed';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Secilen robota baglanma hazirligi:
  ///   1) auth sunucusundan robota-ozel token al (`/auth/robot-token`),
  ///   2) robotun adresini ([AppConfig]) ve token'i ayarla.
  /// Basariliysa true doner; cagiran taraf ana ekrana gecer.
  Future<bool> prepareRobot(RobotSummary robot) async {
    if (isPreparing) return false;

    _errorMessageKey = null;
    _preparingRobotName = robot.name;
    notifyListeners();

    try {
      // robotId yoksa (mock veri) string ID turetilemez; adres varsa yine de
      // baglanmayi dene, token bos kalir.
      final robotId = robot.robotId;
      if (robotId != null && robotId.isNotEmpty) {
        final token = await _robotService.requestRobotToken(robotId);
        AppConfig.setRobotToken(token);
        // Hata ayiklama: bu token'i kopyalayip tarayicida deneyebilirsin.
        debugPrint('ROBOT_ID istenen=$robotId');
        debugPrint('ROBOT_TOKEN=$token');
      }

      if (robot.host != null && robot.port != null) {
        AppConfig.setRobotEndpoint(robot.host!, robot.port!);
      }
      // Hata ayiklama: robota hangi adresten baglanildigini gosterir.
      debugPrint('ROBOT ENDPOINT -> baseUrl=${AppConfig.baseUrl}  ws=${AppConfig.wsUrl}');
      return true;
    } catch (_) {
      _errorMessageKey = 'robot_token_failed';
      return false;
    } finally {
      _preparingRobotName = null;
      notifyListeners();
    }
  }
}
