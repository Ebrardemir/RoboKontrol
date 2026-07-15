/// Robotun operasyonel durumu. Dilden bagimsizdir; ekrana yazilacak metin
/// sunum katmaninda (home_localization) cevrilir.
///
/// [inactive]: robot listeden silinmek yerine pasife alindiginda bu duruma gecer.
enum RobotStatus { active, ready, maintenance, inactive }

/// Robotun baglanti kalitesi. Dilden bagimsizdir.
enum RobotConnection { stable, local, limited }

/// Robot kartlari ve detay ekranlari icin ozet veri modeli.
class RobotSummary {
  const RobotSummary({
    required this.name,
    required this.status,
    required this.connection,
    required this.battery,
    required this.latencyMs,
    required this.speedText,
    this.robotId,
    this.host,
    this.port,
  });

  final String name;
  final RobotStatus status;
  final RobotConnection connection;
  final int battery;
  final double latencyMs;
  final String speedText;

  /// Auth sunucusundaki string kimlik (orn. "robot_2"). robot-token bununla
  /// istenir. Mock veride null olabilir.
  final String? robotId;

  /// Robot backend'inin ayni agdaki adresi (IP:port). Null ise [AppConfig]
  /// varsayilani kullanilir.
  final String? host;
  final int? port;

  String get batteryText => '%$battery';
  String get latencyText => '${latencyMs.toStringAsFixed(1)} ms';

  /// Bu robota gercekten baglanilabilir mi (robotId + adres var mi)?
  bool get isConnectable => robotId != null && host != null && port != null;

  RobotSummary copyWith({
    String? name,
    RobotStatus? status,
    RobotConnection? connection,
    int? battery,
    double? latencyMs,
    String? speedText,
    String? robotId,
    String? host,
    int? port,
  }) {
    return RobotSummary(
      name: name ?? this.name,
      status: status ?? this.status,
      connection: connection ?? this.connection,
      battery: battery ?? this.battery,
      latencyMs: latencyMs ?? this.latencyMs,
      speedText: speedText ?? this.speedText,
      robotId: robotId ?? this.robotId,
      host: host ?? this.host,
      port: port ?? this.port,
    );
  }
}
