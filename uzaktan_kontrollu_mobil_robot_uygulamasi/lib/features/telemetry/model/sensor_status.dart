import 'dart:math' as math;

/// `/ws` `type:"sensor_status"` mesaji.
///
/// Robotun sensor katmaninin (LiDAR, IMU, tekerlek enkoderleri, pil, sicaklik,
/// kamera FPS'leri ve simulasyon performansi) anlik degerlerini tasir. Backend
/// pek cok alani sensor mevcut degilse `null` / `available:false` gonderebilir;
/// bu yuzden tum sayisal alanlar null-guvenli cozulur.
class SensorStatus {
  const SensorStatus({
    required this.lidar,
    required this.motion,
    required this.imu,
    required this.wheels,
    required this.performance,
    required this.cameraFps,
    required this.battery,
    required this.temperature,
  });

  final LidarReading lidar;
  final MotionReading motion;
  final ImuReading imu;
  final WheelReading wheels;
  final PerformanceReading performance;
  final CameraFpsReading cameraFps;
  final BatteryReading battery;
  final TemperatureReading temperature;

  factory SensorStatus.fromJson(Map<String, dynamic> json) {
    return SensorStatus(
      lidar: LidarReading.fromJson(_asMap(json['lidar'])),
      motion: MotionReading.fromJson(_asMap(json['motion'])),
      imu: ImuReading.fromJson(_asMap(json['imu'])),
      wheels: WheelReading.fromJson(_asMap(json['wheels'])),
      performance: PerformanceReading.fromJson(_asMap(json['performance'])),
      cameraFps: CameraFpsReading.fromJson(_asMap(json['camera_fps'])),
      battery: BatteryReading.fromJson(_asMap(json['battery'])),
      temperature: TemperatureReading.fromJson(_asMap(json['temperature'])),
    );
  }

  /// Verilen kamera adinin (`rgb`/`depth`/`night`/`thermal`) FPS degeri.
  double fpsFor(String camera) => cameraFps.forCamera(camera);
}

/// LiDAR mesafe okumalari (metre). `null` = ilgili yonde olcum yok.
class LidarReading {
  const LidarReading({
    required this.available,
    required this.front,
    required this.left,
    required this.right,
    required this.min,
    required this.max,
    required this.rangeMin,
    required this.rangeMax,
  });

  final bool available;
  final double? front;
  final double? left;
  final double? right;
  final double? min;
  final double? max;
  final double? rangeMin;
  final double? rangeMax;

  factory LidarReading.fromJson(Map<String, dynamic> json) {
    return LidarReading(
      available: json['available'] as bool? ?? false,
      front: _toDouble(json['front']),
      left: _toDouble(json['left']),
      right: _toDouble(json['right']),
      min: _toDouble(json['min']),
      max: _toDouble(json['max']),
      rangeMin: _toDouble(json['range_min']),
      rangeMax: _toDouble(json['range_max']),
    );
  }
}

/// Olculen (komut degil) anlik hareket: dogrusal/acisal hiz ve yon.
class MotionReading {
  const MotionReading({
    required this.linearSpeed,
    required this.angularSpeed,
    required this.heading,
  });

  /// m/s.
  final double linearSpeed;

  /// rad/s.
  final double angularSpeed;

  /// Yon acisi (radyan).
  final double heading;

  factory MotionReading.fromJson(Map<String, dynamic> json) {
    return MotionReading(
      linearSpeed: _toDouble(json['linear_speed']) ?? 0,
      angularSpeed: _toDouble(json['angular_speed']) ?? 0,
      heading: _toDouble(json['heading']) ?? 0,
    );
  }
}

/// IMU verisi: acisal hiz, dogrusal ivme ve oryantasyon (kuaternion).
class ImuReading {
  const ImuReading({
    required this.available,
    required this.angularVelocity,
    required this.linearAcceleration,
    required this.orientation,
  });

  final bool available;

  /// (x, y, z) acisal hiz (rad/s).
  final Vector3 angularVelocity;

  /// (x, y, z) dogrusal ivme (m/s^2).
  final Vector3 linearAcceleration;

  /// (x, y, z, w) oryantasyon kuaternionu.
  final Quaternion orientation;

  factory ImuReading.fromJson(Map<String, dynamic> json) {
    return ImuReading(
      available: json['available'] as bool? ?? false,
      angularVelocity: Vector3.fromJson(_asMap(json['angular_velocity'])),
      linearAcceleration: Vector3.fromJson(_asMap(json['linear_acceleration'])),
      orientation: Quaternion.fromJson(_asMap(json['orientation'])),
    );
  }
}

/// Tekerlek enkoderleri: isimler + konum (rad) ve hiz (rad/s) dizileri.
class WheelReading {
  const WheelReading({
    required this.available,
    required this.names,
    required this.positions,
    required this.velocities,
  });

  final bool available;
  final List<String> names;
  final List<double> positions;
  final List<double> velocities;

  /// Tekerleklerin ortalama mutlak hizi (rad/s); veri yoksa null.
  double? get averageSpeed {
    if (velocities.isEmpty) return null;
    final total = velocities.fold<double>(0, (sum, v) => sum + v.abs());
    return total / velocities.length;
  }

  factory WheelReading.fromJson(Map<String, dynamic> json) {
    return WheelReading(
      available: json['available'] as bool? ?? false,
      names: (json['names'] as List?)?.map((e) => '$e').toList(growable: false) ??
          const [],
      positions: _toDoubleList(json['positions']),
      velocities: _toDoubleList(json['velocities']),
    );
  }
}

