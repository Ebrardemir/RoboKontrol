import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/robot_pose.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/viewmodel/telemetry_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/widgets/occupancy_map_view.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/dashboard_card.dart';

/// 6. LiDAR / harita: backend'den gelen gerçek occupancy grid'i (`type:map`)
/// ve robot konumunu/yönünü (`type:robot_pose`) gösterir.
///
/// Paylaşılan [TelemetryViewModel]'i okur; anasayfadaki Lidar sekmesiyle aynı
/// [OccupancyMapView] motorunu kullanır (tek kaynak, çift gösterim).
class MapPreviewCard extends StatelessWidget {
  const MapPreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final telemetry = context.read<TelemetryViewModel>();

    return DashboardCard(
      title: context.l10n.dashboardMapTitle,
      icon: Icons.radar_rounded,
      iconColor: AppColors.info,
      trailing: ValueListenableBuilder<RobotPose?>(
        valueListenable: telemetry.pose,
        builder: (context, pose, _) {
          if (pose == null) return const SizedBox.shrink();
          final deg = ((pose.yaw * 180 / math.pi) % 360 + 360) % 360;
          return DashboardStatusBadge(
            label: context.l10n.mapHeading(deg.toStringAsFixed(0)),
            color: AppColors.secondary,
            icon: Icons.explore_rounded,
          );
        },
      ),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: ClipRRect(
          borderRadius: AppSpacing.brMd,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppColors.stageGradient,
              borderRadius: AppSpacing.brMd,
              border: Border.all(color: AppColors.panelDarkBorder),
            ),
            child: Stack(
              children: [
                const Positioned.fill(child: OccupancyMapView(compact: true)),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: DashboardStatusBadge(
                      label: 'LiDAR',
                      color: AppColors.info,
                      icon: Icons.sensors_rounded,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
