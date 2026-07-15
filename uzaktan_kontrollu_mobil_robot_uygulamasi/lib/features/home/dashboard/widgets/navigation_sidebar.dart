import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_effects.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/models/dashboard_widget_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/home_localization.dart';

class NavigationSidebar extends StatelessWidget {
  const NavigationSidebar({
    super.key,
    required this.expanded,
    required this.selectedIndex,
    required this.onToggle,
    required this.onSelected,
    required this.onLogout,
    this.onDashboardEdit,
    this.showDashboardEditButton = false,
    this.dashboardEditing = false,
    this.dashboardSaving = false,
    this.hiddenDashboardWidgets = const [],
    this.onRestoreHiddenWidget,
    this.onCancelDashboardEdit,
    this.onResetDashboardEdit,
    this.onSaveDashboardEdit,
  });

  final bool expanded;
  final int selectedIndex;
  final VoidCallback onToggle;
  final ValueChanged<int> onSelected;
  final VoidCallback onLogout;
  final VoidCallback? onDashboardEdit;
  final bool showDashboardEditButton;
  final bool dashboardEditing;
  final bool dashboardSaving;
  final List<DashboardWidgetConfig> hiddenDashboardWidgets;
  final ValueChanged<String>? onRestoreHiddenWidget;
  final VoidCallback? onCancelDashboardEdit;
  final VoidCallback? onResetDashboardEdit;
  final Future<void> Function()? onSaveDashboardEdit;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.dashboard_rounded, context.l10n.sidebarDashboard),
      (Icons.home_rounded, context.l10n.sidebarHome),
      (Icons.smart_toy_rounded, context.l10n.sidebarRobots),
      (Icons.map_rounded, context.l10n.sidebarMap),
      (Icons.video_library_rounded, context.l10n.sidebarMedia),
      (Icons.person_rounded, context.l10n.sidebarProfile),
    ];
    final topInset = MediaQuery.paddingOf(context).top;
    final scheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: AppSpacing.smooth,
      width: expanded
          ? AppDimensions.sidebarExpandedWidth
          : AppDimensions.sidebarCollapsedWidth,
      margin: const EdgeInsets.only(right: AppSpacing.lg),
      padding: EdgeInsets.only(
        left: AppSpacing.xs,
        right: AppSpacing.xs,
        top: AppSpacing.sm + topInset,
        bottom: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(AppSpacing.rCard),
          bottomRight: Radius.circular(AppSpacing.rCard),
        ),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: dashboardEditing
            ? _buildEditModeChildren(context)
            : _buildDefaultChildren(context, items),
      ),
    );
  }

  List<Widget> _buildDefaultChildren(
    BuildContext context,
    List<(IconData, String)> items,
  ) {
    return [
      _SidebarLogo(expanded: expanded),
      const SizedBox(height: AppSpacing.sm),
      Expanded(
        child: ListView.separated(
          itemCount: items.length,
          padding: EdgeInsets.zero,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
          itemBuilder: (context, i) => _SidebarItem(
            expanded: expanded,
            selected: selectedIndex == i,
            icon: items[i].$1,
            label: items[i].$2,
            onTap: () => onSelected(i),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      _BottomIconButton(
        expanded: expanded,
        icon: expanded
            ? Icons.keyboard_double_arrow_left
            : Icons.menu_rounded,
        label: context.l10n.sidebarCollapse,
        onTap: onToggle,
        outlined: true,
      ),
      if (showDashboardEditButton) ...[
        const SizedBox(height: AppSpacing.sm),
        _BottomIconButton(
          expanded: expanded,
          icon: Icons.tune_rounded,
          label: context.l10n.sidebarEditPanel,
          onTap: onDashboardEdit,
          outlined: true,
          subtle: false,
          highlighted: true,
        ),
      ],
      const SizedBox(height: AppSpacing.sm),
      _BottomIconButton(
        expanded: expanded,
        icon: Icons.logout_rounded,
        label: context.l10n.sidebarLogout,
        onTap: onLogout,
        outlined: false,
      ),
      const SizedBox(height: AppSpacing.xs),
    ];
  }

  List<Widget> _buildEditModeChildren(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final groupedWidgets = <DashboardSection, List<DashboardWidgetConfig>>{};
    for (final item in hiddenDashboardWidgets) {
      groupedWidgets.putIfAbsent(item.section, () => []).add(item);
    }

    return [
      _EditSidebarHeader(onBackTap: onCancelDashboardEdit),
      const SizedBox(height: AppSpacing.md),
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          context.l10n.sidebarHiddenWidgetsTitle,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          context.l10n.sidebarHiddenWidgetsSubtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      Expanded(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: AppSpacing.brMd,
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: hiddenDashboardWidgets.isEmpty
              ? Center(
                  child: Text(
                    context.l10n.sidebarHiddenWidgetsEmpty,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView(
                  padding: EdgeInsets.zero,
                  children: groupedWidgets.entries.map((entry) {
                    return _HiddenWidgetSection(
                      title: _sectionLabel(context, entry.key),
                      items: entry.value,
                      onRestore: onRestoreHiddenWidget,
                    );
                  }).toList(),
                ),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      _BottomIconButton(
        expanded: true,
        icon: Icons.restart_alt_rounded,
        label: context.l10n.commonResetDefault,
        onTap: dashboardSaving ? null : onResetDashboardEdit,
        outlined: true,
        subtle: true,
      ),
      const SizedBox(height: AppSpacing.sm),
      _BottomIconButton(
        expanded: true,
        icon: Icons.close_rounded,
        label: context.l10n.commonCancel,
        onTap: dashboardSaving ? null : onCancelDashboardEdit,
        outlined: true,
      ),
      const SizedBox(height: AppSpacing.sm),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: dashboardSaving || onSaveDashboardEdit == null
              ? null
              : () async {
                  await onSaveDashboardEdit!();
                },
          icon: dashboardSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_rounded),
          label: Text(
            dashboardSaving ? context.l10n.commonSaving : context.l10n.commonSave,
          ),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(42),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
    ];
  }

  String _sectionLabel(BuildContext context, DashboardSection section) {
    switch (section) {
      case DashboardSection.topStatus:
        return context.l10n.dashboardSectionStatusCards;
      case DashboardSection.mapTopStatus:
        return context.l10n.dashboardSectionMapTopCards;
      case DashboardSection.cameraModes:
        return context.l10n.dashboardSectionCameraButtons;
      case DashboardSection.quickActions:
        return context.l10n.dashboardSectionQuickActions;
      case DashboardSection.main:
        return context.l10n.dashboardSectionMainArea;
      case DashboardSection.side:
        return context.l10n.dashboardSectionSidePanel;
    }
  }
}

class _EditSidebarHeader extends StatelessWidget {
  const _EditSidebarHeader({required this.onBackTap});

  final VoidCallback? onBackTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: AppSpacing.brMd,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBackTap,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: scheme.onSurface,
            ),
            tooltip: context.l10n.commonCancel,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.sidebarEditPanel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  context.l10n.sidebarEditHeaderSubtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HiddenWidgetSection extends StatelessWidget {
  const _HiddenWidgetSection({
    required this.title,
    required this.items,
    required this.onRestore,
  });

  final String title;
  final List<DashboardWidgetConfig> items;
  final ValueChanged<String>? onRestore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: AppSpacing.brSm,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _localizedWidgetTitle(context, item),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onRestore == null
                          ? null
                          : () => onRestore!(item.widgetId),
                      icon: Icon(
                        Icons.add_circle_outline_rounded,
                        color: scheme.onSurfaceVariant,
                        size: 18,
                      ),
                      tooltip: context.l10n.sidebarRestoreWidget,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _localizedWidgetTitle(
    BuildContext context,
    DashboardWidgetConfig item,
  ) {
    switch (item.widgetId) {
      case 'activeRobot':
      case 'mapActiveRobot':
        return context.l10n.headerActiveRobot;
      case 'connection':
      case 'mapConnection':
        return context.l10n.headerConnection;
      case 'battery':
      case 'mapBattery':
        return context.l10n.headerBattery;
      case 'speed':
        return context.l10n.headerRobotSpeed;
      case 'lastAction':
        return context.l10n.headerLastAction;
      case 'rgb':
      case 'thermal':
      case 'night':
      case 'depth':
        return context.localizeCameraMode(item.widgetId);
      case 'photo':
      case 'video':
        return context.localizeAction(item.widgetId);
      default:
        return item.title;
    }
  }
}

class _BottomIconButton extends StatelessWidget {
  const _BottomIconButton({
    required this.expanded,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.outlined,
    this.subtle = false,
    this.highlighted = false,
  });

  final bool expanded;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool outlined;
  final bool subtle;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scheme = Theme.of(context).colorScheme;
        final showLabel = expanded && constraints.maxWidth > 140;

        if (!showLabel) {
          return SizedBox(
            width: double.infinity,
            height: AppDimensions.sidebarActionHeight,
            child: outlined
                ? OutlinedButton(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: highlighted
                          ? AppColors.primary
                          : scheme.onSurfaceVariant,
                      side: BorderSide(
                        color: highlighted
                            ? AppColors.primary.withValues(alpha: 0.9)
                            : scheme.outline,
                      ),
                      backgroundColor: highlighted
                          ? AppColors.primary.withValues(alpha: 0.14)
                          : subtle
                              ? scheme.surfaceContainerHighest
                              : null,
                      padding: EdgeInsets.zero,
                    ),
                    child: Icon(icon, size: 18),
                  )
                : FilledButton(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.error,
                      padding: EdgeInsets.zero,
                    ),
                    child: Icon(icon, size: 18),
                  ),
          );
        }

        if (outlined) {
          return SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: highlighted
                    ? AppColors.primary
                    : scheme.onSurfaceVariant,
                side: BorderSide(
                  color: highlighted
                      ? AppColors.primary.withValues(alpha: 0.9)
                      : scheme.outline,
                ),
                backgroundColor: highlighted
                    ? AppColors.primary.withValues(alpha: 0.14)
                    : subtle
                        ? scheme.surfaceContainerHighest
                        : null,
                minimumSize: const Size.fromHeight(42),
              ),
            ),
          );
        }

        return SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: AppSpacing.brMd,
            ),
            child: FilledButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.logout_rounded),
              label: Text(label),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.sm,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SidebarLogo extends StatelessWidget {
  const _SidebarLogo({required this.expanded});

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scheme = Theme.of(context).colorScheme;
        final showLabel = expanded && constraints.maxWidth > 140;
        return AnimatedContainer(
          duration: AppSpacing.smooth,
          width: double.infinity,
          padding: EdgeInsets.all(showLabel ? AppSpacing.md : AppSpacing.sm),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppSpacing.rInput),
            border: Border.all(color: scheme.outlineVariant),
            boxShadow: AppEffects.elevatedShadow(
              AppColors.primary.withValues(alpha: 0.28),
            ),
          ),
          child: showLabel
              ? Column(
                  children: [
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: AppDimensions.sidebarLogoBox,
                      height: AppDimensions.sidebarLogoBox,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.heroGradient,
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Icon(
                        Icons.precision_manufacturing_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      context.l10n.appTitle.toUpperCase(),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      context.l10n.sidebarOperatorPanel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  ],
                )
              : Center(
                  child: Icon(
                    Icons.precision_manufacturing_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
        );
      },
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.expanded,
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool expanded;
  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scheme = Theme.of(context).colorScheme;
        final showLabel = expanded && constraints.maxWidth > 140;
        return InkWell(
          borderRadius: AppSpacing.brMd,
          onTap: onTap,
          hoverColor: AppColors.primary.withValues(alpha: 0.08),
          child: AnimatedContainer(
            duration: AppSpacing.quick,
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(
              horizontal: showLabel ? AppSpacing.sm : 0,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              gradient: selected ? AppColors.heroGradient : null,
              borderRadius: AppSpacing.brMd,
            ),
            child: Row(
              mainAxisAlignment: showLabel
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: selected ? AppColors.onStage : scheme.onSurfaceVariant,
                ),
                if (showLabel) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: selected ? AppColors.onStage : scheme.onSurface,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
