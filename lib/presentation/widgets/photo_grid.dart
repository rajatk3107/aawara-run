import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/activity_photo.dart';
import '../screens/activity_detail_screen.dart';
import '../screens/photo_viewer_screen.dart';
import 'photo_strip.dart';

/// Every photo on every activity, newest activity first.
class PhotoGridSliver extends ConsumerWidget {
  const PhotoGridSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allPhotosProvider).valueOrNull ?? const [];
    if (all.isEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.all(AppSpace.xl),
        sliver: SliverToBoxAdapter(
          child: Column(
            children: [
              const Icon(
                Icons.photo_library_outlined,
                color: AppColors.textTertiary,
                size: 28,
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                'Photos you add to activities show up here.',
                textAlign: TextAlign.center,
                style: AppText.caption,
              ),
            ],
          ),
        ),
      );
    }
    final photos = [for (final x in all) x.photo];
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
        ),
        itemCount: photos.length,
        itemBuilder: (context, i) => GestureDetector(
          key: Key('grid-photo-$i'),
          onTap: () => _open(context, photos, i),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: PhotoImage(photos[i].path, cacheWidth: 360),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, List<ActivityPhoto> photos, int i) {
    final navigator = Navigator.of(context);
    navigator.push(
      MaterialPageRoute(
        builder: (_) => PhotoViewerScreen(
          photos: photos,
          initialIndex: i,
          onOpenActivity: (id) => navigator.push(
            MaterialPageRoute(
              builder: (_) => ActivityDetailScreen(activityId: id),
            ),
          ),
        ),
      ),
    );
  }
}

/// The photos on one activity as a horizontal strip; nothing when none.
class ActivityPhotoStrip extends ConsumerWidget {
  const ActivityPhotoStrip({super.key, required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos =
        ref.watch(activityPhotosProvider(activityId)).valueOrNull ?? const [];
    if (photos.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: SizedBox(
        key: const Key('photo-strip'),
        height: 112,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: photos.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpace.sm),
          itemBuilder: (context, i) => PhotoThumb(
            key: Key('strip-photo-$i'),
            path: photos[i].path,
            size: 112,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    PhotoViewerScreen(photos: photos, initialIndex: i),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
