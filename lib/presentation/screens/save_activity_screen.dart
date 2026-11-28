import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/device/health_sync.dart';
import '../../domain/models/activity_photo.dart';
import '../../domain/models/activity_details.dart';
import '../../domain/models/activity_naming.dart';
import '../../domain/models/sport.dart';
import '../app_shell.dart';
import '../app_tabs.dart';
import '../widgets/photo_strip.dart';
import '../widgets/common.dart';
import '../widgets/rebuild_progress.dart';
import '../widgets/effort_picker.dart';
import '../widgets/sport_picker_sheet.dart';
import 'run_summary_screen.dart';

/// Shown after Finish (new recording) and from an activity's Edit action.
///
/// For a new recording nothing is stored until "Save activity": Back
/// resumes the run, and discarding needs an explicit confirm.
class SaveActivityScreen extends ConsumerStatefulWidget {
  const SaveActivityScreen.newRecording({super.key, this.onSaved})
    : activityId = null;

  const SaveActivityScreen.edit({super.key, required String this.activityId})
    : onSaved = null;

  /// Null for a new recording.
  final String? activityId;

  /// Called with the new activity id after saving a recording. Defaults to
  /// replacing this screen with the run summary.
  final void Function(String id)? onSaved;

  bool get isEdit => activityId != null;

  @override
  ConsumerState<SaveActivityScreen> createState() => _SaveActivityScreenState();
}

