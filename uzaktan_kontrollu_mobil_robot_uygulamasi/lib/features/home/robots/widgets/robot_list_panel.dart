import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/home_localization.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_effects.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/models/robot_summary.dart';

class RobotListPanel extends StatelessWidget {
  const RobotListPanel({
    super.key,
    required this.robots,
    required this.activeRobotName,
    required this.onSelectRobot,
    this.activeBatteryPercent,
  });

  final List<RobotSummary> robots;
  final String activeRobotName;
  final ValueChanged<RobotSummary> onSelectRobot;

  /// Aktif (bagli) robotun canli pil yuzdesi (telemetri `sensor_status`'tan).
  /// `/robots` pil dondurmedigi icin yalnizca bagli robotun degeri bilinir;
  /// diger robotlar icin null → tile'da "—" gosterilir.
  final double? activeBatteryPercent;

  @override
  Widget build(BuildContext context) {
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
            Text(
              context.l10n.robotListTitle,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.l10n.robotListSubtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: GridView.builder(
                itemCount: robots.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 360,
                  childAspectRatio: 1.24,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                ),
                itemBuilder: (context, index) {
                  final robot = robots[index];
                  final isActive = robot.name == activeRobotName;
                  return _RobotTile(
                    robot: robot,
                    selected: isActive,
                    batteryPercent: isActive ? activeBatteryPercent : null,
                    onTap: () => onSelectRobot(robot),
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

class _RobotTile extends StatelessWidget {
  const _RobotTile({
    required this.robot,
    required this.selected,
    required this.onTap,
    this.batteryPercent,
  });

  final RobotSummary robot;
  final bool selected;
  final VoidCallback onTap;

  /// Canli pil yuzdesi (yalnizca bagli robot icin); null → "—".
  final double? batteryPercent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final localizedStatus = context.localizeRobotStatus(robot.status);
    final statusColor = switch (robot.status) {
      RobotStatus.active => AppColors.success,
      RobotStatus.ready => AppColors.info,
      RobotStatus.maintenance => AppColors.warning,
      RobotStatus.inactive => AppColors.textSecondary,
    };

    // Secili kart renkli gradyan uzerinde (acik metin); secili olmayan kart
    // tema yuzeyini kullanir, boylece light mode'da da dogru gorunur.
    final onTile = selected ? AppColors.onStage : scheme.onSurface;
    final onTileMuted = selected ? AppColors.onStageMuted : scheme.onSurfaceVariant;
    final iconBoxColor = selected
        ? AppColors.onStage.withValues(alpha: 0.18)
        : scheme.primary.withValues(alpha: 0.12);
    final iconColor = selected ? AppColors.onStage : scheme.primary;
    final trackColor = selected
        ? AppColors.onStage.withValues(alpha: 0.24)
        : scheme.onSurface.withValues(alpha: 0.12);

    // Canli pil yalnizca bagli robot icin bilinir; yoksa "—" + bos cubuk.
    final pct = batteryPercent;
    final hasBattery = pct != null;
    final batteryValue = hasBattery ? (pct.clamp(0.0, 100.0) / 100.0) : 0.0;
    final batteryColor = !hasBattery
        ? trackColor
        : (pct >= 65 ? AppColors.success : AppColors.warning);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: selected ? AppColors.heroGradient : null,
        color: selected ? null : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.rCard),
        border: Border.all(
          color: selected ? AppColors.secondary : scheme.outlineVariant,
          width: selected ? 1.6 : 1,
        ),
        boxShadow: selected
            ? AppEffects.elevatedShadow(AppColors.primary.withValues(alpha: 0.35))
            : null,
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
                    color: iconBoxColor,
                    borderRadius: AppSpacing.brMd,
                  ),
                  child: Icon(
                    Icons.precision_manufacturing_rounded,
                    color: iconColor,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    robot.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: onTile,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                _MiniChip(
                  icon: Icons.circle,
                  label: localizedStatus,
                  color: statusColor,
                  labelColor: onTile,
                ),
                _MiniChip(
                  icon: Icons.wifi_tethering_rounded,
                  label: context.localizeRobotConnection(robot.connection),
                  color: AppColors.secondary,
                  labelColor: onTile,
                ),
              ],
            ),
            const Spacer(),
            Text(
              context.l10n.robotCharge(hasBattery ? '${pct.round()}' : '—'),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: onTile,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xxsPlus),
            LinearProgressIndicator(
              value: batteryValue,
              minHeight: 8,
              backgroundColor: trackColor,
              valueColor: AlwaysStoppedAnimation<Color>(batteryColor),
              borderRadius: AppSpacing.brPill,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(
                  selected
                      ? context.l10n.robotOpenSelected
                      : context.l10n.robotOpenAction,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: selected
                      ? AppColors.onStage.withValues(alpha: 0.26)
                      : scheme.primary,
                  foregroundColor: selected ? AppColors.onStage : scheme.onPrimary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              context.l10n.robotLatency(robot.latencyMs.toStringAsFixed(1)),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: onTileMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.labelColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: AppSpacing.brPill,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11, color: color),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: labelColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
