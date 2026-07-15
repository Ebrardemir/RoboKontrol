import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_effects.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/home_localization.dart';

/// Dashboard altindaki hizli islem butonlarini normal ve duzenleme modlarinda gosterir.
class CommandActionBar extends StatelessWidget {
  const CommandActionBar({
    super.key,
    required this.selectedAction,
    required this.onActionSelected,
    this.onActionPressed,
    this.visibleActionIds,
    this.isEditing = false,
    this.onHideAction,
    this.onReorderActions,
  });

  final String selectedAction;
  final ValueChanged<String> onActionSelected;
  final ValueChanged<String>? onActionPressed;
  final List<String>? visibleActionIds;
  final bool isEditing;
  final ValueChanged<String>? onHideAction;
  final void Function(int oldIndex, int newIndex)? onReorderActions;

  @override
  Widget build(BuildContext context) {
    final allActions = const [
      _ActionData(id: 'photo', icon: Icons.photo_camera_outlined, danger: false),
      _ActionData(id: 'video', icon: Icons.fiber_manual_record_rounded, danger: true),
    ];
    final orderedIds = visibleActionIds ?? allActions.map((item) => item.id).toList();
    final actions = orderedIds
        .map((id) {
          for (final item in allActions) {
            if (item.id == id) return item;
          }
          return null;
        })
        .whereType<_ActionData>()
        .toList();

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    if (isEditing && onHideAction != null && onReorderActions != null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = actions.length == 1
              ? constraints.maxWidth
              : ((constraints.maxWidth - ((actions.length - 1) * AppSpacing.sm)) / actions.length)
                    .clamp(120.0, 220.0)
                    .toDouble();
          return SizedBox(
            height: 74,
            child: ReorderableListView(
              scrollDirection: Axis.horizontal,
              buildDefaultDragHandles: false,
              onReorder: (oldIndex, newIndex) {
                if (newIndex > oldIndex) {
                  newIndex -= 1;
                }
                onReorderActions!(oldIndex, newIndex);
              },
              children: [
                for (int i = 0; i < actions.length; i++)
                  SizedBox(
                    key: ValueKey(actions[i].id),
                    width: itemWidth,
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: i == actions.length - 1 ? 0 : AppSpacing.sm,
                      ),
                      child: _EditableActionButton(
                        data: actions[i],
                        selected: selectedAction == actions[i].id,
                        label: context.localizeAction(actions[i].id),
                        onTap: () {
                          onActionSelected(actions[i].id);
                          onActionPressed?.call(actions[i].id);
                        },
                        onHide: () => onHideAction!(actions[i].id),
                        index: i,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 820) {
          return Row(
            children: [
              for (int i = 0; i < actions.length; i++) ...[
                Expanded(
                  child: _ActionButton(
                    label: context.localizeAction(actions[i].id),
                    icon: actions[i].icon,
                    danger: actions[i].danger,
                    selected: selectedAction == actions[i].id,
                    onTap: () {
                      onActionSelected(actions[i].id);
                      onActionPressed?.call(actions[i].id);
                    },
                    expanded: true,
                  ),
                ),
                if (i != actions.length - 1) const SizedBox(width: AppSpacing.sm),
              ],
            ],
          );
        }

        final itemWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: actions.map((action) {
            return SizedBox(
              width: itemWidth,
              child: _ActionButton(
                label: context.localizeAction(action.id),
                icon: action.icon,
                danger: action.danger,
                selected: selectedAction == action.id,
                onTap: () {
                  onActionSelected(action.id);
                  onActionPressed?.call(action.id);
                },
                expanded: true,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _EditableActionButton extends StatelessWidget {
  const _EditableActionButton({
    required this.data,
    required this.selected,
    required this.label,
    required this.onTap,
    required this.onHide,
    required this.index,
  });

  final _ActionData data;
  final bool selected;
  final String label;
  final VoidCallback onTap;
  final VoidCallback onHide;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          top: 10,
          child: _ActionButton(
            label: label,
            icon: data.icon,
            danger: data.danger,
            selected: selected,
            onTap: onTap,
            expanded: true,
          ),
        ),
        Positioned(
          top: 0,
          left: 8,
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: _EditChip(
                  icon: Icons.drag_indicator_rounded,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              InkWell(
                borderRadius: AppSpacing.brXs,
                onTap: onHide,
                child: const _EditChip(
                  icon: Icons.visibility_off_rounded,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EditChip extends StatelessWidget {
  const _EditChip({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxsPlus),
      decoration: BoxDecoration(
        color: AppColors.dashboardEditSurface,
        borderRadius: AppSpacing.brXs,
        border: Border.all(color: AppColors.dashboardEditBorder),
      ),
      child: Icon(icon, color: Colors.white70, size: 16),
    );
  }
}

class _ActionData {
  const _ActionData({
    required this.id,
    required this.icon,
    required this.danger,
  });

  final String id;
  final IconData icon;
  final bool danger;
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.danger,
    required this.selected,
    required this.onTap,
    this.expanded = false,
  });

  final String label;
  final IconData icon;
  final bool danger;
  final bool selected;
  final VoidCallback onTap;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseColor = danger ? scheme.error : scheme.primary;
    final gradient = danger ? AppColors.dangerGradient : AppColors.heroGradient;

    return InkWell(
      borderRadius: AppSpacing.brMd,
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppSpacing.quick,
        padding: AppSpacing.actionButtonInsets,
        decoration: BoxDecoration(
          gradient: selected ? gradient : null,
          color: selected ? null : Colors.transparent,
          borderRadius: AppSpacing.brMd,
          border: Border.all(
            color: selected ? baseColor : baseColor.withValues(alpha: 0.55),
            width: selected ? 1.8 : 1,
          ),
          boxShadow: selected
              ? AppEffects.selectedGlow(baseColor.withValues(alpha: 0.35))
              : null,
        ),
        child: Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
              const SizedBox(width: AppSpacing.xxsPlus),
            ],
            Icon(icon, color: selected ? Colors.white : baseColor, size: 18),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? Colors.white : baseColor,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
