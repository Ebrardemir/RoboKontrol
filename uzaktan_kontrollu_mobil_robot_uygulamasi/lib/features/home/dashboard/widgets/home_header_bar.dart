import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';

/// Anasayfa ust durum kartlarini normal ve duzenleme modlarinda cizer.
class HomeHeaderBar extends StatelessWidget {
  const HomeHeaderBar({
    super.key,
    required this.robotName,
    required this.connectionText,
    required this.batteryText,
    required this.speedText,
    required this.lastAction,
    required this.visibleWidgetIds,
    this.isEditing = false,
    this.onHideWidget,
    this.onReorder,
  });

  final String robotName;
  final String connectionText;
  final String batteryText;
  final String speedText;
  final String lastAction;
  final List<String> visibleWidgetIds;
  final bool isEditing;
  final ValueChanged<String>? onHideWidget;
  final ReorderCallback? onReorder;

  @override
  Widget build(BuildContext context) {
    final itemMap = {
      'activeRobot': _HeaderItemData(
        widgetId: 'activeRobot',
        icon: Icons.smart_toy_rounded,
        label: context.l10n.headerActiveRobot,
        value: robotName,
        color: AppColors.telemetryRobot,
      ),
      'connection': _HeaderItemData(
        widgetId: 'connection',
        icon: Icons.wifi_tethering_rounded,
        label: context.l10n.headerConnection,
        value: connectionText,
        color: AppColors.telemetryConnection,
      ),
      'battery': _HeaderItemData(
        widgetId: 'battery',
        icon: Icons.battery_charging_full_rounded,
        label: context.l10n.headerBattery,
        value: batteryText,
        color: AppColors.telemetryBattery,
      ),
      'speed': _HeaderItemData(
        widgetId: 'speed',
        icon: Icons.speed_outlined,
        label: context.l10n.headerRobotSpeed,
        value: speedText,
        color: AppColors.telemetrySpeed,
      ),
      'lastAction': _HeaderItemData(
        widgetId: 'lastAction',
        icon: Icons.bolt_rounded,
        label: context.l10n.headerLastAction,
        value: lastAction,
        color: AppColors.telemetryAction,
      ),
    };
    final items = visibleWidgetIds
        .map((id) => itemMap[id])
        .whereType<_HeaderItemData>()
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
                child: _EditableChipTile(
                  data: items[i],
                  index: i,
                  onHide: () => onHideWidget!(items[i].widgetId),
                ),
              ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  _ChipTile(data: items[i]),
                  if (i != items.length - 1) const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChipTile extends StatelessWidget {
  const _ChipTile({required this.data});

  final _HeaderItemData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 160),
      padding: AppSpacing.chipInsets,
      decoration: BoxDecoration(
        color: data.color.withValues(alpha: 0.10),
        borderRadius: AppSpacing.brMd,
        border: Border.all(color: data.color.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(data.icon, size: 18, color: data.color),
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
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditableChipTile extends StatelessWidget {
  const _EditableChipTile({
    required this.data,
    required this.index,
    required this.onHide,
  });

  final _HeaderItemData data;
  final int index;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _ChipTile(data: data),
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

class _HeaderItemData {
  const _HeaderItemData({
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
