class MotionCommand {
  const MotionCommand({
    required this.linear,
    required this.angular,
  });

  final double linear;
  final double angular;

  factory MotionCommand.stop() {
    return const MotionCommand(
      linear: 0,
      angular: 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'linear': linear,
      'angular': angular,
    };
  }

  @override
  String toString() {
    return 'MotionCommand(linear: $linear, angular: $angular)';
  }
}
