import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/activity_photo.dart';
import '../widgets/photo_strip.dart';

/// Full-screen photos: swipe between them, pinch to zoom, delete.
class PhotoViewerScreen extends ConsumerStatefulWidget {
  const PhotoViewerScreen({
    super.key,
    required this.photos,
    this.initialIndex = 0,
    this.onOpenActivity,
  });

  final List<ActivityPhoto> photos;
  final int initialIndex;

  /// Shows an "Open activity" button when set (from the all-photos grid).
  final void Function(String activityId)? onOpenActivity;

  @override
  ConsumerState<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends ConsumerState<PhotoViewerScreen> {
  late final List<ActivityPhoto> _photos = [...widget.photos];
  late int _index = widget.initialIndex.clamp(0, _photos.length - 1);
  late final PageController _pages = PageController(initialPage: _index);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete photo?'),
        content: Text(
          'It is removed from this activity and this phone.',
          style: AppText.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final photo = _photos[_index];
    await ref.read(photoRepositoryProvider).delete(photo.id);
    if (!mounted) return;
    if (_photos.length == 1) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _photos.removeAt(_index);
      _index = _index.clamp(0, _photos.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photos[_index];
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('${_index + 1} of ${_photos.length}'),
        actions: [
          if (widget.onOpenActivity != null)
            IconButton(
              key: const Key('photo-open-activity'),
              tooltip: 'Open activity',
              icon: const Icon(Icons.directions_run_rounded),
              onPressed: () => widget.onOpenActivity!(photo.activityId),
            ),
          IconButton(
            key: const Key('photo-delete'),
            tooltip: 'Delete photo',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _delete,
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: _photos.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) => InteractiveViewer(
          maxScale: 5,
          child: Center(
            child: PhotoImage(_photos[i].path, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
