import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/backup/backup_service.dart';
import 'rebuild_progress.dart';

final _date = DateFormat('d MMM y');

/// "Last backup: 27 Nov 2026" or "Never backed up".
String lastBackupLabel(DateTime? at) =>
    at == null ? 'Never backed up' : 'Last backup: ${_date.format(at)}';

/// Builds the backup and asks Android where to save it.
Future<void> runBackup(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final service = ref.read(backupServiceProvider);
  try {
    final zip = await _whileBusy(context, 'Preparing backup…', service.create);
    final saved = await ref
        .read(documentPickerProvider)
        .saveAs(zip.path, name: p.basename(zip.path));
    if (!saved) return;
    await service.markBackedUp(ref.read(clockProvider)());
    ref.invalidate(lastBackupProvider);
    messenger.showSnackBar(const SnackBar(content: Text('Backup saved')));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text("Couldn't back up: $e")));
  }
}

/// Picks a backup, confirms, and replaces everything with it.
Future<void> runRestore(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) =>
      messenger.showSnackBar(SnackBar(content: Text(text)));

  final recording =
      ref.exists(runControllerProvider) &&
      ref.read(runControllerProvider).isRecording;
  final session = await ref
      .read(activityRepositoryProvider)
      .loadActiveSession();
  if (recording || session != null) {
    say('Finish or discard your recording first');
    return;
  }

  final service = ref.read(backupServiceProvider);
  try {
    final path = await ref.read(documentPickerProvider).open();
    if (path == null || !context.mounted) return;
    final file = File(path);
    final info = await service.inspect(file);
    if (!context.mounted) return;
    final ok = await _confirm(context, info);
    if (ok != true || !context.mounted) return;

    await _whileBusy(context, 'Restoring…', () => service.restore(file));
    reloadAllData(ref);
    if (!context.mounted) return;
    final custom = (await ref.read(settingsProvider.future)).customPrDistances;
    if (context.mounted) {
      await withRebuildProgress(
        context,
        (onProgress) => ref
            .read(recordsServiceProvider)
            .ensureConsistent(customDistances: custom, onProgress: onProgress),
      );
    }
    final n = info.activityCount;
    say('Restored $n ${n == 1 ? 'activity' : 'activities'}');
  } on BackupFormatException catch (e) {
    say(e.message);
  } catch (e) {
    say("Couldn't restore: $e");
  }
}

Future<bool?> _confirm(BuildContext context, BackupInfo info) {
  final n = info.activityCount;
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Restore backup?'),
      content: Text(
        'From ${_date.format(info.createdAt)} · $n '
        '${n == 1 ? 'activity' : 'activities'}. This replaces all '
        'activities, records, shoes, goals and settings on this phone.',
        style: AppText.body,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('restore-confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Restore'),
        ),
      ],
    ),
  );
}

/// Runs [task] behind a modal spinner that can't be dismissed.
Future<T> _whileBusy<T>(
  BuildContext context,
  String label,
  Future<T> Function() task,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: AppColors.surface,
        content: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.lime,
              ),
            ),
            const SizedBox(width: AppSpace.lg),
            Flexible(child: Text(label, style: AppText.body)),
          ],
        ),
      ),
    ),
  );
  try {
    return await task();
  } finally {
    navigator.pop();
  }
}
