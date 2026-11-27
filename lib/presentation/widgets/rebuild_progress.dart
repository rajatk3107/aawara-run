import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Runs a records rebuild. If it takes longer than [delay], a dialog shows
/// how far it has got, so a long history never looks frozen; quick
/// rebuilds finish without any flash.
Future<T> withRebuildProgress<T>(
  BuildContext context,
  Future<T> Function(void Function(int done, int total) onProgress) task, {
  Duration delay = const Duration(milliseconds: 300),
}) async {
  final progress = ValueNotifier<(int, int)>((0, 0));
  final navigator = Navigator.of(context, rootNavigator: true);
  var finished = false;
  var shown = false;
  final timer = Timer(delay, () {
    if (finished || !context.mounted) return;
    shown = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Rebuilding records'),
          content: ValueListenableBuilder<(int, int)>(
            valueListenable: progress,
            builder: (_, p, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: p.$2 == 0 ? null : p.$1 / p.$2,
                  color: AppColors.lime,
                  backgroundColor: AppColors.chartTrack,
                ),
                const SizedBox(height: AppSpace.md),
                Text(
                  p.$2 == 0 ? 'Starting…' : '${p.$1} of ${p.$2} activities',
                  style: AppText.caption,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  });
  try {
    return await task((done, total) => progress.value = (done, total));
  } finally {
    finished = true;
    timer.cancel();
    if (shown) navigator.pop();
  }
}
