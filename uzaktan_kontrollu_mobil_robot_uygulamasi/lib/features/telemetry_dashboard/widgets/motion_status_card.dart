import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/dashboard_localization.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/models/dashboard_data.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/dashboard_card.dart';

/// 8. Hareket durumu karti: linear/angular hiz, mevcut/son komut ve bakis yonu.
class MotionStatusCard extends StatelessWidget {
  const MotionStatusCard({super.key, required this.data});

  final MotionStatusData data;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      title: context.l10n.dashboardMotionTitle,
      icon: Icons.navigation_rounded,
      iconColor: AppColors.telemetrySpeed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: DashboardMetricTile(
                  icon: Icons.straighten_rounded,
                  label: context.l10n.dashboardLinearSpeed,
                  value: data.linearSpeed == null
                      ? DashboardData.noData
                      : '${data.linearSpeed!.toStringAsFixed(2)} m/s',
                  color: AppColors.telemetrySpeed,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: DashboardMetricTile(
                  icon: Icons.rotate_right_rounded,
                  label: context.l10n.dashboardAngularSpeed,
                  value: data.angularSpeed == null
                      ? DashboardData.noData
                      : '${data.angularSpeed!.toStringAsFixed(2)} rad/s',
                  color: AppColors.telemetryLatency,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          DashboardMetricTile(
            icon: Icons.history_rounded,
            label: context.l10n.dashboardLastCommand,
            value: data.lastCommand == null
                ? DashboardData.noData
                : context.localizeDashboardDirection(data.lastCommand!),
            color: AppColors.robotIdle,
          ),
        ],
      ),
    );
  }
}
