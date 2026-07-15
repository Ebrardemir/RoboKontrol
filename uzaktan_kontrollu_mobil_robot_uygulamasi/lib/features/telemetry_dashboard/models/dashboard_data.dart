import 'dart:math' as math;

import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/robot_status.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/sensor_status.dart';

/// Robotun cevrimici/cevrimdisi durumunu temsil eder.
enum DashboardConnectivity { online, offline }

/// Bir baglanti veya akisin aktiflik durumunu temsil eder.
enum DashboardLinkState { active, inactive }

/// Batarya ve sistem genel saglik etiketini temsil eder.
enum DashboardHealth { normal, warning, critical }

/// Guc kaynaginin sarj/desarj durumunu temsil eder.
enum DashboardPowerState { charging, discharging }

/// Canli kamera onizleme alanindaki kamera turleri.
enum DashboardCameraType { rgb, depth, night, thermal }

/// Sensor listesinde gosterilecek sensor turleri.
enum DashboardSensorType {
  lidar,
  rgbCamera,
  depthCamera,
  nightVisionCamera,
  thermalCamera,
  battery,
  temperature,
  encoder,
  speed,
  wheelRotation,
  heading,
}

/// Tekil sensorun anlik calisma durumu.
enum DashboardSensorState { online, offline, warning }

/// Robotun yon/komut bilgisini temsil eden anahtarlar (localization ile esler).
enum DashboardDirection {
  center,
  forward,
  backward,
  left,
  right,
  forwardLeft,
  forwardRight,
  backwardLeft,
  backwardRight,
}

/// 1. Robot genel durum karti verisi.
class RobotStatusData {
  const RobotStatusData({
    required this.robotName,
    required this.connectivity,
    required this.connectionActive,
    required this.updatedSecondsAgo,
  });

  final String robotName;
  final DashboardConnectivity connectivity;
  final bool connectionActive;

  /// Son komuttan bu yana gecen sure (sn); canli veri yoksa null.
  final int? updatedSecondsAgo;
}

/// 2. Baglanti ve performans karti verisi.
class ConnectionMetricsData {
  const ConnectionMetricsData({
    required this.webSocketState,
    required this.cameraStreamState,
    required this.fps,
    this.realTimeFactor,
  });

  final DashboardLinkState webSocketState;
  final DashboardLinkState cameraStreamState;

  /// Aktif kameranin FPS'i; canli veri yoksa null.
  final int? fps;

  /// Gazebo gercek-zaman carpani (`sensor_status.performance`); yoksa null.
  final double? realTimeFactor;
}

/// 3. Batarya ve sistem durumu karti verisi.
class BatterySystemData {
  const BatterySystemData({
    required this.batteryPercent,
    required this.temperatureC,
    required this.powerState,
    required this.health,
  });

  /// Pil yuzdesi; canli veri yoksa null.
  final int? batteryPercent;

  /// Sicaklik (°C); canli veri yoksa null.
  final double? temperatureC;
  final DashboardPowerState powerState;
  final DashboardHealth health;
}

/// 4. Canli kamera onizleme alani verisi.
class CameraPreviewData {
  const CameraPreviewData({
    required this.selectedType,
    required this.availableTypes,
  });

  final DashboardCameraType selectedType;
  final List<DashboardCameraType> availableTypes;

  CameraPreviewData copyWith({
    DashboardCameraType? selectedType,
    List<DashboardCameraType>? availableTypes,
  }) {
    return CameraPreviewData(
      selectedType: selectedType ?? this.selectedType,
      availableTypes: availableTypes ?? this.availableTypes,
    );
  }
}

/// 7. Tekil sensor durumu satiri.
class SensorStatusItem {
  const SensorStatusItem({
    required this.type,
    required this.state,
    required this.valueText,
  });

  final DashboardSensorType type;
  final DashboardSensorState state;
  final String valueText;
}

/// 8. Hareket durumu karti verisi.
class MotionStatusData {
  const MotionStatusData({
    required this.linearSpeed,
    required this.angularSpeed,
    required this.lastCommand,
  });

  /// Dogrusal hiz (m/s); canli veri yoksa null.
  final double? linearSpeed;

