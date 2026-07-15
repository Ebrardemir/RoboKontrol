import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/sensor_status.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/viewmodel/telemetry_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/dashboard_card.dart';

/// IMU karti: `sensor_status.imu`'dan acisal hiz, dogrusal ivme ve
/// kuaterniondan turetilen yonelim (roll/pitch/yaw) degerlerini gosterir.
///
/// Paylasilan [TelemetryViewModel]'i dogrudan dinler; IMU verisi yoksa
/// (available:false) uydurma deger uretmez, "veri yok" durumu gosterir.
class ImuCard extends StatelessWidget {
  const ImuCard({super.key});

  @override
  Widget build(BuildContext context) {
    final telemetry = context.read<TelemetryViewModel>();

    return DashboardCard(
      title: context.l10n.dashboardImuTitle,
      icon: Icons.threed_rotation_rounded,
      iconColor: AppColors.telemetryConnection,
      child: ValueListenableBuilder<SensorStatus?>(
        valueListenable: telemetry.sensorStatus,
        builder: (context, sensors, _) {
          final imu = sensors?.imu;
          final available = imu?.available ?? false;
          if (imu == null || !available) {
            return _ImuUnavailable();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Vector3Tile(
                icon: Icons.explore_rounded,
                label: context.l10n.dashboardImuOrientation,
                color: AppColors.secondary,
                x: imu.orientation.rollDeg,
                y: imu.orientation.pitchDeg,
                z: imu.orientation.yawDeg,
                unit: '°',
              ),
              const SizedBox(height: AppSpacing.xs),
              _Vector3Tile(
                icon: Icons.rotate_right_rounded,
                label: context.l10n.dashboardImuAngularVelocity,
                color: AppColors.telemetryLatency,
                x: imu.angularVelocity.x,
                y: imu.angularVelocity.y,
                z: imu.angularVelocity.z,
                unit: ' rad/s',
              ),
              const SizedBox(height: AppSpacing.xs),
              _Vector3Tile(
                icon: Icons.speed_rounded,
                label: context.l10n.dashboardImuAcceleration,
                color: AppColors.telemetrySpeed,
                x: imu.linearAcceleration.x,
                y: imu.linearAcceleration.y,
                z: imu.linearAcceleration.z,
                unit: ' m/s²',
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Tek bir 3 bilesenli vektoru (X/Y/Z) etiket + renk ile gosteren satir.
class _Vector3Tile extends StatelessWidget {
  const _Vector3Tile({
    required this.icon,
    required this.label,
    required this.color,
    required this.x,
    required this.y,
    required this.z,
    required this.unit,
  });

  final IconData icon;
  final String label;
  final Color color;
  final double x;
  final double y;
  final double z;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: AppSpacing.brMd,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: _AxisValue(axis: 'X', value: x, unit: unit)),
              Expanded(child: _AxisValue(axis: 'Y', value: y, unit: unit)),
              Expanded(child: _AxisValue(axis: 'Z', value: z, unit: unit)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AxisValue extends StatelessWidget {
  const _AxisValue({
    required this.axis,
    required this.value,
    required this.unit,
  });

  final String axis;
  final double value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RichText(
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: Theme.of(context).textTheme.labelSmall,
        children: [
          TextSpan(
            text: '$axis ',
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: '${value.toStringAsFixed(2)}$unit',
            style: TextStyle(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImuUnavailable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            Icons.sensors_off_rounded,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            context.l10n.dashboardImuUnavailable,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