class _SaveActivityScreenState extends ConsumerState<SaveActivityScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _notes = TextEditingController();
  SportType _sport = SportType.run;
  ActivityTag? _tag;
  int? _effort;
  String? _gearId;
  double _hideStart = 0;
  double _hideEnd = 0;
  bool _loaded = false;
  bool _saving = false;
  bool _confirmDiscard = false;
  bool _leaving = false;

  // Photo changes apply on Save only, so backing out changes nothing.
  List<ActivityPhoto> _photos = const [];
  final Set<String> _removedPhotos = {};
  final List<String> _addedPhotos = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.activityId;
    if (id != null) {
      final d = await ref.read(activityRepositoryProvider).detailsFor(id);
      if (!mounted || d == null) return;
      _loadPhotos(id);
      setState(() {
        _title.text = d.name;
        _description.text = d.description ?? '';
        _notes.text = d.privateNotes ?? '';
        _sport = d.sport;
        _tag = d.tag;
        _effort = d.perceivedEffort;
        _gearId = d.gearId;
        _hideStart = d.hideStartMeters;
        _hideEnd = d.hideEndMeters;
        _loaded = true;
      });
    } else {
      final shoe = await ref.read(gearRepositoryProvider).defaultShoe();
      if (!mounted) return;
      setState(() {
        _sport = ref.read(runControllerProvider).sport;
        _gearId = shoe?.id;
        _loaded = true;
      });
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _clean(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  ActivityDetails get _details => ActivityDetails(
    name: _title.text.trim(),
    sport: _sport,
    description: _clean(_description),
    privateNotes: _clean(_notes),
    tag: _tag,
    perceivedEffort: _effort,
    gearId: _gearId,
    hideStartMeters: _hideStart,
    hideEndMeters: _hideEnd,
  );

  Future<void> _save() async {
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final id = widget.activityId;
    if (id != null) {
      final d = _details;
      await withRebuildProgress(
        context,
        (onProgress) => ref
            .read(recordsServiceProvider)
            .updateDetails(
              id,
              d.name.isEmpty
                  ? d.copyWith(
                      name: defaultActivityName(d.sport, DateTime.now()),
                    )
                  : d,
              customDistances:
                  ref.read(settingsProvider).valueOrNull?.customPrDistances ??
                  const [],
              onProgress: onProgress,
            ),
      );
      await _applyPhotos(id);
      ref.invalidate(activityProvider(id));
      _leaving = true;
      if (mounted) navigator.pop();
      return;
    }

    final weight = ref.read(profileProvider).valueOrNull?.weightKg;
    final savedId = await ref
        .read(runControllerProvider)
        .finish(details: _details, weightKg: weight);
    if (savedId != null) {
      await _applyPhotos(savedId);
      unawaited(fetchWeather(ref, savedId));
      if (ref.read(settingsProvider).valueOrNull?.healthConnectWrite ?? false) {
        unawaited(
          sendActivityToHealth(
            ref.read(healthSyncProvider),
            ref.read(activityRepositoryProvider),
            savedId,
          ),
        );
      }
    }
    if (!mounted) return;
    _leaving = true;
    if (savedId == null) {
      // Too little was recorded to keep (fewer than two GPS fixes).
      navigator.pop();
      ref.read(selectedTabProvider.notifier).state = AppTab.home;
      return;
    }
    final onSaved = widget.onSaved;
    if (onSaved != null) {
      onSaved(savedId);
    } else {
      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (_) => RunSummaryScreen(activityId: savedId),
        ),
      );
    }
  }

  /// Loads separately so photos never hold up editing the details.
  Future<void> _loadPhotos(String id) async {
    try {
      final photos = await ref.read(photoRepositoryProvider).photosFor(id);
      if (mounted) setState(() => _photos = photos);
    } catch (_) {
      // Unreadable photo store: edit without photos.
    }
  }

  Future<void> _applyPhotos(String activityId) async {
    final repo = ref.read(photoRepositoryProvider);
    for (final id in _removedPhotos) {
      await repo.delete(id);
    }
    await repo.addPhotos(activityId, _addedPhotos);
  }

  Future<void> _addPhotos() async {
    final source = await showPhotoSourceSheet(context);
    if (source == null) return;
    final paths = await ref.read(photoSourceProvider)(source);
    if (!mounted || paths.isEmpty) return;
    setState(() => _addedPhotos.addAll(paths));
  }

  Widget _photoRow() {
    final kept = [
      for (final p in _photos)
        if (!_removedPhotos.contains(p.id)) p,
    ];
    final thumbs = <Widget>[
      for (final (i, photo) in kept.indexed)
        PhotoThumb(
          key: Key('photo-thumb-$i'),
          path: photo.path,
          removeKey: Key('photo-remove-$i'),
          onRemove: () => setState(() => _removedPhotos.add(photo.id)),
        ),
      for (final (j, path) in _addedPhotos.indexed)
        PhotoThumb(
          key: Key('photo-thumb-${kept.length + j}'),
          path: path,
          removeKey: Key('photo-remove-${kept.length + j}'),
          onRemove: () => setState(() => _addedPhotos.removeAt(j)),
        ),
      AddPhotoTile(key: const Key('add-photos'), onTap: _addPhotos),
    ];
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: thumbs.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.sm),
        itemBuilder: (_, i) => thumbs[i],
      ),
    );
  }

  Future<void> _discard() async {
    final navigator = Navigator.of(context);
    await ref.read(runControllerProvider).discard();
    if (!mounted) return;
    _leaving = true;
    navigator.pop();
    ref.read(selectedTabProvider.notifier).state = AppTab.home;
  }

  void _backToRecording() {
    ref.read(runControllerProvider).resume();
    setState(() => _leaving = true);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final shoes = (ref.watch(shoesProvider).valueOrNull ?? const [])
        .where((s) => !s.isRetired || s.gear.id == _gearId)
        .toList();

    return PopScope(
      canPop: widget.isEdit || _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !widget.isEdit) _backToRecording();
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.bg,
          title: Text(widget.isEdit ? 'Edit activity' : 'Save activity'),
        ),
        body: !_loaded
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.lime),
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpace.lg),
                children: [
                  TextField(
                    key: const Key('title-field'),
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Title',
                      hintText: defaultActivityName(_sport, DateTime.now()),
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  TextField(
                    controller: _description,
                    maxLines: 3,
                    minLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'How did it go?',
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Text('PHOTOS', style: AppText.label),
                  const SizedBox(height: AppSpace.sm),
                  _photoRow(),
                  const SizedBox(height: AppSpace.lg),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.lg,
                      vertical: AppSpace.md,
                    ),
                    onTap: () async {
                      final s = await showSportPicker(
                        context,
                        selected: _sport,
                        gpsOnly: !widget.isEdit,
                      );
                      if (s != null) setState(() => _sport = s);
                    },
                    child: Row(
                      children: [
                        Icon(sportIcon(_sport), color: AppColors.lime),
                        const SizedBox(width: AppSpace.md),
                        Expanded(
                          child: Text(_sport.label, style: AppText.bodyStrong),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textTertiary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  Text('TYPE OF SESSION', style: AppText.label),
                  const SizedBox(height: AppSpace.sm),
                  Wrap(
                    spacing: AppSpace.sm,
                    runSpacing: AppSpace.sm,
                    children: [
                      for (final t in ActivityTag.values)
                        ChoiceChip(
                          label: Text(t.label),
                          selected: _tag == t,
                          showCheckmark: false,
                          selectedColor: AppColors.lime,
                          backgroundColor: AppColors.surfaceRaised,
                          side: const BorderSide(color: AppColors.hairline),
                          labelStyle: AppText.caption.copyWith(
                            color: _tag == t
                                ? AppColors.onLime
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _tag = _tag == t ? null : t),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),
                  EffortPicker(
                    value: _effort,
                    onChanged: (v) => setState(() => _effort = v),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  TextField(
                    key: const Key('notes-field'),
                    controller: _notes,
                    maxLines: 3,
                    minLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Private notes',
                      helperText: 'Only you can see these.',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  DropdownButtonFormField<String?>(
                    initialValue: _gearId,
                    decoration: const InputDecoration(labelText: 'Shoes'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('No shoe'),
                      ),
                      for (final s in shoes)
                        DropdownMenuItem<String?>(
                          value: s.gear.id,
                          child: Text(s.gear.name),
                        ),
                    ],
                    onChanged: (v) => setState(() => _gearId = v),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  Text('PRIVACY', style: AppText.label),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    'Hidden on share images, so your start and finish '
                    "(often home) aren't shown.",
                    style: AppText.caption,
                  ),
                  _HideSlider(
                    label: 'Hide the start of my route',
                    value: _hideStart,
                    onChanged: (v) => setState(() => _hideStart = v),
                  ),
                  _HideSlider(
                    label: 'Hide the end of my route',
                    value: _hideEnd,
                    onChanged: (v) => setState(() => _hideEnd = v),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  LimeButton(
                    key: const Key('save-button'),
                    label: widget.isEdit ? 'Save changes' : 'Save activity',
                    onPressed: _saving ? null : _save,
                  ),
                  if (!widget.isEdit) ...[
                    const SizedBox(height: AppSpace.md),
                    if (!_confirmDiscard)
                      GhostButton(
                        label: 'Discard activity',
                        icon: Icons.delete_outline_rounded,
                        color: AppColors.danger,
                        onPressed: () => setState(() => _confirmDiscard = true),
                      )
                    else
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Permanently discard this activity?',
                              style: AppText.bodyStrong,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'This recording will be deleted.',
                              style: AppText.caption,
                            ),
                            const SizedBox(height: AppSpace.md),
                            Row(
                              children: [
                                Expanded(
                                  child: GhostButton(
                                    label: 'Cancel',
                                    height: 44,
                                    onPressed: () =>
                                        setState(() => _confirmDiscard = false),
                                  ),
                                ),
                                const SizedBox(width: AppSpace.md),
                                Expanded(
                                  child: GhostButton(
                                    key: const Key('confirm-discard'),
                                    label: 'Discard',
                                    height: 44,
                                    color: AppColors.danger,
                                    onPressed: _discard,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: AppSpace.xxl),
                ],
              ),
      ),
    );
  }
}

class _HideSlider extends StatelessWidget {
  const _HideSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            Expanded(child: Text(label, style: AppText.body)),
            Text(
              value == 0 ? 'Off' : '${value.round()} m',
              style: AppText.bodyStrong.copyWith(color: AppColors.lime),
            ),
          ],
        ),
        Slider(
          value: value,
          min: 0,
          max: ActivityDetails.maxHideMeters,
          divisions: 20,
          activeColor: AppColors.lime,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Looks up the weather for a just-saved activity in the background.
/// Never throws; offline it's retried by the start-up sweep.
Future<void> fetchWeather(WidgetRef ref, String activityId) async {
  try {
    final repo = ref.read(weatherRepositoryProvider);
    if (await repo.fill(activityId) != null) {
      ref.invalidate(activityWeatherProvider(activityId));
    }
  } catch (_) {
    // The screen or database may be gone by now.
  }
}
