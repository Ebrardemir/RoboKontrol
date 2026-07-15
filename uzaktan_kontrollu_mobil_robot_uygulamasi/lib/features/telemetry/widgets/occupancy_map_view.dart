import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/occupancy_map.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/robot_pose.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/viewmodel/telemetry_view_model.dart';

/// Backend'den (`type:map`) gelen occupancy grid'i çizer ve (`type:robot_pose`)
/// robot konumunu/yönünü üstüne işler. Paylaşılan [TelemetryViewModel]'i okur.
///
/// Verimli: grid yalnızca harita değişince yeniden çizilir (nadiren);
/// robot işareti poz akışıyla (5 Hz) ucuzca güncellenir.
class OccupancyMapView extends StatelessWidget {
  const OccupancyMapView({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final telemetry = context.read<TelemetryViewModel>();

    return ValueListenableBuilder<OccupancyMap?>(
      valueListenable: telemetry.map,
      builder: (context, map, _) {
        if (map == null || !map.isValid) {
          return const _MapWaiting();
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final cell = math.min(
              constraints.maxWidth / map.width,
              constraints.maxHeight / map.height,
            );
            final offX = (constraints.maxWidth - cell * map.width) / 2;
            final offY = (constraints.maxHeight - cell * map.height) / 2;
            final markerSize = compact ? 14.0 : 22.0;

            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _OccupancyGridPainter(
                      map: map,
                      cell: cell,
                      offX: offX,
                      offY: offY,
                    ),
                  ),
                ),
                ValueListenableBuilder<RobotPose?>(
                  valueListenable: telemetry.pose,
                  builder: (context, pose, _) {
                    if (pose == null) return const SizedBox.shrink();
                    final cellX = (pose.x - map.originX) / map.resolution;
                    final cellY = (pose.y - map.originY) / map.resolution;
                    final sx = offX + cellX * cell;
                    // Occupancy grid'de satır 0 alttadır; ekranda y aşağı artar → çevir.
                    final sy = offY + (map.height - cellY) * cell;
                    return Positioned(
                      left: sx - markerSize / 2,
                      top: sy - markerSize / 2,
                      child: _RobotMarker(yaw: pose.yaw, size: markerSize),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _OccupancyGridPainter extends CustomPainter {
  _OccupancyGridPainter({
    required this.map,
    required this.cell,
    required this.offX,
    required this.offY,
  });

  final OccupancyMap map;
  final double cell;
  final double offX;
  final double offY;

  @override
  void paint(Canvas canvas, Size size) {
    final free = Paint()..color = Colors.white.withValues(alpha: 0.12);
    final occupied = Paint()..color = Colors.white.withValues(alpha: 0.85);

    for (var row = 0; row < map.height; row++) {
      // Ekran satırı: alt-üst çevirme.
      final sy = offY + (map.height - 1 - row) * cell;
      for (var col = 0; col < map.width; col++) {
        final value = map.cellAt(col, row);
        if (value < 0) continue; // bilinmeyen → boş bırak (arka plan görünür)
        final paint = value >= 65 ? occupied : free;
        canvas.drawRect(
          Rect.fromLTWH(offX + col * cell, sy, cell + 0.5, cell + 0.5),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OccupancyGridPainter oldDelegate) =>
      oldDelegate.map != map ||
      oldDelegate.cell != cell ||
      oldDelegate.offX != offX ||
      oldDelegate.offY != offY;
}

class _RobotMarker extends StatelessWidget {
  const _RobotMarker({required this.yaw, required this.size});

  final double yaw;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.robotOnline,
        shape: BoxShape.circle,
      ),
      // Ekran y'si aşağı arttığı için yaw'ın işareti ters çevrilir.
      child: Transform.rotate(
        angle: -yaw,
        child: Icon(Icons.navigation_rounded, color: Colors.white, size: size * 0.7),
      ),
    );
  }
}

class _MapWaiting extends StatelessWidget {
  const _MapWaiting();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.map_outlined,
              color: Colors.white.withValues(alpha: 0.6), size: 36),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.mapWaiting,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
