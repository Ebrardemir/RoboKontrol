import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/network/auth_api.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/admin_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/viewmodel/admin_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/widgets/admin_common.dart';

/// Kullanici yonetimi: listele + ekle (+ ileride sil/rol/pasif).
class AdminUsersSection extends StatelessWidget {
  const AdminUsersSection({super.key, required this.viewModel});

  final AdminViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminSectionHeader(
          title: context.l10n.adminUsersTitle,
          subtitle: context.l10n.adminUsersSubtitle,
          actionLabel: context.l10n.adminAddUser,
          onAction: () => _showAddDialog(context),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: viewModel.users.isEmpty
              ? AdminEmpty(message: context.l10n.adminUsersEmpty)
              : ListView.builder(
                  itemCount: viewModel.users.length,
                  itemBuilder: (context, i) =>
                      _UserRow(viewModel: viewModel, user: viewModel.users[i]),
                ),
        ),
      ],
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final userCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String role = 'operator';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(l10n.adminAddUser),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: userCtrl,
                  decoration: InputDecoration(labelText: l10n.adminFieldUsername),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.adminValidationRequired
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: InputDecoration(labelText: l10n.adminFieldPassword),
                  validator: (v) => (v == null || v.trim().length < 4)
                      ? l10n.adminValidationRequired
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: InputDecoration(labelText: l10n.adminFieldRole),
                  items: [
                    DropdownMenuItem(
                        value: 'operator', child: Text(l10n.adminRoleOperator)),
                    DropdownMenuItem(
                        value: 'admin', child: Text(l10n.adminRoleAdmin)),
                  ],
                  onChanged: (v) => setState(() => role = v ?? 'operator'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.adminActionCancel),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: Text(l10n.adminActionAdd),
            ),
          ],
        ),
      ),
    );

    if (ok != true) return;

    final success = await viewModel.addUser(
      username: userCtrl.text.trim(),
      password: passCtrl.text,
      role: role,
    );
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: success ? AppColors.success : AppColors.error,
      content: Text(success ? l10n.adminSaveSuccess : l10n.adminSaveError),
    ));
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({required this.viewModel, required this.user});

  final AdminViewModel viewModel;
  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AdminCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary.withValues(alpha: 0.16),
            child: Icon(
              user.isAdmin ? Icons.shield_rounded : Icons.person_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              user.username,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          AdminChip(
            text: user.isAdmin
                ? context.l10n.adminRoleAdmin
                : context.l10n.adminRoleOperator,
            color: user.isAdmin ? AppColors.primary : AppColors.secondary,
          ),
          const SizedBox(width: AppSpacing.xs),
          AdminChip(
            text: user.isActive
                ? context.l10n.adminUserActive
                : context.l10n.adminUserInactive,
            color: user.isActive ? AppColors.success : AppColors.textSecondary,
          ),
          if (AdminConfig.mutationsEnabled) ...[
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              tooltip: context.l10n.adminActionDelete,
              onPressed: () async {
                final confirmed = await adminConfirm(
                  context,
                  title: context.l10n.adminConfirmDeleteTitle,
                  message: context.l10n.adminConfirmDeleteUser,
                );
                if (!confirmed) return;
                final ok = await viewModel.deleteUser(user.id);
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
