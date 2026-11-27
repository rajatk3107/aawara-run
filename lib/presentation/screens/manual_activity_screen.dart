import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/activity_details.dart';
import '../../domain/models/activity_naming.dart';
import '../../domain/models/distances.dart';
import '../../domain/models/sport.dart';
import '../widgets/common.dart';
import '../widgets/effort_picker.dart';
import '../widgets/sport_picker_sheet.dart';

/// Log an activity by hand: treadmill runs, gym sessions, yoga, a run
/// recorded on another device without GPS.
class ManualActivityScreen extends ConsumerStatefulWidget {
  const ManualActivityScreen({super.key});

  @override
  ConsumerState<ManualActivityScreen> createState() =>
      _ManualActivityScreenState();
}

class _ManualActivityScreenState extends ConsumerState<ManualActivityScreen> {
  final _title = TextEditingController();
  final _hours = TextEditingController();
  final _minutes = TextEditingController();
  final _seconds = TextEditingController();
  final _distance = TextEditingController();
  final _description = TextEditingController();
  final _notes = TextEditingController();

  SportType _sport = SportType.run;
  int? _effort;
  late DateTime _start = _defaultStart();
  String? _durationError;
  String? _distanceError;
  String? _startError;
  bool _saving = false;

  /// An hour ago, rounded down to five minutes.
  static DateTime _defaultStart() {
    final t = DateTime.now().subtract(const Duration(hours: 1));
    return DateTime(t.year, t.month, t.day, t.hour, t.minute - t.minute % 5);
  }

  @override
  void dispose() {
    for (final c in [
      _title, _hours, _minutes, _seconds, _distance, _description, _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int _int(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  Duration get _duration => Duration(
        hours: _int(_hours),
        minutes: _int(_minutes),
        seconds: _int(_seconds),
      );

  double _unitMeters(bool useMiles) => useMiles ? Distances.mile : 1000.0;

  /// Distance in metres, or null when the text isn't a number.
  double? _distanceMeters(bool useMiles) {
    final text = _distance.text.trim().replaceAll(',', '.');
    if (text.isEmpty) return 0;
    final v = double.tryParse(text);
    return v == null ? null : v * _unitMeters(useMiles);
  }

  String? _preview(bool useMiles) {
    final meters = _distanceMeters(useMiles) ?? 0;
    final secs = _duration.inSeconds;
    if (meters <= 0 || secs <= 0) return null;
    final paceSecPerKm = secs / (meters / 1000);
    if (_sport.showsSpeed) {
      final kmh = (meters / 1000) / (secs / 3600);
      final v = useMiles ? kmh / 1.609344 : kmh;
      return 'Speed ${v.toStringAsFixed(1)} ${useMiles ? 'mph' : 'km/h'}';
    }
    return 'Pace ${Fmt.pace(paceSecPerKm, useMiles: useMiles)} '
        '/${Fmt.unitLabelLower(useMiles: useMiles)}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(now.year - 20),
      lastDate: now,
    );
    if (d != null) {
      setState(() =>
          _start = DateTime(d.year, d.month, d.day, _start.hour, _start.minute));
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (t != null) {
      setState(() => _start =
          DateTime(_start.year, _start.month, _start.day, t.hour, t.minute));
    }
  }

  Future<void> _save(bool useMiles) async {
    final meters = _sport.recordsWithGps ? _distanceMeters(useMiles) : 0.0;
    setState(() {
      _durationError =
          _duration.inSeconds < 1 ? 'Enter a duration' : null;
      _distanceError = meters == null || meters < 0 || meters > 1000000
          ? 'Distance must be between 0 and 1000 km'
          : null;
      _startError =
          _start.isAfter(DateTime.now().add(const Duration(minutes: 5)))
              ? "Start time can't be in the future"
              : null;
    });
    if (_durationError != null || _distanceError != null || _startError != null) {
      return;
    }

    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    String? clean(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    await ref.read(activityRepositoryProvider).saveManual(
          details: ActivityDetails(
            name: _title.text.trim(),
            sport: _sport,
            description: clean(_description),
            privateNotes: clean(_notes),
            perceivedEffort: _effort,
          ),
          startedAt: _start,
          duration: _duration,
          distanceMeters: meters!,
          weightKg: ref.read(profileProvider).valueOrNull?.weightKg,
        );
    if (mounted) navigator.pop();
  }

  Widget _durationField(String label, TextEditingController c, String key) {
    return Expanded(
      child: TextField(
        key: Key(key),
        controller: c,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final preview = _preview(useMiles);
    final loc = MaterialLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Manual activity'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          AppCard(
            key: const Key('manual-sport'),
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg, vertical: AppSpace.md),
            onTap: () async {
              final s = await showSportPicker(context, selected: _sport);
              if (s != null) setState(() => _sport = s);
            },
            child: Row(children: [
              Icon(sportIcon(_sport), color: AppColors.lime),
              const SizedBox(width: AppSpace.md),
              Expanded(child: Text(_sport.label, style: AppText.bodyStrong)),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textTertiary),
            ]),
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            key: const Key('manual-title'),
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Title',
              hintText: defaultActivityName(_sport, _start),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(loc.formatMediumDate(_start)),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule_rounded, size: 18),
                label: Text(loc.formatTimeOfDay(TimeOfDay.fromDateTime(_start))),
              ),
            ),
          ]),
          if (_startError != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.xs),
              child: Text(_startError!,
                  style: AppText.caption.copyWith(color: AppColors.danger)),
            ),
          const SizedBox(height: AppSpace.lg),
          Text('DURATION', style: AppText.label),
          const SizedBox(height: AppSpace.sm),
          Row(children: [
            _durationField('Hours', _hours, 'hours-field'),
            const SizedBox(width: AppSpace.sm),
            _durationField('Minutes', _minutes, 'minutes-field'),
            const SizedBox(width: AppSpace.sm),
            _durationField('Seconds', _seconds, 'seconds-field'),
          ]),
          if (_durationError != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.xs),
              child: Text(_durationError!,
                  style: AppText.caption.copyWith(color: AppColors.danger)),
            ),
          if (_sport.recordsWithGps) ...[
            const SizedBox(height: AppSpace.lg),
            TextField(
              key: const Key('distance-field'),
              controller: _distance,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText:
                    'Distance (${Fmt.unitLabelLower(useMiles: useMiles)})',
                errorText: _distanceError,
              ),
            ),
          ],
          if (preview != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.sm),
              child: Text(preview,
                  key: const Key('pace-preview'),
                  style: AppText.bodyStrong.copyWith(color: AppColors.lime)),
            ),
          const SizedBox(height: AppSpace.lg),
          TextField(
            controller: _description,
            maxLines: 3,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'How did it go?'),
          ),
          const SizedBox(height: AppSpace.xl),
          EffortPicker(
            value: _effort,
            onChanged: (v) => setState(() => _effort = v),
          ),
          const SizedBox(height: AppSpace.xl),
          TextField(
            controller: _notes,
            maxLines: 3,
            minLines: 2,
            decoration: const InputDecoration(
              labelText: 'Private notes',
              helperText: 'Only you can see these.',
              prefixIcon: Icon(Icons.lock_outline_rounded),
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          LimeButton(
            key: const Key('save-manual'),
            label: 'Save activity',
            onPressed: _saving ? null : () => _save(useMiles),
          ),
          const SizedBox(height: AppSpace.xxl),
        ],
      ),
    );
  }
}
