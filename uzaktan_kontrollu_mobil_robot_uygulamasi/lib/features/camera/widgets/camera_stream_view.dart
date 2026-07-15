import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/viewmodel/camera_stream_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/mjpeg_stream_view.dart';

/// Paylasilan [CameraStreamViewModel]'e bagli, tekrar kullanilabilir canli kamera
/// onizlemesi: MJPEG akisi + durum gostergesi + hata/yeniden-dene.
///
/// Provider agacinda bir [CameraStreamViewModel] bulunmasini bekler (HomeView saglar).
/// Anasayfa disindaki sayfalarda (dashboard, harita) tek satirla canli kamera verir.
class CameraStreamView extends StatelessWidget {
  const CameraStreamView({
    super.key,
    this.fit = BoxFit.cover,
    this.showStatusPill = true,
  });

  final BoxFit fit;
  final bool showStatusPill;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CameraStreamViewModel>();
    return Stack(
      children: [
        Positioned.fill(
          child: MjpegStreamView(
            streamUrl: vm.currentStreamUrl,
            reconnectToken: vm.reconnectToken,
            onStateChanged: vm.reportState,
            fit: fit,
            loadingBuilder: (_) => const _CameraPreviewBackdrop(showSpinner: true),
            errorBuilder: (_) => const _CameraPreviewBackdrop(showSpinner: false),
          ),
        ),
        if (showStatusPill)
          Positioned(
            left: AppSpacing.smPlus,
            top: AppSpacing.smPlus,
            child: CameraStatusPill(state: vm.connectionState),
          ),
        if (vm.hasError)
          Positioned.fill(
            child: Center(child: CameraRetryButton(onRetry: vm.retry)),
          ),
      ],
    );
  }
}

/// Sol ust durum gostergesi: Canli / Baglaniyor / Cevrimdisi.
class CameraStatusPill extends StatelessWidget {
  const CameraStatusPill({super.key, required this.state});

  final CameraConnectionState state;

  @override
  Widget build(BuildContext context) {
    final (Color color, String label) = switch (state) {
      CameraConnectionState.live => (
          AppColors.success,
          context.l10n.cameraStatusLive,
        ),
      CameraConnectionState.connecting => (
          AppColors.warning,
          context.l10n.cameraStatusConnecting,
        ),
      CameraConnectionState.error => (
          AppColors.error,
          context.l10n.cameraStatusOffline,
        ),
    };

    return Container(
      padding: AppSpacing.compactChipInsets,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.32),
        borderRadius: AppSpacing.brPill,
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppDimensions.liveDot,
            height: AppDimensions.liveDot,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.xxsPlus),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Akis koptugunda gosterilen "Yeniden Dene" butonu.
class CameraRetryButton extends StatelessWidget {
  const CameraRetryButton({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh_rounded),
      label: Text(context.l10n.cameraRetry),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.black.withValues(alpha: 0.55),
        foregroundColor: Colors.white,
      ),
    );
  }
}

/// Kare gelmeden onceki yukleme / cevrimdisi arka plani.
class _CameraPreviewBackdrop extends StatelessWidget {
  const _CameraPreviewBackdrop({required this.showSpinner});

  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.previewGradient),
      child: Center(
        child: showSpinner
            ? const CircularProgressIndicator()
            : Icon(
                Icons.videocam_off_rounded,
                color: Colors.white.withValues(alpha: 0.6),
                size: AppDimensions.iconXl,
              ),
      ),
    );
  }
}