/// Simulasyon/calisma performansi (Gazebo gercek-zaman carpani).
class PerformanceReading {
  const PerformanceReading({
    required this.available,
    required this.realTimeFactor,
  });

  final bool available;

  /// 1.0 = gercek zamanli; < 1.0 = yavas calisiyor.
  final double? realTimeFactor;

  factory PerformanceReading.fromJson(Map<String, dynamic> json) {
    return PerformanceReading(
      available: json['available'] as bool? ?? false,
      realTimeFactor: _toDouble(json['real_time_factor']),
    );
  }
}

/// Kamera basina anlik FPS degerleri.
class CameraFpsReading {
  const CameraFpsReading({
    required this.rgb,
    required this.depth,
    required this.night,
    required this.thermal,
  });

  final double rgb;
  final double depth;
  final double night;
  final double thermal;

  double forCamera(String camera) {
    switch (camera) {
      case 'depth':
        return depth;
      case 'night':
        return night;
      case 'thermal':
        return thermal;
      case 'rgb':
      default:
        return rgb;
    }
  }

  factory CameraFpsReading.fromJson(Map<String, dynamic> json) {
    return CameraFpsReading(
      rgb: _toDouble(json['rgb']) ?? 0,
      depth: _toDouble(json['depth']) ?? 0,
      night: _toDouble(json['night']) ?? 0,
      thermal: _toDouble(json['thermal']) ?? 0,
    );
  }
}

/// Pil durumu. `status`/`health` ROS `BatteryState` kodlaridir.
class BatteryReading {
  const BatteryReading({
    required this.available,
    required this.percentage,
    required this.voltage,
    required this.current,
    required this.status,
    required this.health,
  });

  final bool available;
  final double? percentage;
  final double? voltage;

  /// Akim (A). Negatif = desarj, pozitif = sarj.
  final double? current;
  final int? status;
  final int? health;

  /// Akim isaretine gore sarj oluyor mu (current > 0).
  bool get isCharging => (current ?? -1) > 0;

  factory BatteryReading.fromJson(Map<String, dynamic> json) {
    return BatteryReading(
      available: json['available'] as bool? ?? false,
      percentage: _toDouble(json['percentage']),
      voltage: _toDouble(json['voltage']),
      current: _toDouble(json['current']),
      status: (json['status'] as num?)?.toInt(),
      health: (json['health'] as num?)?.toInt(),
    );
  }
}

/// Sistem/govde sicakligi.
class TemperatureReading {
  const TemperatureReading({
    required this.available,
    required this.value,
    required this.unit,
  });

  final bool available;
  final double? value;

  /// Olcum birimi (orn. 'C').
  final String unit;

  factory TemperatureReading.fromJson(Map<String, dynamic> json) {
    return TemperatureReading(
      available: json['available'] as bool? ?? false,
      value: _toDouble(json['value']),
      unit: json['unit'] as String? ?? 'C',
    );
  }
}

/// 3 bilesenli vektor (IMU ivme/acisal hiz icin).
class Vector3 {
  const Vector3({required this.x, required this.y, required this.z});

  final double x;
  final double y;
  final double z;

  factory Vector3.fromJson(Map<String, dynamic> json) {
    return Vector3(
      x: _toDouble(json['x']) ?? 0,
      y: _toDouble(json['y']) ?? 0,
      z: _toDouble(json['z']) ?? 0,
    );
  }
}

/// Oryantasyon kuaternionu (x, y, z, w).
class Quaternion {
  const Quaternion({
    required this.x,
    required this.y,
    required this.z,
    required this.w,
  });

  final double x;
  final double y;
  final double z;
  final double w;

  /// Kuaterniondan yuvarlanma acisi (roll, X ekseni) — derece.
  double get rollDeg => _toDeg(
        math.atan2(2 * (w * x + y * z), 1 - 2 * (x * x + y * y)),
      );

  /// Yunuslama acisi (pitch, Y ekseni) — derece. [-90, 90] araligina kelepcelenir.
  double get pitchDeg {
    final sinp = (2 * (w * y - z * x)).clamp(-1.0, 1.0);
    return _toDeg(math.asin(sinp));
  }

  /// Sapma acisi (yaw, Z ekseni) — derece.
  double get yawDeg => _toDeg(
        math.atan2(2 * (w * z + x * y), 1 - 2 * (y * y + z * z)),
      );

  static double _toDeg(double rad) => rad * 180 / math.pi;

  factory Quaternion.fromJson(Map<String, dynamic> json) {
    return Quaternion(
      x: _toDouble(json['x']) ?? 0,
      y: _toDouble(json['y']) ?? 0,
      z: _toDouble(json['z']) ?? 0,
      w: _toDouble(json['w']) ?? 1,
    );
  }
}

// ---- Ortak null-guvenli cozumleme yardimcilari ----

Map<String, dynamic> _asMap(Object? raw) =>
    raw is Map<String, dynamic> ? raw : const {};

double? _toDouble(Object? raw) => (raw as num?)?.toDouble();

List<double> _toDoubleList(Object? raw) {
  if (raw is! List) return const [];
  return raw
      .map((e) => (e as num?)?.toDouble() ?? 0)
      .toList(growable: false);
}
