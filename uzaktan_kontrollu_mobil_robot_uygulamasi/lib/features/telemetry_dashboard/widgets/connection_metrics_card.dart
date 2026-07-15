import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/models/dashboard_data.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/dashboard_card.dart';

/// 2. Baglanti ve performans karti: WebSocket, kamera akisi, gecikme, FPS.
class ConnectionMetricsCard extends StatelessWidget {
  const ConnectionMetricsCard({super.key, required this.data});

  final ConnectionMetricsData data;

  @override
  Widget build(BuildContext context) {
    final wsActive = data.webSocketState == DashboardLinkState.active;
    final streamActive = data.cameraStreamState == DashboardLinkState.active;

    return DashboardCard(
      title: context.l10n.dashboardConnectionTitle,
      icon: Icons.insights_rounded,
      iconColor: AppColors.telemetryConnection,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DashboardMetricTile(
                  icon: Icons.cable_rounded,
                  label: 'WebSocket',
                  value: wsActive
                      ? context.l10n.connectionConnected
                      : context.l10n.connectionDisconnected,
                  color:
                      wsActive ? AppColors.telemetryConnection : AppColors.error,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: DashboardMetricTile(
                  icon: Icons.videocam_rounded,
                  label: context.l10n.dashboardStreamLabel,
                  value: streamActive
                      ? context.l10n.dashboardActive
                      : context.l10n.dashboardInactive,
                  color: streamActive ? AppColors.secondary : AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          // FPS her zaman; Performans (real_time_factor) varsa yaninda gosterilir.
          if (data.realTimeFactor != null)
            Row(
              children: [
                Expanded(
                  child: DashboardMetricTile(
                    icon: Icons.timeline_rounded,
                    label: context.l10n.dashboardFpsLabel,
                    value: data.fps == null ? DashboardData.noData : '${data.fps} FPS',
                    color: AppColors.telemetrySpeed,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: DashboardMetricTile(
                    icon: Icons.memory_rounded,
                    label: context.l10n.dashboardPerformanceLabel,
                    value: '${data.realTimeFactor!.toStringAsFixed(2)}x',
                    color: AppColors.telemetryAction,
                  ),
                ),
              ],
            )
          else
            DashboardMetricTile(
              icon: Icons.timeline_rounded,
              label: context.l10n.dashboardFpsLabel,
              value: '${data.fps} FPS',
              color: AppColors.telemetrySpeed,
            ),
        ],
      ),
    );
  }
}