  /// Acisal hiz (rad/s); canli veri yoksa null.
  final double? angularSpeed;

  /// Son komut yonu; canli veri yoksa null.
  final DashboardDirection? lastCommand;
}

/// Tum dashboard ekrani icin tek noktada toplanan veri modelidir.
///
/// [DashboardData.empty] bos taban verir; canli `robot_status`/`sensor_status`
/// geldikce [withTelemetry]/[withSensorStatus] gercek degerlerle birlestirir.
class DashboardData {
  const DashboardData({
    required this.robotStatus,
    required this.connectionMetrics,
    required this.batterySystem,
    required this.camera,
    required this.sensors,
    required this.motion,
  });

  final RobotStatusData robotStatus;
  final ConnectionMetricsData connectionMetrics;
  final BatterySystemData batterySystem;
  final CameraPreviewData camera;
  final List<SensorStatusItem> sensors;
  final MotionStatusData motion;

  DashboardData copyWith({
    RobotStatusData? robotStatus,
    ConnectionMetricsData? connectionMetrics,
    BatterySystemData? batterySystem,
    CameraPreviewData? camera,
    List<SensorStatusItem>? sensors,
    MotionStatusData? motion,
  }) {
    return DashboardData(
      robotStatus: robotStatus ?? this.robotStatus,
      connectionMetrics: connectionMetrics ?? this.connectionMetrics,
      batterySystem: batterySystem ?? this.batterySystem,
      camera: camera ?? this.camera,
      sensors: sensors ?? this.sensors,
      motion: motion ?? this.motion,
    );
  }

  /// Bu mock veriyi backend `robot_status` ile birleştirir: backend'in sağladığı
  /// alanlar (durum, bağlantı, aktif kamera, son komut, pil) gerçek; sağlanmayanlar
  /// (sensörler, algılamalar, harita, fps/latency) mock kalır.
  DashboardData withTelemetry(RobotStatus s) {
    return copyWith(
      robotStatus: RobotStatusData(
        robotName: robotStatus.robotName,
        connectivity: s.online
            ? DashboardConnectivity.online
            : DashboardConnectivity.offline,
        connectionActive: s.isConnected,
        updatedSecondsAgo: s.lastCmdAge?.round(),
      ),
      connectionMetrics: ConnectionMetricsData(
        webSocketState:
            s.isConnected ? DashboardLinkState.active : DashboardLinkState.inactive,
        cameraStreamState: (s.cameras[s.activeCamera] ?? false)
            ? DashboardLinkState.active
            : DashboardLinkState.inactive,
        fps: connectionMetrics.fps,
        realTimeFactor: connectionMetrics.realTimeFactor,
      ),
      camera: camera.copyWith(selectedType: _cameraTypeFromName(s.activeCamera)),
      motion: MotionStatusData(
        linearSpeed: s.lastLinear,
        angularSpeed: s.lastAngular,
        lastCommand: _directionFromCmd(s.lastLinear ?? 0, s.lastAngular ?? 0),
      ),
      batterySystem: s.battery == null
          ? batterySystem
          : BatterySystemData(
              batteryPercent: s.battery!,
              temperatureC: batterySystem.temperatureC,
              powerState: batterySystem.powerState,
              health: batterySystem.health,
            ),
      // Kamera sensor satirlarinin online/offline durumu, `cameras` haritasindan.
      sensors: [
        for (final item in sensors) _withCameraAvailability(item, s),
      ],
    );
  }

  /// Bir kamera sensor satirinin durumunu `robot_status.cameras` ile gunceller.
  static SensorStatusItem _withCameraAvailability(
    SensorStatusItem item,
    RobotStatus s,
  ) {
    final camera = _cameraNameForSensor(item.type);
    if (camera == null) return item;
    final available = s.cameras[camera] ?? false;
    return SensorStatusItem(
      type: item.type,
      state: available
          ? DashboardSensorState.online
          : DashboardSensorState.offline,
      valueText: item.valueText,
    );
  }

