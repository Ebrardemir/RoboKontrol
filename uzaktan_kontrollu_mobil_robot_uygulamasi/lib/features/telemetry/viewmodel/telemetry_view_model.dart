import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/config/app_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/control/services/control_socket_service.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/occupancy_map.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/robot_pose.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/robot_status.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/sensor_status.dart';

/// `/ws` uzerinden gelen canli telemetriyi
/// (`map`, `robot_status`, `robot_pose`, `sensor_status`) dinler ve tutar.
/// Kontrol ile **ayni** WebSocket'i kullanir.
///
/// Verimlilik icin her mesaj turu icin ayri [ValueNotifier] tutulur; boylece
/// 5 Hz'lik poz akisi, 1 Hz'lik durum kartlarini gereksiz yere yeniden cizdirmez.
/// Baglanti proaktif kurulur ve koparsa periyodik olarak yeniden denenir.
class TelemetryViewModel extends ChangeNotifier {
  TelemetryViewModel(this._socket) {
    _start();
  }

  final ControlSocketService _socket;

  final ValueNotifier<OccupancyMap?> map = ValueNotifier<OccupancyMap?>(null);
  final ValueNotifier<RobotStatus?> status = ValueNotifier<RobotStatus?>(null);
  final ValueNotifier<RobotPose?> pose = ValueNotifier<RobotPose?>(null);
  final ValueNotifier<SensorStatus?> sensorStatus =
      ValueNotifier<SensorStatus?>(null);

  StreamSubscription<Object?>? _subscription;
  Timer? _ensureTimer;

  // ---- Anasayfa/harita basliklari icin canli ozetler ----
  // (Degeri yoksa null; cagiran taraf mock'a duser.)

  /// Yalnizca baslik metinlerini etkileyen alanlari (durum + sensor) dinler;
  /// 5 Hz'lik poz akisini ICERMEZ, boylece basliklar gereksiz yere titremez.
  Listenable get headerListenable => Listenable.merge([status, sensorStatus]);

  /// WebSocket robot baglantisi kurulu mu (`robot_status.connection`).
  bool? get isRobotConnected => status.value?.isConnected;

  /// Pil yuzdesi: once `sensor_status`, yoksa `robot_status`.
  double? get batteryPercent =>
      sensorStatus.value?.battery.percentage ??
      status.value?.battery?.toDouble();

  /// Olculen dogrusal hiz (m/s): once `sensor_status.motion`, yoksa son komut.
  double? get linearSpeed =>
      sensorStatus.value?.motion.linearSpeed ?? status.value?.lastLinear;

  void _start() {
    _subscription = _socket.messages.listen(_handleMessage, onError: (_) {});
    _ensureConnected();
    _ensureTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _ensureConnected(),
    );
  }

  Future<void> _ensureConnected() async {
    if (_socket.isConnected) return;
    try {
      await _socket.connect(AppConfig.wsUrl);
    } catch (_) {
      // Bir sonraki periyotta tekrar denenir.
    }
  }

  void _handleMessage(Object? raw) {
    Map<String, dynamic>? data;
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) data = decoded;
      } catch (_) {
        return;
      }
    } else if (raw is Map<String, dynamic>) {
      data = raw;
    }
    if (data == null) return;

    switch (data['type']) {
      case 'map':
        final m = OccupancyMap.fromJson(data);
        debugPrint(
          'TELEMETRY map: ${m.width}x${m.height} data=${m.data.length} valid=${m.isValid}',
        );
        map.value = m;
      case 'robot_status':
        status.value = RobotStatus.fromJson(data);
      case 'pose':
      case 'robot_pose':
        pose.value = RobotPose.fromJson(data);
      case 'sensor_status':
        sensorStatus.value = SensorStatus.fromJson(data);
      default:
        debugPrint('TELEMETRY bilinmeyen type: ${data['type']}');
    }
  }

  @override
  void dispose() {
    _ensureTimer?.cancel();
    _subscription?.cancel();
    map.dispose();
    status.dispose();
    pose.dispose();
    sensorStatus.dispose();
    super.dispose();
  }
}
