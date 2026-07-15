import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/di/locator.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/layout/app_breakpoints.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/router/app_router_constants.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_effects.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/viewmodel/admin_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/widgets/admin_assignments_section.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/widgets/admin_overview_section.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/widgets/admin_profile_section.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/widgets/admin_robots_section.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/widgets/admin_users_section.dart';

/// Yonetici (admin) paneli. Operator akisindan ayri ama AYNI gorunum/yapi:
/// ayni tip sidebar, profil bolumu, mobil navigasyon. Login'de role==admin ise
/// buraya yonlendirilir.
class AdminView extends StatelessWidget {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AdminViewModel(AppLocator.adminService)..load(),
      child: const _AdminScreen(),
    );
  }
}

/// Sidebar + mobil navigasyon menusu (ikon + secili ikon + l10n etiketi).
List<({IconData icon, IconData activeIcon, String label})> _adminNavItems(
  BuildContext context,
) =>
    [
      (
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard_rounded,
        label: context.l10n.adminNavOverview
      ),
      (
        icon: Icons.smart_toy_outlined,
        activeIcon: Icons.smart_toy_rounded,
        label: context.l10n.adminNavRobots
      ),
      (
        icon: Icons.group_outlined,
        activeIcon: Icons.group_rounded,
        label: context.l10n.adminNavUsers
      ),
      (
        icon: Icons.link_outlined,
        activeIcon: Icons.link_rounded,
        label: context.l10n.adminNavAssignments
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: context.l10n.sidebarProfile
      ),
    ];

void _logout(BuildContext context) {
  // Oturumu kapat (token'lari sil) ve giris ekranina don.
  AppLocator.authApi.logout();
  context.go(AppRouterConstants.loginPath);
}

class _AdminScreen extends StatelessWidget {
  const _AdminScreen();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AdminViewModel>();
    final isTablet = AppBreakpoints.isTablet(context);

    final body = _SectionBody(viewModel: viewModel, isTablet: isTablet);

    if (isTablet) {
      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AdminSidebar(
              expanded: viewModel.sidebarExpanded,
              selectedIndex: viewModel.selectedSection,
              onSelected: viewModel.selectSection,
              onToggle: viewModel.toggleSidebar,
              onLogout: () => _logout(context),
            ),
            Expanded(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: AppSpacing.lg,
                    top: AppSpacing.md,
                    bottom: AppSpacing.md,
                  ),
                  child: body,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: AppBreakpoints.pagePadding(context),
          child: body,
        ),
      ),
      bottomNavigationBar: _AdminMobileNav(
        selectedIndex: viewModel.selectedSection,
        onSelected: viewModel.selectSection,
      ),
    );
  }
}

class _SectionBody extends StatelessWidget {
  const _SectionBody({required this.viewModel, required this.isTablet});

  final AdminViewModel viewModel;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.errorKey != null) {
      return _AdminErrorBox(
        message: context.l10n.adminLoadError,
        onRetry: viewModel.load,
      );
    }
    switch (viewModel.selectedSection) {
      case 1:
        return AdminRobotsSection(viewModel: viewModel);
      case 2:
        return AdminUsersSection(viewModel: viewModel);
      case 3:
        return AdminAssignmentsSection(viewModel: viewModel);
      case 4:
        // Mobilde sidebar yok → cikis profilde gosterilir; tablette gizli.
        return AdminProfileSection(
          onLogout: isTablet ? null : () => _logout(context),
        );
      case 0:
      default:
        return AdminOverviewSection(viewModel: viewModel);
    }
  }
}

// ══════════════════════════════════════════════════════════════
//  Sidebar (operator NavigationSidebar ile ayni gorunum)
// ══════════════════════════════════════════════════════════════
class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({
    required this.expanded,
    required this.selectedIndex,
    required this.onSelected,
    required this.onToggle,
    required this.onLogout,
  });

  final bool expanded;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onToggle;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = _adminNavItems(context);
    final topInset = MediaQuery.paddingOf(context).top;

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
        children: [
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
                icon: selectedIndex == i ? items[i].activeIcon : items[i].icon,
                label: items[i].label,
                onTap: () => onSelected(i),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _BottomButton(
            expanded: expanded,
            icon: expanded
                ? Icons.keyboard_double_arrow_left_rounded
                : Icons.menu_rounded,
            label: context.l10n.sidebarCollapse,
            onTap: onToggle,
            outlined: true,
          ),
          const SizedBox(height: AppSpacing.sm),
          _BottomButton(
            expanded: expanded,
            icon: Icons.logout_rounded,
            label: context.l10n.sidebarLogout,
            onTap: onLogout,
            outlined: false,
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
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
                      child: const Icon(Icons.shield_rounded,
                          color: Colors.white, size: 24),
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
                      context.l10n.adminSidebarAdmin,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 13,
                          ),
                    ),
                  ],
                )
              : Center(
                  child: Icon(Icons.shield_rounded,
                      color: AppColors.primary, size: 22),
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
                Icon(icon,
                    color:
                        selected ? AppColors.onStage : scheme.onSurfaceVariant),
                if (showLabel) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color:
                                selected ? AppColors.onStage : scheme.onSurface,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w600,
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

class _BottomButton extends StatelessWidget {
  const _BottomButton({
    required this.expanded,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.outlined,
  });

  final bool expanded;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool outlined;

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
                      foregroundColor: scheme.onSurfaceVariant,
                      side: BorderSide(color: scheme.outline),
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
                foregroundColor: scheme.onSurfaceVariant,
                side: BorderSide(color: scheme.outline),
                minimumSize: const Size.fromHeight(42),
              ),
            ),
          );
        }

        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.logout_rounded),
            label: Text(label),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(42),
            ),
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Mobil navigasyon (operator MobileNavigationBar ile ayni stil)
// ══════════════════════════════════════════════════════════════
class _AdminMobileNav extends StatelessWidget {
  const _AdminMobileNav({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = _adminNavItems(context);

    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        indicatorColor: AppColors.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? AppColors.primary : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex.clamp(0, items.length - 1),
        onDestinationSelected: onSelected,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.activeIcon),
              label: item.label,
            ),
        ],
      ),
    );
  }
}

class _AdminErrorBox extends StatelessWidget {
  const _AdminErrorBox({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded,
              size: 48, color: AppColors.warning),
          const SizedBox(height: AppSpacing.sm),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(context.l10n.mediaRefresh),
          ),
        ],
      ),
    );
  }
}
