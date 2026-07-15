import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/models/dashboard_data.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/dashboard_card.dart';

/// 1. Robot genel durum karti: ad, online/offline, baglanti ve son guncelleme.
class RobotStatusCard extends StatelessWidget {
  const RobotStatusCard({super.key, required this.data});

  final RobotStatusData data;

  @override
  Widget build(BuildContext context) {
    final isOnline = data.connectivity == DashboardConnectivity.online;
    final statusColor = isOnline ? AppColors.robotOnline : AppColors.robotOffline;

    return DashboardCard(
      title: context.l10n.dashboardRobotStatusTitle,
      icon: Icons.smart_toy_rounded,
      iconColor: AppColors.telemetryRobot,
      trailing: DashboardStatusBadge(
        label: isOnline
            ? context.l10n.dashboardStatusOnline
            : context.l10n.dashboardStatusOffline,
        color: statusColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.robotName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _StatusRow(
            icon: Icons.wifi_tethering_rounded,
            color: data.connectionActive
                ? AppColors.telemetryConnection
                : AppColors.robotOffline,
            label: data.connectionActive
                ? context.l10n.dashboardConnectionActive
                : context.l10n.dashboardConnectionInactive,
          ),
          const SizedBox(height: AppSpacing.xs),
          _StatusRow(
            icon: Icons.schedule_rounded,
            color: AppColors.robotIdle,
            label: '${context.l10n.dashboardLastUpdate}: '
                '${data.updatedSecondsAgo == null ? DashboardData.noData : context.l10n.dashboardSecondsAgo(data.updatedSecondsAgo!)}',
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: AppDimensions.iconSm, color: color),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
