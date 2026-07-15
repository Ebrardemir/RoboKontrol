/// `/ws` `type:"robot_status"` mesaji (yaklasik saniyede 1).
class RobotStatus {
  const RobotStatus({
    required this.online,
    required this.connection,
    required this.battery,
    required this.activeCamera,
    required this.cameras,
    required this.activeRecordings,
    required this.lastLinear,
    required this.lastAngular,
    required this.lastCmdAge,
  });

  /// Robot node calisiyor mu.
  final bool online;

  /// 'connected' / 'disconnected'.
  final String connection;

  /// Pil yuzdesi (backend simdilik null gonderiyor).
  final int? battery;

  /// Secili kamera ('rgb' / 'depth' / 'night' / 'thermal').
  final String activeCamera;

  /// Kameradan frame geliyor mu (kamera adi → bool).
  final Map<String, bool> cameras;

  /// Hangi kamerada kayit acik (kamera adi → bool).
  final Map<String, bool> activeRecordings;

  /// Son hareket komutu.
  final double? lastLinear;
  final double? lastAngular;

  /// Son komuttan bu yana gecen sure (sn).
  final double? lastCmdAge;

  bool get isConnected => connection.toLowerCase() == 'connected';

  factory RobotStatus.fromJson(Map<String, dynamic> json) {
    final lastCmd = json['last_cmd'];
    return RobotStatus(
      online: json['online'] as bool? ?? false,
      connection: json['connection'] as String? ?? 'disconnected',
      battery: (json['battery'] as num?)?.toInt(),
      activeCamera: json['active_camera'] as String? ?? 'rgb',
      cameras: _boolMap(json['cameras']),
      activeRecordings: _boolMap(json['active_recordings']),
      lastLinear: lastCmd is Map ? (lastCmd['linear'] as num?)?.toDouble() : null,
      lastAngular:
          lastCmd is Map ? (lastCmd['angular'] as num?)?.toDouble() : null,
      lastCmdAge: (json['last_cmd_age'] as num?)?.toDouble(),
    );
  }

  static Map<String, bool> _boolMap(Object? raw) {
    if (raw is! Map) return const {};
    return raw.map((key, value) => MapEntry('$key', value == true));
  }
}
