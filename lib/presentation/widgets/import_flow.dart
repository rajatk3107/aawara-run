import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/import_service.dart';
import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/import/imported_activity.dart';
import '../../data/import/strava_archive.dart';
import '../screens/activity_detail_screen.dart';
import 'rebuild_progress.dart';

/// Refuses while a recording is live or waiting to be saved.
Future<bool> _recording(WidgetRef ref) async {
  final live =
      ref.exists(runControllerProvider) &&
      ref.read(runControllerProvider).isRecording;
  return live ||
      await ref.read(activityRepositoryProvider).loadActiveSession() != null;
}

String importSummary(ImportResult r) {
  final parts = [
    'Imported ${r.imported}',
    if (r.merged > 0) '${r.merged} added to activities here',
    if (r.skipped > 0) '${r.skipped} already here',
    if (r.failed > 0) "${r.failed} couldn't be read",
  ];
  return parts.join(' · ');
}

Future<void> _rebuildRecords(BuildContext context, WidgetRef ref) async {
  final custom = (await ref.read(settingsProvider.future)).customPrDistances;
  if (!context.mounted) return;
  await withRebuildProgress(
    context,
    (onProgress) => ref
        .read(recordsServiceProvider)
        .rebuildAll(customDistances: custom, onProgress: onProgress),
  );
}

/// Picks a Strava export zip, shows what's in it, and imports it.
Future<void> runArchiveImport(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) =>
      messenger.showSnackBar(SnackBar(content: Text(text)));
  if (await _recording(ref)) {
    say('Finish or discard your recording first');
    return;
  }
  final path = await ref.read(documentPickerProvider).open();
  if (path == null || !context.mounted) return;

  final StravaArchive archive;
  try {
    archive = StravaArchive.open(path);
  } on ImportFormatException catch (e) {
    say(e.message);
    return;
  }
  try {
    final service = ref.read(importServiceProvider);
    final preview = await service.previewArchive(archive);
    if (!context.mounted) return;
    if (preview.total - preview.duplicates <= 0 && preview.mergeable == 0) {
      say('Everything in that export is already here');
      return;
    }
    final choice = await _confirm(context, preview);
    if (choice == null || !context.mounted) return;

    var cancel = false;
    final progress = ValueNotifier<(int, int)>((0, preview.total));
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          _ProgressDialog(progress: progress, onCancel: () => cancel = true),
    );
    final ImportResult result;
    try {
      result = await service.importArchive(
        archive,
        onProgress: (done, total) => progress.value = (done, total),
        isCancelled: () => cancel,
        mergeDuplicates: choice.mergeDuplicates,
      );
    } finally {
      navigator.pop();
      progress.dispose();
    }
    if ((result.imported > 0 || result.merged > 0) && context.mounted) {
      await _rebuildRecords(context, ref);
    }
    say(importSummary(result));
  } catch (e) {
    say("Couldn't import: $e");
  } finally {
    archive.close();
  }
}

/// Imports one GPX/FIT/TCX file (picked, or opened with the app) and
/// opens it.
Future<void> runFileImport(
  BuildContext context,
  WidgetRef ref, {
  String? path,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) =>
      messenger.showSnackBar(SnackBar(content: Text(text)));
  if (await _recording(ref)) {
    say('Finish or discard your recording first');
    return;
  }
  final file =
      path ??
      await ref
          .read(documentPickerProvider)
          .open(
            mimes: const [
              'application/gpx+xml',
              'application/vnd.garmin.tcx+xml',
              'application/vnd.ant.fit',
              'application/octet-stream',
              'application/xml',
              'text/xml',
            ],
          );
  if (file == null || !context.mounted) return;
  try {
    final id = await ref.read(importServiceProvider).importFile(file);
    if (id == null) {
      say('That activity is already here');
      return;
    }
    if (context.mounted) await _rebuildRecords(context, ref);
    say('Activity imported');
    if (context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ActivityDetailScreen(activityId: id)),
      );
    }
  } on ImportFormatException catch (e) {
    say(e.message);
  } catch (e) {
    say("Couldn't import: $e");
  }
}

/// What to do with the archive; null when cancelled.
typedef _ImportChoice = ({bool mergeDuplicates});

Future<_ImportChoice?> _confirm(BuildContext context, ImportPreview p) {
  final months = DateFormat('MMM y');
  final range = p.first == null || p.last == null
      ? ''
      : ' · ${months.format(p.first!.toLocal())} – '
            '${months.format(p.last!.toLocal())}';
  final fresh = p.total - p.duplicates;
  var merge = true;
  return showDialog<_ImportChoice>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Import from Strava?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${p.total} activities$range', style: AppText.bodyStrong),
            const SizedBox(height: AppSpace.sm),
            Text('$fresh new', style: AppText.body),
            if (p.duplicates > 0)
              Text(
                '${p.duplicates} already here (skipped)',
                style: AppText.body,
              ),
            if (p.withoutGps > 0)
              Text(
                '${p.withoutGps} without GPS (kept as manual)',
                style: AppText.body,
              ),
            if (p.mergeable > 0)
              Padding(
                key: const Key('import-merge-dups'),
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.mergeable == 1
                            ? 'Add the duplicate\'s notes and photos to the '
                                  'matching activity here'
                            : 'Add the ${p.mergeable} duplicates\' notes and '
                                  'photos to the matching activities here',
                        style: AppText.caption,
                      ),
                    ),
                    Switch.adaptive(
                      value: merge,
                      onChanged: (v) => setState(() => merge = v),
                      activeThumbColor: AppColors.onLime,
                      activeTrackColor: AppColors.lime,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpace.sm),
            Text(
              'Records, trophies and stats are rebuilt afterwards.',
              style: AppText.caption,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('import-confirm'),
            onPressed: () =>
                Navigator.of(context).pop((mergeDuplicates: merge)),
            child: const Text('Import'),
          ),
        ],
      ),
    ),
  );
}

class _ProgressDialog extends StatelessWidget {
  const _ProgressDialog({required this.progress, required this.onCancel});

  final ValueNotifier<(int, int)> progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Importing'),
        content: ValueListenableBuilder<(int, int)>(
          valueListenable: progress,
          builder: (_, value, _) {
            final (done, total) = value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: total == 0 ? null : done / total,
                  color: AppColors.lime,
                  backgroundColor: AppColors.surfaceHigh,
                ),
                const SizedBox(height: AppSpace.sm),
                Text('$done of $total', style: AppText.caption),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            key: const Key('import-cancel'),
            onPressed: onCancel,
            child: const Text('Stop'),
          ),
        ],
      ),
    );
  }
}
