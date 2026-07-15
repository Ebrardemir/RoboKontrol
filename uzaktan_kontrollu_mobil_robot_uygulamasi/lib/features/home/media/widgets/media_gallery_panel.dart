import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/capture_localization.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/media_item.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/media_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/widgets/video_player_screen.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/media/viewmodel/media_gallery_view_model.dart';

/// Backend'deki (`GET /media`) foto ve videolari listeler; foto'yu `Image.network`,
/// video'yu [VideoPlayerScreen] ile acar.
class MediaGalleryPanel extends StatelessWidget {
  const MediaGalleryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MediaGalleryViewModel>();
    final filtered = viewModel.filteredItems;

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
            _MediaHeader(
              totalCount: viewModel.items.length,
              onRefresh: viewModel.load,
            ),
            const SizedBox(height: AppSpacing.md),
            _MediaFilterBar(
              selectedFilter: viewModel.selectedFilter,
              onFilterSelected: viewModel.selectFilter,
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (viewModel.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (viewModel.errorMessageKey != null) {
                    return _MediaInfoState(
                      icon: Icons.error_outline_rounded,
                      title: context.l10n.mediaLoadErrorTitle,
                      subtitle: context.localizeCaptureError(
                        viewModel.errorMessageKey,
                      ),
                    );
                  }

                  if (filtered.isEmpty) {
                    return _MediaInfoState(
                      icon: Icons.photo_library_outlined,
                      title: context.l10n.mediaEmptyTitle,
                      subtitle: context.l10n.mediaEmptySubtitle,
                    );
                  }

                  return _MediaGrid(items: filtered);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaHeader extends StatelessWidget {
  const _MediaHeader({required this.totalCount, required this.onRefresh});

  final int totalCount;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.mediaArchiveTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xxxs),
              Text(
                context.l10n.mediaArchiveSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: context.l10n.mediaRefresh,
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: AppSpacing.brPill,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Text(
            '$totalCount',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _MediaFilterBar extends StatelessWidget {
  const _MediaFilterBar({
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  final MediaGalleryFilter selectedFilter;
  final ValueChanged<MediaGalleryFilter> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    final filters = [
      (MediaGalleryFilter.all, context.l10n.mediaFilterAll,
          Icons.dashboard_customize_rounded),
      (MediaGalleryFilter.photos, context.l10n.mediaFilterPhotos,
          Icons.photo_library_rounded),
      (MediaGalleryFilter.videos, context.l10n.mediaFilterVideos,
          Icons.video_library_rounded),
    ];

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: filters.map((filter) {
        final selected = selectedFilter == filter.$1;
        return InkWell(
          borderRadius: AppSpacing.brPill,
          onTap: () => onFilterSelected(filter.$1),
          child: AnimatedContainer(
            duration: AppSpacing.quick,
            curve: Curves.easeOutCubic,
            padding: AppSpacing.chipInsets,
            decoration: BoxDecoration(
              gradient: selected ? AppColors.heroGradient : null,
              color: selected ? null : Theme.of(context).colorScheme.surface,
              borderRadius: AppSpacing.brPill,
              border: Border.all(
                color: selected
                    ? Colors.transparent
                    : Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  filter.$3,
                  size: AppDimensions.iconSm,
                  color: selected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  filter.$2,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? Colors.white : null,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _MediaGrid extends StatelessWidget {
  const _MediaGrid({required this.items});

  final List<MediaItem> items;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        childAspectRatio: 0.82,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        final isPhoto = item.type == MediaType.photo;

        return InkWell(
          borderRadius: AppSpacing.brXl,
          onTap: () => _open(context, item),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppSpacing.brXl,
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              gradient: AppColors.stageGradient,
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: AppSpacing.brXl,
                    child: isPhoto
                        ? Image.network(
                            item.authedUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) =>
                                progress == null
                                    ? child
                                    : const _MediaLoading(),
                            errorBuilder: (context, error, stackTrace) =>
                                const _MediaFallback(icon: Icons.broken_image_rounded),
                          )
                        : const _MediaFallback(icon: Icons.movie_rounded),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: AppSpacing.brXl,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.05),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.42),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!isPhoto)
                  const Positioned.fill(
                    child: Center(
                      child: Icon(
                        Icons.play_circle_fill_rounded,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ),
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: _MediaTypePill(type: item.type),
                ),
                Positioned(
                  left: AppSpacing.sm,
                  right: AppSpacing.sm,
                  bottom: AppSpacing.sm,
                  child: _MediaCaption(item: item),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _open(BuildContext context, MediaItem item) {
    if (item.type == MediaType.video) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VideoPlayerScreen(
            url: item.authedUrl,
            title: context.l10n.mediaTypeVideo,
          ),
        ),
      );
      return;
    }

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.mediaPreviewBarrierLabel,
      barrierColor: Colors.black.withValues(alpha: 0.88),
      transitionDuration: AppSpacing.normal,
      pageBuilder: (context, animation, secondaryAnimation) =>
          _PhotoPreviewSheet(item: item),
    );
  }
}

/// Foto/video kutusunun altindaki zaman bilgisi.
class _MediaCaption extends StatelessWidget {
  const _MediaCaption({required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final captured = item.capturedAt;
    final label = captured == null ? item.name : _formatTimestamp(captured);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.30),
        borderRadius: AppSpacing.brLg,
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  static String _formatTimestamp(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$day.$month.${value.year} $hour:$minute';
  }
}

class _PhotoPreviewSheet extends StatelessWidget {
  const _PhotoPreviewSheet({required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const Spacer(),
                  _MediaTypePill(type: item.type),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ClipRRect(
                  borderRadius: AppSpacing.brHero,
                  child: Image.network(
                    item.authedUrl,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    loadingBuilder: (context, child, progress) =>
                        progress == null ? child : const _MediaLoading(),
                    errorBuilder: (context, error, stackTrace) =>
                        const _MediaFallback(icon: Icons.broken_image_rounded),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaTypePill extends StatelessWidget {
  const _MediaTypePill({required this.type});

  final MediaType type;

  @override
  Widget build(BuildContext context) {
    final isPhoto = type == MediaType.photo;
    return Container(
      padding: AppSpacing.compactChipInsets,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: AppSpacing.brPill,
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPhoto ? Icons.image_rounded : Icons.videocam_rounded,
            size: AppDimensions.iconSm,
            color: Colors.white,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            isPhoto ? context.l10n.mediaTypePhoto : context.l10n.mediaTypeVideo,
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

class _MediaInfoState extends StatelessWidget {
  const _MediaInfoState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaLoading extends StatelessWidget {
  const _MediaLoading();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(gradient: AppColors.previewInnerGradient),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _MediaFallback extends StatelessWidget {
  const _MediaFallback({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.previewInnerGradient),
      child: Center(
        child: Icon(
          icon,
          size: AppDimensions.iconXl + 12,
          color: Colors.white.withValues(alpha: 0.92),
        ),
      ),
    );
  }
}
