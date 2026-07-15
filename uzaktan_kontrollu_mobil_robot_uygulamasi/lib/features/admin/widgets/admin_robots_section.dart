import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/network/auth_api.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/admin_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/viewmodel/admin_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/widgets/admin_common.dart';

/// Robot yonetimi: listele + ekle (+ ileride devre-disi/sil).
class AdminRobotsSection extends StatelessWidget {
  const AdminRobotsSection({super.key, required this.viewModel});

  final AdminViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminSectionHeader(
          title: context.l10n.adminRobotsTitle,
          subtitle: context.l10n.adminRobotsSubtitle,
          // Robot ekleme kaldirildi (istek uzerine).
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: viewModel.robots.isEmpty
              ? AdminEmpty(message: context.l10n.adminRobotsEmpty)
              : ListView.builder(
                  itemCount: viewModel.robots.length,
                  itemBuilder: (context, i) =>
                      _RobotRow(viewModel: viewModel, robot: viewModel.robots[i]),
                ),
        ),
      ],
    );
  }
}

class _RobotRow extends StatelessWidget {
  const _RobotRow({required this.viewModel, required this.robot});

  final AdminViewModel viewModel;
  final AuthRobot robot;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final online = robot.status.toLowerCase() == 'online';

    return AdminCard(
      child: Row(
        children: [
          Icon(Icons.smart_toy_rounded, color: AppColors.secondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  robot.name.isNotEmpty ? robot.name : robot.robotId,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  '${robot.robotId}  •  ${robot.host}:${robot.port}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          AdminChip(
            text: online
                ? context.l10n.adminRobotOnline
                : context.l10n.adminRobotOffline,
            color: online ? AppColors.success : AppColors.textSecondary,
          ),
          if (AdminConfig.mutationsEnabled) ...[
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              tooltip: online
                  ? context.l10n.adminRobotDisable
                  : context.l10n.adminRobotEnable,
              onPressed: () async {
                final ok = await viewModel.setRobotEnabled(robot.id, !online);
                if (context.mounted) {
                  adminShowSnack(
                    context,
                    ok ? context.l10n.adminSaveSuccess : context.l10n.adminFeatureUnavailable,
                    success: ok,
                  );
                }
              },
              icon: Icon(
                online ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ),
            IconButton(
              tooltip: context.l10n.adminActionDelete,
              onPressed: () async {
                final confirmed = await adminConfirm(
                  context,
                  title: context.l10n.adminConfirmDeleteTitle,
                  message: context.l10n.adminConfirmDeleteRobot,
                );
                if (!confirmed) return;
                final ok = await viewModel.deleteRobot(robot.id);
                if (context.mounted) {
                  adminShowSnack(
                    context,
                    ok ? context.l10n.adminSaveSuccess : context.l10n.adminFeatureUnavailable,
                    success: ok,
                  );
                }
              },
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }
}
