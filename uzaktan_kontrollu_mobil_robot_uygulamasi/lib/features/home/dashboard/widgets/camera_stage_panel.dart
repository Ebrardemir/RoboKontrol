import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/widgets/camera_stream_view.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_effects.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/home_localization.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/mjpeg_stream_view.dart';

/// Dashboard kamera panelini ve kamera modu secim cubugunu gosterir.
class CameraStagePanel extends StatelessWidget {
  const CameraStagePanel({
    super.key,
    required this.modes,
    required this.selectedMode,
    required this.onModeSelected,
    required this.streamUrl,
    this.connectionState = CameraConnectionState.connecting,
    this.errorMessageKey,
    this.reconnectToken = 0,
    this.onStreamStateChanged,
    this.onRetry,
    this.onFullscreenTap,
    this.isFullscreen = false,
    this.isEditingModes = false,
    this.onReorderModes,
    this.onHideMode,
  });

  final List<String> modes;
  final int selectedMode;
  final ValueChanged<int> onModeSelected;

  /// Gosterilecek MJPEG akis adresi (secili kamera turune gore).
  final String streamUrl;

  /// Canli akisin anlik durumu (durum gostergesi + retry icin).
  final CameraConnectionState connectionState;
  final String? errorMessageKey;

  /// Yeniden baglanmayi tetikleyen jeton (VM'den).
  final int reconnectToken;

  /// Akis durumu degisince VM'e bildirim (MjpegStreamView -> VM).
  final void Function(CameraConnectionState state, String? errorKey)?
      onStreamStateChanged;

