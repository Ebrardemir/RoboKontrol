/// `/ws` `type:"robot_pose"` mesaji (yaklasik saniyede 5).
class RobotPose {
  const RobotPose({
    required this.x,
    required this.y,
    required this.z,
    required this.yaw,
  });

  /// Dunya koordinatlari (metre).
  final double x;
  final double y;
  final double z;

  /// Yon acisi (radyan).
  final double yaw;

  factory RobotPose.fromJson(Map<String, dynamic> json) {
    return RobotPose(
      x: (json['x'] as num?)?.toDouble() ?? 0,
      y: (json['y'] as num?)?.toDouble() ?? 0,
      z: (json['z'] as num?)?.toDouble() ?? 0,
      yaw: (json['yaw'] as num?)?.toDouble() ?? 0,
    );
  }
}
