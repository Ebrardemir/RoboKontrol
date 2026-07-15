import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/viewmodel/camera_stream_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/robot_pose.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/viewmodel/telemetry_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/widgets/occupancy_map_view.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/robot_joystick_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/mjpeg_stream_view.dart';

class MapOverviewPanel extends StatelessWidget {
  const MapOverviewPanel({
    super.key,
    required this.robotName,
    required this.connectionText,
    required this.batteryText,
    this.isEditing = false,
    this.isPrimaryPanelFirst = true,
    this.isCameraPrimary = false,
    this.onTogglePrimaryPanelPlacement,
    this.onTogglePrimaryStage,
    this.visibleTopWidgetIds = const [],
    this.onReorderTopWidgets,
    this.onHideTopWidget,
  });

  final String robotName;
  final String connectionText;
  final String batteryText;
  final bool isEditing;
  final bool isPrimaryPanelFirst;
  final bool isCameraPrimary;
  final VoidCallback? onTogglePrimaryPanelPlacement;
  final VoidCallback? onTogglePrimaryStage;
  final List<String> visibleTopWidgetIds;
  final ReorderCallback? onReorderTopWidgets;
  final ValueChanged<String>? onHideTopWidget;

  @override
  Widget build(BuildContext context) {
    const robotHeadingDeg = 38.0;
    const robotPosition = Offset(0.46, 0.58); // normalized X/Y in map area

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: AppSpacing.brPanel,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TopInfoStrip(
              robotName: robotName,
              connectionText: connectionText,
              batteryText: batteryText,
              visibleWidgetIds: visibleTopWidgetIds,
              isEditing: isEditing,
              onReorder: onReorderTopWidgets,
              onHideWidget: onHideTopWidget,
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final split = constraints.maxWidth > 760;
                  final primaryStage = _PrimaryStagePanel(
                    robotName: robotName,
                    robotHeadingDeg: robotHeadingDeg,
                    robotPosition: robotPosition,
                    isCameraPrimary: isCameraPrimary,
                    isEditing: isEditing,
                    onSwapPrimaryStage: onTogglePrimaryStage,
                  );
                  final sidePanel = Column(
                    children: [
                      const Expanded(flex: 7, child: RobotJoystickPanel()),
                      const SizedBox(height: AppSpacing.md),
                      Expanded(
                        flex: 4,
                        child: _MapControlsPanel(
                          robotHeadingDeg: robotHeadingDeg,
                          robotPosition: robotPosition,
                        ),
                      ),
                    ],
                  );

                  if (split) {
                    final rowChildren = isPrimaryPanelFirst
                        ? <Widget>[
                            Expanded(flex: 8, child: primaryStage),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(flex: 3, child: sidePanel),
                          ]
                        : <Widget>[
                            Expanded(flex: 3, child: sidePanel),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(flex: 8, child: primaryStage),
                          ];

                    final row = Row(children: rowChildren);
                    if (!isEditing) {
                      return row;
                    }

                    return LayoutBuilder(
                      builder: (context, layoutConstraints) {
                        final swapLeft = isPrimaryPanelFirst
                            ? (layoutConstraints.maxWidth * 0.73)
                            : (layoutConstraints.maxWidth * 0.17);
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(child: row),
                            Positioned(
                              left: swapLeft,
                              top: (layoutConstraints.maxHeight / 2) - 20,
                              child: _MapSwapButton(
                                tooltip: context.l10n.mapSwapCameraControl,
                                icon: Icons.swap_horiz_rounded,
                                onTap: onTogglePrimaryPanelPlacement,
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  }

                  // Mobil (dar ekran): dikey alan yetmedigi icin sabit
                  // yukseklikli, kaydirilabilir yerlesim. Boylece harita,
                  // joystick ve kontroller tasmadan alt alta gelir.
                  final stageHeight =
                      (constraints.maxHeight * 0.42).clamp(220.0, 360.0);
                  const joystickHeight = 420.0;
                  final stage = SizedBox(height: stageHeight, child: primaryStage);
                  final controls = SizedBox(
                    height: 150,
                    child: _MapControlsPanel(
                      robotHeadingDeg: robotHeadingDeg,
                      robotPosition: robotPosition,
                    ),
                  );
                  final pieces = isPrimaryPanelFirst
                      ? <Widget>[
                          stage,
                          const SizedBox(height: AppSpacing.md),
                          const SizedBox(
                            height: joystickHeight,
                            child: RobotJoystickPanel(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          controls,
                        ]
                      : <Widget>[
                          const SizedBox(
                            height: joystickHeight,
                            child: RobotJoystickPanel(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          controls,
                          const SizedBox(height: AppSpacing.md),
                          stage,
                        ];

                  return SingleChildScrollView(
                    child: Column(children: pieces),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopInfoStrip extends StatelessWidget {
  const _TopInfoStrip({
    required this.robotName,
    required this.connectionText,
    required this.batteryText,
    required this.visibleWidgetIds,
    required this.isEditing,
    this.onReorder,
    this.onHideWidget,
  });

  final String robotName;
  final String connectionText;
  final String batteryText;
  final List<String> visibleWidgetIds;
  final bool isEditing;
  final ReorderCallback? onReorder;
  final ValueChanged<String>? onHideWidget;

  @override
  Widget build(BuildContext context) {
    final itemMap = {
      'mapActiveRobot': _InfoTileData(
        widgetId: 'mapActiveRobot',
        icon: Icons.smart_toy_rounded,
        label: context.l10n.headerActiveRobot,
        value: robotName,
        color: AppColors.telemetryRobot,
      ),
      'mapConnection': _InfoTileData(
        widgetId: 'mapConnection',
        icon: Icons.wifi_tethering_rounded,
        label: context.l10n.headerConnection,
        value: connectionText,
        color: AppColors.telemetryConnection,
      ),
      'mapBattery': _InfoTileData(
        widgetId: 'mapBattery',
        icon: Icons.battery_charging_full_rounded,
        label: context.l10n.headerBattery,
        value: batteryText,
        color: AppColors.telemetryBattery,
      ),
    };
    final items = visibleWidgetIds
        .map((id) => itemMap[id])
        .whereType<_InfoTileData>()
        .toList();

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    if (isEditing && onReorder != null && onHideWidget != null) {
      return SizedBox(
        height: 72,
        child: ReorderableListView(
          scrollDirection: Axis.horizontal,
          buildDefaultDragHandles: false,
          onReorder: (oldIndex, newIndex) {
            if (newIndex > oldIndex) {
              newIndex -= 1;
            }
            onReorder!(oldIndex, newIndex);
          },
          children: [
            for (int i = 0; i < items.length; i++)
              Padding(
                key: ValueKey(items[i].widgetId),
                padding: EdgeInsets.only(
                  right: i == items.length - 1 ? 0 : AppSpacing.sm,
                ),
                child: _EditableInfoTile(
                  data: items[i],
                  index: i,
                  onHide: () => onHideWidget!(items[i].widgetId),
                ),
              ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _InfoTile(data: items[i]),
            if (i != items.length - 1) const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.data});

  final _InfoTileData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: AppDimensions.telemetryMinWidth),
      padding: AppSpacing.chipInsets,
      decoration: BoxDecoration(
        color: data.color.withValues(alpha: 0.1),
        borderRadius: AppSpacing.brMd,
        border: Border.all(color: data.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(data.icon, size: 17, color: data.color),
          const SizedBox(width: AppSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: data.color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                data.value,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditableInfoTile extends StatelessWidget {
  const _EditableInfoTile({
    required this.data,
    required this.index,
    required this.onHide,
  });

  final _InfoTileData data;
  final int index;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _InfoTile(data: data),
        Positioned(
          right: 6,
          top: 6,
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.dashboardEditSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.rInput),
                    border: Border.all(color: AppColors.dashboardEditBorder),
                  ),
                  child: const Icon(
                    Icons.drag_indicator_rounded,
                    color: Colors.white70,
                    size: 14,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.rInput),
                onTap: onHide,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.dashboardEditSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.rInput),
                    border: Border.all(color: AppColors.dashboardEditBorder),
                  ),
                  child: const Icon(
                    Icons.visibility_off_rounded,
                    color: Colors.white70,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoTileData {
  const _InfoTileData({
    required this.widgetId,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final String widgetId;
  final IconData icon;
  final String label;
  final String value;
  final Color color;
}

class _PrimaryStagePanel extends StatefulWidget {
  const _PrimaryStagePanel({
    required this.robotName,
    required this.robotHeadingDeg,
    required this.robotPosition,
    required this.isCameraPrimary,
    required this.isEditing,
    required this.onSwapPrimaryStage,
  });

  final String robotName;
  final double robotHeadingDeg;
  final Offset robotPosition;
  final bool isCameraPrimary;
  final bool isEditing;
  final VoidCallback? onSwapPrimaryStage;

  @override
  State<_PrimaryStagePanel> createState() => _PrimaryStagePanelState();
}

class _PrimaryStagePanelState extends State<_PrimaryStagePanel> {
  static const double _previewWidth = AppDimensions.previewWidth;
  static const double _previewHeight = AppDimensions.previewHeight;
  static const double _previewMargin = 14;
  Offset? _previewOffset;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxX = (constraints.maxWidth - _previewWidth - _previewMargin)
            .clamp(_previewMargin, double.infinity);
        final maxY = (constraints.maxHeight - _previewHeight - _previewMargin)
            .clamp(_previewMargin, double.infinity);

        _previewOffset ??= Offset(maxX, maxY);
        _previewOffset = Offset(
          _previewOffset!.dx.clamp(_previewMargin, maxX),
          _previewOffset!.dy.clamp(_previewMargin, maxY),
        );
        final miniPreview = widget.isCameraPrimary
            ? _MiniMapPreview(
                robotHeadingDeg: widget.robotHeadingDeg,
                robotPosition: widget.robotPosition,
              )
            : const _EmbeddedCameraPreview();

        return Container(
          decoration: BoxDecoration(
            gradient: AppColors.stageGradient,
            borderRadius: BorderRadius.circular(AppSpacing.rCard),
            border: Border.all(color: AppColors.panelDarkBorder),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.rCard),
            child: Stack(
              children: [
                Positioned.fill(
                  child: widget.isCameraPrimary
                      ? const _CameraStageBackground()
                      : _MapStageBackground(
                          robotHeadingDeg: widget.robotHeadingDeg,
                          robotPosition: widget.robotPosition,
                        ),
                ),
                Positioned(
                  left: 16,
                  top: 12,
                  child: Row(
                    children: [
                      Container(
                        width: AppDimensions.liveDot,
                        height: AppDimensions.liveDot,
                        decoration: const BoxDecoration(
                          color: AppColors.liveIndicator,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxsPlus),
                      Text(
                        context.l10n.cameraRec,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 16,
                  top: 12,
                  child: Text(
                    context.l10n.cameraSignal,
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: Colors.white70),
                  ),
                ),
                Positioned(
                  left: _previewOffset!.dx,
                  top: _previewOffset!.dy,
                  child: GestureDetector(
                    onPanUpdate: (details) {
                      setState(() {
                        final next = _previewOffset! + details.delta;
                        _previewOffset = Offset(
                          next.dx.clamp(_previewMargin, maxX),
                          next.dy.clamp(_previewMargin, maxY),
                        );
                      });
                    },
                    child: SizedBox(
                      width: _previewWidth,
                      height: _previewHeight,
                      child: miniPreview,
                    ),
                  ),
                ),
                if (widget.isEditing)
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: _MapSwapButton(
                      tooltip: context.l10n.mapSwapLidarCamera,
                      icon: Icons.flip_camera_android_rounded,
                      onTap: widget.onSwapPrimaryStage,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmbeddedCameraPreview extends StatelessWidget {
  const _EmbeddedCameraPreview();

  @override
  Widget build(BuildContext context) {
    final cameraVm = context.watch<CameraStreamViewModel>();
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppSpacing.brMd,
        border: Border.all(color: Colors.white24),
        gradient: AppColors.previewGradient,
      ),
      child: Column(
        children: [
          Padding(
            padding: AppSpacing.previewHeaderInsets,
            child: Row(
              children: [
                Container(
                  width: AppDimensions.liveDotSmall,
                  height: AppDimensions.liveDotSmall,
                  decoration: const BoxDecoration(
                    color: AppColors.liveIndicator,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.xxsPlus),
                Text(
                  context.l10n.mapCameraPreview,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: AppSpacing.previewBodyInsets,
              child: ClipRRect(
                borderRadius: AppSpacing.brXs,
                child: MjpegStreamView(
                  streamUrl: cameraVm.currentStreamUrl,
                  reconnectToken: cameraVm.reconnectToken,
                  onStateChanged: cameraVm.reportState,
                  fit: BoxFit.cover,
                  timeout: const Duration(seconds: 10),
                  loadingBuilder: (context) => const _CameraLoadingOverlay(),
                  errorBuilder: (context) => const _CameraOfflineOverlay(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMapPreview extends StatelessWidget {
  const _MiniMapPreview({
    required this.robotHeadingDeg,
    required this.robotPosition,
  });

  final double robotHeadingDeg;
  final Offset robotPosition;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppSpacing.brMd,
        border: Border.all(color: Colors.white24),
        gradient: AppColors.previewGradient,
      ),
      child: ClipRRect(
        borderRadius: AppSpacing.brMd,
        child: Stack(
          children: [
            Positioned.fill(
              child: _MapStageBackground(
                robotHeadingDeg: robotHeadingDeg,
                robotPosition: robotPosition,
              ),
            ),
            Positioned(
              left: 12,
              top: 10,
              child: Text(
                'LIDAR',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraStageBackground extends StatelessWidget {
  const _CameraStageBackground();

  @override
  Widget build(BuildContext context) {
    final cameraVm = context.watch<CameraStreamViewModel>();
    return Stack(
      children: [
        Positioned.fill(
          child: MjpegStreamView(
            streamUrl: cameraVm.currentStreamUrl,
            reconnectToken: cameraVm.reconnectToken,
            onStateChanged: cameraVm.reportState,
            fit: BoxFit.cover,
            timeout: const Duration(seconds: 10),
            loadingBuilder: (context) => const _CameraLoadingOverlay(),
            errorBuilder: (context) => const _CameraOfflineOverlay(),
          ),
        ),
        Positioned.fill(child: CustomPaint(painter: _MapGridPainter())),
      ],
    );
  }
}

class _MapStageBackground extends StatelessWidget {
  const _MapStageBackground({
    required this.robotHeadingDeg,
    required this.robotPosition,
  });

  final double robotHeadingDeg;
  final Offset robotPosition;

  @override
  Widget build(BuildContext context) {
    // Gerçek occupancy grid + robot konumu (backend telemetri).
    return const OccupancyMapView();
  }
}

class _MapSwapButton extends StatelessWidget {
  const _MapSwapButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.rCard),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.dashboardEditSurface.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(AppSpacing.rCard),
              border: Border.all(color: AppColors.dashboardEditBorder),
              boxShadow: [
                BoxShadow(
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                  color: Colors.black.withValues(alpha: 0.22),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

class _CameraLoadingOverlay extends StatelessWidget {
  const _CameraLoadingOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.16),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }
}

class _CameraOfflineOverlay extends StatelessWidget {
  const _CameraOfflineOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.22),
      alignment: Alignment.center,
      child: const Icon(
        Icons.videocam_off_rounded,
        color: Colors.white70,
        size: 36,
      ),
    );
  }
}

class _MapControlsPanel extends StatelessWidget {
  const _MapControlsPanel({
    required this.robotHeadingDeg,
    required this.robotPosition,
  });

  final double robotHeadingDeg;
  final Offset robotPosition;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.rCard),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.mapControlsTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ValueListenableBuilder<RobotPose?>(
              valueListenable: context.read<TelemetryViewModel>().pose,
              builder: (context, pose, _) {
                final headingDeg = pose == null
                    ? '-'
                    : (pose.yaw * 180 / math.pi).toStringAsFixed(0);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LegendItem(
                      color: AppColors.robotOnline,
                      icon: Icons.my_location_rounded,
                      label: context.l10n.mapPosition(
                        pose == null ? '-' : pose.x.toStringAsFixed(2),
                        pose == null ? '-' : pose.y.toStringAsFixed(2),
                      ),
                    ),
                    _LegendItem(
                      color: AppColors.secondary,
                      icon: Icons.explore_rounded,
                      label: context.l10n.mapHeading(headingDeg),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.icon,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: AppDimensions.legendIconBox,
            height: AppDimensions.legendIconBox,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: AppSpacing.brSm,
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;

    const gap = 36.0;
    for (double x = 0; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

