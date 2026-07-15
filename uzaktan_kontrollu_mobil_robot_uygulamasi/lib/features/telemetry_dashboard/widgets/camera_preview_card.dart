import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/camera_localization.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/viewmodel/camera_stream_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/widgets/camera_stream_view.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/dashboard_card.dart';

/// 4. Canli kamera onizleme alani ve kamera turu secimi.
///
/// Anasayfadaki kamera ile **ayni** [CameraStreamViewModel]'i kullanir; burada
/// secilen tur anasayfada da gecerlidir (paylasilan canli akis).
class CameraPreviewCard extends StatelessWidget {
  const CameraPreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cameraViewModel = context.watch<CameraStreamViewModel>();

    return DashboardCard(
      title: context.l10n.dashboardCameraTitle,
      icon: Icons.videocam_rounded,
      iconColor: AppColors.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: AppSpacing.brMd,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppSpacing.brMd,
                border: Border.all(color: AppColors.panelDarkBorder),
              ),
              child: const AspectRatio(
                aspectRatio: 16 / 9,
                child: CameraStreamView(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final type in CameraType.values)
                _CameraTypeChip(
                  label: context.localizeCameraType(type),
                  selected: type == cameraViewModel.selectedType,
                  onTap: () => cameraViewModel.selectType(type),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CameraTypeChip extends StatelessWidget {
  const _CameraTypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final borderColor = selected ? AppColors.primary : scheme.outline;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppSpacing.brPill,
        onTap: onTap,
        child: Container(
          padding: AppSpacing.compactChipInsets,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.18)
                : scheme.surfaceContainerHighest,
            borderRadius: AppSpacing.brPill,
            border: Border.all(color: borderColor),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: selected ? AppColors.primary : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
