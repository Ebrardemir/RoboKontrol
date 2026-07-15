import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/models/dashboard_data.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/dashboard_card.dart';

/// 3. Batarya ve sistem karti: yuzde, sicaklik, guc durumu, saglik etiketi.
class BatterySystemCard extends StatelessWidget {
  const BatterySystemCard({super.key, required this.data});

  final BatterySystemData data;

  @override
  Widget build(BuildContext context) {
    final pct = data.batteryPercent;
    final hasData = pct != null;
    final batteryColor = pct == null
        ? AppColors.robotIdle
        : pct <= 20
            ? AppColors.error
            : pct <= 45
                ? AppColors.warning
                : AppColors.robotOnline;

    return DashboardCard(
      title: context.l10n.dashboardBatterySystemTitle,
      icon: Icons.battery_charging_full_rounded,
      iconColor: AppColors.telemetryBattery,
      // Pil verisi yokken saglik rozeti gosterilmez (yaniltici olmasin).
      trailing: hasData
          ? DashboardStatusBadge(
              label: _healthLabel(context, data.health),
              color: _healthColor(data.health),
              icon: data.health == DashboardHealth.normal
                  ? Icons.check_circle_rounded
                  : Icons.warning_amber_rounded,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                pct == null ? DashboardData.noData : '$pct%',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                context.l10n.headerBattery,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: AppSpacing.brSm,
            child: LinearProgressIndicator(
              value: pct == null ? 0 : (pct / 100).clamp(0, 1),
              minHeight: AppDimensions.progressThin,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(batteryColor),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: DashboardMetricTile(
                  icon: Icons.thermostat_rounded,
                  label: context.l10n.dashboardTemperature,
                  value: data.temperatureC == null
                      ? DashboardData.noData
                      : '${data.temperatureC!.toStringAsFixed(1)} °C',
                  color: AppColors.telemetryLatency,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: DashboardMetricTile(
                  icon: Icons.power_rounded,
                  label: context.l10n.dashboardPowerStatus,
                  value: !hasData
                      ? DashboardData.noData
                      : data.powerState == DashboardPowerState.charging
                          ? context.l10n.dashboardPowerCharging
                          : context.l10n.dashboardPowerDischarging,
                  color: AppColors.telemetryAction,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _healthLabel(BuildContext context, DashboardHealth health) {
    switch (health) {
      case DashboardHealth.normal:
        return context.l10n.dashboardHealthNormal;
      case DashboardHealth.warning:
        return context.l10n.dashboardHealthWarning;
      case DashboardHealth.critical:
        return context.l10n.dashboardHealthCritical;
    }
  }

  Color _healthColor(DashboardHealth health) {
    switch (health) {
      case DashboardHealth.normal:
        return AppColors.robotOnline;
      case DashboardHealth.warning:
        return AppColors.warning;
      case DashboardHealth.critical:
        return AppColors.error;
    }
  }
}