  /// "Yeniden Dene" aksiyonu.
  final VoidCallback? onRetry;
  final VoidCallback? onFullscreenTap;
  final bool isFullscreen;
  final bool isEditingModes;
  final void Function(int oldIndex, int newIndex)? onReorderModes;
  final ValueChanged<String>? onHideMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // Kamera yokken görünen koyu zemin (kameranın ALTINDA, üstünü kapatmaz).
        gradient: AppColors.stageGradient,
        borderRadius: AppSpacing.brXl,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: AppEffects.stageShadow(Colors.black.withValues(alpha: 0.18)),
      ),
      child: ClipRRect(
        borderRadius: AppSpacing.brXl,
        child: RepaintBoundary(
          child: Stack(
            children: [
              Positioned.fill(
                child: MjpegStreamView(
                  streamUrl: streamUrl,
                  reconnectToken: reconnectToken,
                  onStateChanged: onStreamStateChanged,
                  fit: BoxFit.cover,
                  timeout: const Duration(seconds: 10),
                  loadingBuilder: (context) => const _CameraLoadingState(),
                  errorBuilder: (context) => const _CameraOfflineState(),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _GridOverlayPainter()),
                ),
              ),
              Positioned(
                left: 16,
                top: 14,
                child: CameraStatusPill(state: connectionState),
              ),
              if (connectionState == CameraConnectionState.error && onRetry != null)
                Positioned.fill(
                  child: Center(
                    child: CameraRetryButton(onRetry: onRetry!),
                  ),
                ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Row(
                  children: [
                    Expanded(
                      child: _ModeSelector(
                        modes: modes,
                        selectedMode: selectedMode,
                        onModeSelected: onModeSelected,
                        isEditing: isEditingModes,
                        onReorderModes: onReorderModes,
                        onHideMode: onHideMode,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.smPlus),
                    _OverlayIconButton(
                      icon: isFullscreen
                          ? Icons.fullscreen_exit_rounded
                          : Icons.fullscreen_rounded,
                      onTap: onFullscreenTap,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverlayIconButton extends StatelessWidget {
  const _OverlayIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.28),
      borderRadius: AppSpacing.brXs,
      child: InkWell(
        borderRadius: AppSpacing.brXs,
        onTap: onTap,
        child: SizedBox(
          width: AppDimensions.overlayButtonSize,
          height: AppDimensions.overlayButtonSize,
          child: Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.modes,
    required this.selectedMode,
    required this.onModeSelected,
    required this.isEditing,
    required this.onReorderModes,
    required this.onHideMode,
  });

  final List<String> modes;
  final int selectedMode;
  final ValueChanged<int> onModeSelected;
  final bool isEditing;
  final void Function(int oldIndex, int newIndex)? onReorderModes;
  final ValueChanged<String>? onHideMode;

  @override
  Widget build(BuildContext context) {
    if (!isEditing || onReorderModes == null) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(modes.length, (index) {
            return Padding(
              padding: EdgeInsets.only(
                right: index == modes.length - 1 ? 0 : AppSpacing.smPlus,
              ),
              child: _ModeChip(
                label: context.localizeCameraMode(modes[index]),
                selected: selectedMode == index,
                onTap: () => onModeSelected(index),
              ),
            );
          }),
        ),
      );
    }

    return SizedBox(
      height: 52,
      child: ReorderableListView(
        scrollDirection: Axis.horizontal,
        buildDefaultDragHandles: false,
        onReorder: (oldIndex, newIndex) {
          if (newIndex > oldIndex) {
            newIndex -= 1;
          }
          onReorderModes!(oldIndex, newIndex);
        },
        children: [
          for (int index = 0; index < modes.length; index++)
            Padding(
              key: ValueKey(modes[index]),
              padding: EdgeInsets.only(
                right: index == modes.length - 1 ? 0 : AppSpacing.smPlus,
              ),
              child: _EditableModeChip(
                label: context.localizeCameraMode(modes[index]),
                selected: selectedMode == index,
                onTap: () => onModeSelected(index),
                index: index,
                onHide: onHideMode == null ? null : () => onHideMode!(modes[index]),
              ),
            ),
        ],
      ),
    );
  }
}

class _EditableModeChip extends StatelessWidget {
  const _EditableModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.index,
    required this.onHide,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int index;
  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _ModeChip(
            label: label,
            selected: selected,
            onTap: onTap,
          ),
        ),
        Positioned(
          left: 8,
          top: 0,
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.xxsPlus),
                  decoration: BoxDecoration(
                    color: AppColors.dashboardEditSurface,
                    borderRadius: AppSpacing.brXs,
                    border: Border.all(color: AppColors.dashboardEditBorder),
                  ),
                  child: const Icon(
                    Icons.drag_indicator_rounded,
                    size: 16,
                    color: Colors.white70,
                  ),
                ),
              ),
              if (onHide != null) ...[
                const SizedBox(width: AppSpacing.xxsPlus),
                InkWell(
                  borderRadius: AppSpacing.brXs,
                  onTap: onHide,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.xxsPlus),
                    decoration: BoxDecoration(
                      color: AppColors.dashboardEditSurface,
                      borderRadius: AppSpacing.brXs,
                      border: Border.all(color: AppColors.dashboardEditBorder),
                    ),
                    child: const Icon(
                      Icons.visibility_off_rounded,
                      size: 16,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppSpacing.brMd,
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppSpacing.swift,
        padding: AppSpacing.modeButtonInsets,
        decoration: BoxDecoration(
          gradient: selected ? AppColors.heroGradient : null,
          color: selected ? null : Colors.black.withValues(alpha: 0.32),
          borderRadius: AppSpacing.brMd,
          border: Border.all(
            color: selected ? AppColors.secondary : Colors.white24,
            width: selected ? 1.6 : 1,
          ),
          boxShadow: selected
              ? AppEffects.selectedGlow(
                  AppColors.primary.withValues(alpha: 0.4),
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: AppSpacing.xxsPlus),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;

    const gap = 30.0;
    for (double x = 0; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CameraLoadingState extends StatelessWidget {
  const _CameraLoadingState();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.16),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.cameraLoading,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraOfflineState extends StatelessWidget {
  const _CameraOfflineState();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.22),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.videocam_off_rounded,
            color: Colors.white70,
            size: 40,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.cameraOfflineTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.cameraOfflineSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

