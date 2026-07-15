import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/di/locator.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/router/app_router_constants.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_effects.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/home_localization.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/models/robot_summary.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot_selector/viewmodel/robot_selector_view_model.dart';

/// Operatorun kontrol paneline baglanacagi robotu sectigi gecis sayfasi.
class RobotSelectorView extends StatelessWidget {
  const RobotSelectorView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RobotSelectorViewModel(AppLocator.robotService)..load(),
      child: Scaffold(
        body: Builder(
          builder: (context) {
            final scheme = Theme.of(context).colorScheme;
            final isDark = scheme.brightness == Brightness.dark;
            final titleColor = isDark ? Colors.white : scheme.onSurface;
            final subtitleColor = isDark
                ? Colors.white.withValues(alpha: 0.86)
                : scheme.onSurfaceVariant;

            return Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? AppColors.loginBackgroundGradient
                : AppColors.loginLightBackgroundGradient,
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Consumer<RobotSelectorViewModel>(
                    builder: (context, viewModel, child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.robotSelectorTitle,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: titleColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            context.l10n.robotSelectorSubtitle,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: subtitleColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Expanded(
                            child: _RobotSelectorBody(viewModel: viewModel),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
            );
          },
        ),
      ),
    );
  }
}

class _RobotSelectorBody extends StatelessWidget {
  const _RobotSelectorBody({required this.viewModel});

  final RobotSelectorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    if (viewModel.isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: isDark ? Colors.white : AppColors.primary,
        ),
      );
    }

    if (viewModel.errorMessageKey != null) {
      return Center(
        child: Text(
          context.localizeRobotSelectorError(viewModel.errorMessageKey!),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: isDark ? Colors.white : scheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width > 980
            ? 3
            : width > 640
            ? 2
            : 1;

        return GridView.builder(
          itemCount: viewModel.robots.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.lg,
            mainAxisSpacing: AppSpacing.lg,
            // Kart yuksekligini icerige gore sabitle: genislik degisse de
            // (1/2/3 kolon) kart kisa kalir, ortada bos alan olusmaz.
            mainAxisExtent: 176,
          ),
          itemBuilder: (context, index) {
            final robot = viewModel.robots[index];
            final preparingThis = viewModel.preparingRobotName == robot.name;
            return _RobotCard(
              robot: robot,
              isPreparing: preparingThis,
              disabled: viewModel.isPreparing && !preparingThis,
              onSelect: () async {
                final ok = await viewModel.prepareRobot(robot);
                if (!context.mounted) return;
                if (ok) {
                  context.go(AppRouterConstants.homePath, extra: robot);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        context.localizeRobotSelectorError(
                          viewModel.errorMessageKey ?? 'robot_token_failed',
                        ),
                      ),
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}

class _RobotCard extends StatelessWidget {
  const _RobotCard({
    required this.robot,
    required this.onSelect,
    this.isPreparing = false,
    this.disabled = false,
  });

  final RobotSummary robot;
  final VoidCallback onSelect;

  /// Bu robot icin token aliniyor (butonda spinner).
  final bool isPreparing;

  /// Baska bir robot hazirlanirken bu kart pasiflenir.
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : scheme.onSurface;
    final localizedStatus = context.localizeRobotStatus(robot.status);
    final localizedConnection = context.localizeRobotConnection(robot.connection);
    final statusColor = switch (robot.status) {
      RobotStatus.active => AppColors.success,
      RobotStatus.ready => AppColors.info,
      RobotStatus.maintenance => AppColors.warning,
      RobotStatus.inactive => AppColors.textSecondary,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.1) : scheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.rCard),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.24)
              : scheme.outlineVariant,
        ),
        boxShadow: AppEffects.cardShadow(
          Colors.black.withValues(alpha: isDark ? 0.16 : 0.06),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: AppDimensions.robotCardIconBox,
                  height: AppDimensions.robotCardIconBox,
                  decoration: BoxDecoration(
                    borderRadius: AppSpacing.brMd,
                    gradient: AppColors.heroGradient,
                  ),
                  child: const Icon(
                    Icons.precision_manufacturing_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    robot.name,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                _InfoChip(
                  icon: Icons.circle,
                  text: localizedStatus,
                  color: statusColor,
                ),
                _InfoChip(
                  icon: Icons.wifi_tethering_rounded,
                  text: localizedConnection,
                  color: AppColors.secondary,
                ),
              ],
            ),
            const Spacer(),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: (isPreparing || disabled) ? null : onSelect,
                icon: isPreparing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.open_in_new_rounded),
                label: Text(context.l10n.robotOpenAction),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension _RobotSelectorLocalizationX on BuildContext {
  String localizeRobotSelectorError(String key) {
    switch (key) {
      case 'robot_list_load_failed':
      case 'robot_token_failed':
        return l10n.robotSelectorLoadError;
      default:
        return key;
    }
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.12),
        borderRadius: AppSpacing.brPill,
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 5),
            Text(
              text,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: isDark ? Colors.white : scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
