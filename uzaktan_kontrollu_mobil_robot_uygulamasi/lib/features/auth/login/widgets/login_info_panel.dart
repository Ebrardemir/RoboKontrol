import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/auth/login/widgets/login_brand_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';

class LoginInfoPanel extends StatelessWidget {
  const LoginInfoPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final scheme = theme.colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    // Bu panel arka plan gradyaninin uzerinde durur: koyu temada acik tonlar,
    // acik temada ise yuzey metin renkleri kullanilir.
    final titleColor = isDark ? AppColors.loginOnDark : scheme.onSurface;
    final bodyColor = isDark
        ? Colors.white.withValues(alpha: 0.88)
        : scheme.onSurfaceVariant;
    final bulletColor = isDark
        ? Colors.white.withValues(alpha: 0.9)
        : AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        LoginBrandPanel(
          alignStart: true,
          titleColor: titleColor,
          subtitleColor: bodyColor,
          showLabels: true,
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          context.l10n.loginInfoTitle,
          style: textTheme.headlineSmall?.copyWith(
            color: titleColor,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          context.l10n.loginInfoSubtitle,
          style: textTheme.bodyLarge?.copyWith(
            color: bodyColor,
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _BulletLine(text: context.l10n.loginFeatureMultiCamera, color: bulletColor),
        _BulletLine(
          text: context.l10n.loginFeatureLowLatencyControl,
          color: bulletColor,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: _StatTile(value: '3+', label: context.l10n.loginStatCamera),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatTile(value: '24/7', label: context.l10n.loginStatMonitoring),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatTile(value: 'RT', label: context.l10n.loginStatControl),
            ),
          ],
        ),
      ],
    );
  }
}

class _BulletLine extends StatelessWidget {
  const _BulletLine({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final textColor = isDark
        ? Colors.white.withValues(alpha: 0.9)
        : scheme.onSurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: AppDimensions.liveDotSmall,
            height: AppDimensions.liveDotSmall,
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppSpacing.brPill,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final tileColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : AppColors.primary.withValues(alpha: 0.08);
    final tileBorder = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : AppColors.primary.withValues(alpha: 0.20);
    final valueColor = isDark ? Colors.white : AppColors.primary;
    final labelColor = isDark
        ? Colors.white.withValues(alpha: 0.85)
        : scheme.onSurfaceVariant;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: AppSpacing.brMd,
        border: Border.all(color: tileBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xxxs),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