  /// Kamera sensor satirini backend kamera adina (`rgb`/`depth`/...) esler;
  /// kamera disindaki satirlar icin null.
  static String? _cameraNameForSensor(DashboardSensorType type) {
    switch (type) {
      case DashboardSensorType.rgbCamera:
        return 'rgb';
      case DashboardSensorType.depthCamera:
        return 'depth';
      case DashboardSensorType.nightVisionCamera:
        return 'night';
      case DashboardSensorType.thermalCamera:
        return 'thermal';
      default:
        return null;
    }
  }

  /// Mock taban + backend `sensor_status` (LiDAR/IMU/pil/sicaklik/FPS/tekerlek)
  /// verisini birlestirir. `robot_status`'tan farkli olarak burada **olculen**
  /// (komut degil) hareket, gercek pil yuzdesi/sicakligi ve aktif kameranin
  /// gercek FPS'i kullanilir. Sensor mevcut degilse (available:false) ilgili
  /// satir mock degerinde birakilir; uydurma deger uretilmez.
  DashboardData withSensorStatus(SensorStatus s) {
    final activeFps = s.fpsFor(_cameraName(camera.selectedType));

    return copyWith(
      connectionMetrics: ConnectionMetricsData(
        webSocketState: connectionMetrics.webSocketState,
        cameraStreamState: connectionMetrics.cameraStreamState,
        fps: activeFps > 0 ? activeFps.round() : connectionMetrics.fps,
        realTimeFactor: s.performance.available
            ? s.performance.realTimeFactor
            : connectionMetrics.realTimeFactor,
      ),
      batterySystem: BatterySystemData(
        batteryPercent: s.battery.percentage?.round() ??
            batterySystem.batteryPercent,
        temperatureC: s.temperature.value ?? batterySystem.temperatureC,
        powerState: s.battery.available
            ? (s.battery.isCharging
                ? DashboardPowerState.charging
                : DashboardPowerState.discharging)
            : batterySystem.powerState,
        health: _healthFromBattery(s.battery) ?? batterySystem.health,
      ),
      motion: MotionStatusData(
        linearSpeed: s.motion.linearSpeed,
        angularSpeed: s.motion.angularSpeed,
        lastCommand: motion.lastCommand,
      ),
      sensors: [
        for (final item in sensors) _withSensorValue(item, s),
      ],
    );
  }

  /// Tek bir sensor satirini, `sensor_status` icinde karsiligi varsa gercek
  /// degerle gunceller; yoksa oldugu gibi birakir.
  static SensorStatusItem _withSensorValue(
    SensorStatusItem item,
    SensorStatus s,
  ) {
    switch (item.type) {
      case DashboardSensorType.lidar:
        if (!s.lidar.available) return item;
        return SensorStatusItem(
          type: item.type,
          state: DashboardSensorState.online,
          valueText: _lidarText(s.lidar),
        );
      case DashboardSensorType.speed:
        return SensorStatusItem(
          type: item.type,
          state: DashboardSensorState.online,
          valueText: '${s.motion.linearSpeed.toStringAsFixed(2)} m/s',
        );
      case DashboardSensorType.heading:
        return SensorStatusItem(
          type: item.type,
          state: DashboardSensorState.online,
          valueText: '${_radToDeg(s.motion.heading).toStringAsFixed(0)}°',
        );
      case DashboardSensorType.wheelRotation:
        final speed = s.wheels.averageSpeed;
        if (!s.wheels.available || speed == null) return item;
        return SensorStatusItem(
          type: item.type,
          state: DashboardSensorState.online,
          valueText: '${speed.toStringAsFixed(2)} rad/s',
        );
      case DashboardSensorType.battery:
        final pct = s.battery.percentage;
        if (!s.battery.available || pct == null) return item;
        return SensorStatusItem(
          type: item.type,
          state: DashboardSensorState.online,
          valueText: '${pct.round()}%',
        );
      case DashboardSensorType.temperature:
        final value = s.temperature.value;
        if (!s.temperature.available || value == null) return item;
        return SensorStatusItem(
          type: item.type,
          state: DashboardSensorState.online,
          valueText: '${value.toStringAsFixed(1)} °${s.temperature.unit}',
        );
      case DashboardSensorType.encoder:
        if (!s.wheels.available || s.wheels.names.isEmpty) return item;
        return SensorStatusItem(
          type: item.type,
          state: DashboardSensorState.online,
          valueText: '${s.wheels.names.length} kanal',
        );
      case DashboardSensorType.rgbCamera:
      case DashboardSensorType.depthCamera:
      case DashboardSensorType.nightVisionCamera:
      case DashboardSensorType.thermalCamera:
        final camera = _cameraNameForSensor(item.type)!;
        final fps = s.cameraFps.forCamera(camera);
        if (fps <= 0) return item;
        return SensorStatusItem(
          type: item.type,
          state: item.state,
          valueText: '${fps.round()} FPS',
        );
    }
  }

