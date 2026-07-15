import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/network/auth_api.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/viewmodel/admin_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/widgets/admin_common.dart';

/// Atama yonetimi: operatorlere robot ata / kaldir. (Ekleme ve kaldirma
/// uclari backend'de hazir; bayraga bagli degil.)
class AdminAssignmentsSection extends StatelessWidget {
  const AdminAssignmentsSection({super.key, required this.viewModel});

  final AdminViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminSectionHeader(
          title: context.l10n.adminAssignmentsTitle,
          subtitle: context.l10n.adminAssignmentsSubtitle,
          actionLabel: context.l10n.adminAddAssignment,
          onAction: () => _showAddDialog(context),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: viewModel.assignments.isEmpty
              ? AdminEmpty(message: context.l10n.adminAssignmentsEmpty)
              : ListView.builder(
                  itemCount: viewModel.assignments.length,
                  itemBuilder: (context, i) => _AssignmentRow(
                    viewModel: viewModel,
                    assignment: viewModel.assignments[i],
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final operators = viewModel.operators;
    final robots = viewModel.robots;

    if (operators.isEmpty || robots.isEmpty) {
      adminShowSnack(context, l10n.adminSaveError, success: false);
      return;
    }

    int? userId = operators.first.id;
    int? robotDbId = robots.first.id;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(l10n.adminAddAssignment),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: userId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.adminSelectUser),
                items: [
                  for (final u in operators)
                    DropdownMenuItem(value: u.id, child: Text(u.username)),
                ],
                onChanged: (v) => setState(() => userId = v),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<int>(
                initialValue: robotDbId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.adminSelectRobot),
                items: [
                  for (final r in robots)
                    DropdownMenuItem(
                      value: r.id,
                      child: Text(r.name.isNotEmpty ? r.name : r.robotId),
                    ),
                ],
                onChanged: (v) => setState(() => robotDbId = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.adminActionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.adminActionAdd),
            ),
          ],
        ),
      ),
    );

    if (ok != true || userId == null || robotDbId == null) return;

    final success = await viewModel.addAssignment(
      userId: userId!,
      robotId: robotDbId!,
    );
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: success ? AppColors.success : AppColors.error,
      content: Text(success ? l10n.adminSaveSuccess : l10n.adminSaveError),
    ));
  }
}

class _AssignmentRow extends StatelessWidget {
  const _AssignmentRow({required this.viewModel, required this.assignment});

  final AdminViewModel viewModel;
  final AdminAssignment assignment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AdminCard(
      child: Row(
        children: [
          Icon(Icons.person_rounded, color: AppColors.primary, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              viewModel.usernameForId(assignment.userId),
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Icon(Icons.arrow_forward_rounded, size: 16),
          ),
          Icon(Icons.smart_toy_rounded, color: AppColors.secondary, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              viewModel.robotLabelForId(assignment.robotId),
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: context.l10n.adminActionDelete,
            onPressed: () async {
              final confirmed = await adminConfirm(
                context,
                title: context.l10n.adminConfirmDeleteTitle,
                message: context.l10n.adminConfirmDeleteAssignment,
              );
              if (!confirmed) return;
              final ok = await viewModel.removeAssignment(
                userId: assignment.userId,
                robotId: assignment.robotId,
              );
              if (context.mounted) {
                adminShowSnack(
                  context,
                  ok ? context.l10n.adminSaveSuccess : context.l10n.adminSaveError,
                  success: ok,
                );
              }
            },
            icon: const Icon(Icons.link_off_rounded, color: AppColors.error),
          ),
        ],
      ),
    );
  }
}
