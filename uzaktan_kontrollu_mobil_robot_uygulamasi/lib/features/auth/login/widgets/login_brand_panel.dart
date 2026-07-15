import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_effects.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';

class LoginBrandPanel extends StatelessWidget {
  const LoginBrandPanel({
    super.key,
    this.compact = false,
    this.alignStart = false,
    this.titleColor,
    this.subtitleColor,
    this.showLabels = false,
  });

  final bool compact;
  final bool alignStart;
  final Color? titleColor;
  final Color? subtitleColor;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final crossAxis = alignStart
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center;

    return Column(
      crossAxisAlignment: crossAxis,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: AppSpacing.brPanel,
            boxShadow: AppEffects.heroGlow(
              AppColors.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(compact ? 14 : 18),
            child: Icon(
              Icons.precision_manufacturing_rounded,
              color: Colors.white,
              size: compact ? 40 : 48,
            ),
          ),
        ),
        if (showLabels) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.appTitle,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              color: titleColor,
              fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 22) + 8,
            ),
          ),
          const SizedBox(height: AppSpacing.xxxs),
          Text(
            context.l10n.loginOperatorConsole,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: subtitleColor,
              fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 12) + 4,
            ),
            ),
        ],
      ],
    );
  }
}