  static String _lidarText(LidarReading l) {
    String fmt(double? v) => v == null ? '–' : '${v.toStringAsFixed(2)} m';
    return 'Ön ${fmt(l.front)} • Sol ${fmt(l.left)} • Sağ ${fmt(l.right)}';
  }

  static DashboardHealth? _healthFromBattery(BatteryReading b) {
    if (!b.available || b.health == null) return null;
    // ROS BatteryState health: 1 = GOOD.
    return b.health == 1 ? DashboardHealth.normal : DashboardHealth.warning;
  }

  static double _radToDeg(double rad) => (rad * 180 / math.pi % 360 + 360) % 360;

  static String _cameraName(DashboardCameraType type) {
    switch (type) {
      case DashboardCameraType.depth:
        return 'depth';
      case DashboardCameraType.night:
        return 'night';
      case DashboardCameraType.thermal:
        return 'thermal';
      case DashboardCameraType.rgb:
        return 'rgb';
    }
  }

  static DashboardCameraType _cameraTypeFromName(String name) {
    switch (name) {
      case 'depth':
        return DashboardCameraType.depth;
      case 'night':
        return DashboardCameraType.night;
      case 'thermal':
        return DashboardCameraType.thermal;
      default:
        return DashboardCameraType.rgb;
    }
  }

  static DashboardDirection _directionFromCmd(double linear, double angular) {
    const t = 0.05;
    final forward = linear > t;
    final backward = linear < -t;
    final left = angular > t;
    final right = angular < -t;
    if (forward && left) return DashboardDirection.forwardLeft;
    if (forward && right) return DashboardDirection.forwardRight;
    if (backward && left) return DashboardDirection.backwardLeft;
    if (backward && right) return DashboardDirection.backwardRight;
    if (forward) return DashboardDirection.forward;
    if (backward) return DashboardDirection.backward;
    if (left) return DashboardDirection.left;
    if (right) return DashboardDirection.right;
    return DashboardDirection.center;
  }

  /// Canli veri (`robot_status`/`sensor_status`) gelene kadar kullanilan
  /// **bos** taban: bagliliklar pasif/cevrimdisi, sayisal alanlar null,
  /// sensorler offline. Boylece backend yokken sahte "dolu" deger gosterilmez;
  /// kartlar "bagli degil / veri yok / —" gosterir. Veri gelince
  /// [withTelemetry]/[withSensorStatus] gercek degerlerle doldurur.
  factory DashboardData.empty({String robotName = '-'}) {
    return DashboardData(
      robotStatus: RobotStatusData(
        robotName: robotName,
        connectivity: DashboardConnectivity.offline,
        connectionActive: false,
        updatedSecondsAgo: null,
      ),
      connectionMetrics: const ConnectionMetricsData(
        webSocketState: DashboardLinkState.inactive,
        cameraStreamState: DashboardLinkState.inactive,
        fps: null,
      ),
      batterySystem: const BatterySystemData(
        batteryPercent: null,
        temperatureC: null,
        powerState: DashboardPowerState.discharging,
        health: DashboardHealth.normal,
      ),
      camera: const CameraPreviewData(
        selectedType: DashboardCameraType.rgb,
        availableTypes: DashboardCameraType.values,
      ),
      sensors: [
        for (final type in DashboardSensorType.values)
          SensorStatusItem(
            type: type,
            state: DashboardSensorState.offline,
            valueText: noData,
          ),
      ],
      motion: const MotionStatusData(
        linearSpeed: null,
        angularSpeed: null,
        lastCommand: null,
      ),
    );
  }

  /// Canli veri yokken sayisal alanlarda gosterilecek yer tutucu.
  static const String noData = '—';
}
