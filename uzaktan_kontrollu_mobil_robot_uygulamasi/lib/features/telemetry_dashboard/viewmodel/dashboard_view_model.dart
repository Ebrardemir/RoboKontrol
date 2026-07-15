import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/models/dashboard_data.dart';

/// Dashboard ekraninin durumunu yoneten view model.
///
/// Baslangicta [DashboardData.empty] (veri-yok tabani) doner; canli telemetri
/// dashboard_panel'de withTelemetry/withSensorStatus ile birlestirilir.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({String? robotName}) : _robotName = robotName;

  final String? _robotName;

  bool _isLoading = false;
  DashboardData? _data;

  bool get isLoading => _isLoading;
  DashboardData get data => _data ?? DashboardData.empty();

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    // Bos taban: canli telemetri (`robot_status`/`sensor_status`) gelene kadar
    // kartlar "bagli degil / veri yok" gosterir. Gercek veri dashboard_panel'de
    // withTelemetry/withSensorStatus ile birlestirilir.
    _data = _robotName == null
        ? DashboardData.empty()
        : DashboardData.empty(robotName: _robotName);

    _isLoading = false;
    notifyListeners();
  }

  /// Kamera onizleme alanindaki secili kamera turunu degistirir (sadece UI).
  void selectCameraType(DashboardCameraType type) {
    final current = data;
    _data = current.copyWith(
      camera: current.camera.copyWith(selectedType: type),
    );
    notifyListeners();
  }
}
