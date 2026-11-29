import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/exercise_log.dart';
import '../../domain/engines/muscle_map.dart';
import '../../domain/models/share_data.dart';
import '../widgets/sport_picker_sheet.dart';
import 'body_figure.dart';
import 'replay_frame_painter.dart';
import 'share_map.dart';
import 'share_route_painter.dart';
import 'share_template.dart';

/// Logical size of every card; exported at 3× (1080×1920).
const Size shareCardSize = Size(360, 640);

const _gold = Color(0xFFE7B84A);
const _white = Colors.white;
const _soft = Color(0xCCFFFFFF);

/// Text on transparent stickers needs a shadow to read over any photo.
const _shadow = [Shadow(color: Color(0x99000000), blurRadius: 10)];

TextStyle _big(double size, {Color color = _white}) =>
    AppText.metric(size: size, color: color).copyWith(shadows: _shadow);

TextStyle _small({
  double size = 11,
  Color color = _soft,
  double spacing = 1.4,
}) => AppText.label.copyWith(
  fontSize: size,
  color: color,
  letterSpacing: spacing,
  shadows: _shadow,
);

/// One metric: label, value and unit.
class _Stat {
  const _Stat(this.label, this.value, [this.unit]);
  final String label;
  final String value;
  final String? unit;
}

class _Stats {
  _Stats(this.d);
  final ShareData d;

  bool get hasDistance => d.distanceMeters >= 10;

  _Stat get distance => _Stat(
    'Distance',
    Fmt.distance(d.distanceMeters, useMiles: d.useMiles),
    Fmt.unitLabelLower(useMiles: d.useMiles),
  );

  _Stat get primary => d.sport.showsSpeed
      ? _Stat(
          'Speed',
          (d.useMiles ? d.avgSpeedKmh / 1.609344 : d.avgSpeedKmh)
              .toStringAsFixed(1),
          d.useMiles ? 'mph' : 'km/h',
        )
      : _Stat(
          'Pace',
          Fmt.pace(d.avgPaceSecondsPerKm, useMiles: d.useMiles),
          '/${Fmt.unitLabelLower(useMiles: d.useMiles)}',
        );

  _Stat get time => _Stat('Time', Fmt.duration(d.moving));
  _Stat get elevation => _Stat('Elevation', '${d.elevationGain.round()}', 'm');
  _Stat get calories => _Stat('Calories', '${d.calories}', 'kcal');

  _Stat? get _calories => d.calories > 0 ? calories : null;
  _Stat? get heart => (d.avgHeartRate ?? 0) > 0
      ? _Stat('Avg HR', '${d.avgHeartRate}', 'bpm')
      : null;
  _Stat? get volume {
    final kg = d.weightKg ?? 0;
    if (kg <= 0) return null;
    return d.useMiles
        ? _Stat('Volume', Fmt.thousands(kg * 2.20462), 'lb')
        : _Stat('Volume', Fmt.thousands(kg), 'kg');
  }

  _Stat? get sets => (d.sets ?? 0) > 0 ? _Stat('Sets', '${d.sets}') : null;
  _Stat? get reps => (d.reps ?? 0) > 0 ? _Stat('Reps', '${d.reps}') : null;

  /// The three headline numbers: distance, pace and time; for strength
  /// work time, volume and sets; otherwise time, heart rate, calories.
  List<_Stat> get line => d.hasStrength
      ? [time, ?volume, ?sets, ?reps].take(3).toList()
      : hasDistance
      ? [distance, primary, time]
      : [time, ?heart, ?_calories];

  /// Up to four numbers for grids.
  List<_Stat> get grid => d.hasStrength
      ? [time, ?volume, ?sets, ?reps]
      : hasDistance
      ? [distance, primary, time, d.elevationGain > 0 ? elevation : calories]
      : [time, ?heart, ?_calories];
}

/// A share card at 360×640. Wrap it in a [RepaintBoundary] to export it.
class ShareCard extends StatelessWidget {
  const ShareCard({
    super.key,
    required this.template,
    required this.data,
    this.showAthlete = true,
    this.showWeather = true,
    this.prLabel,
    this.mapBuilder,
    this.replayBuilder,
    this.replayProgress = 1,
  });

  final ShareTemplate template;
  final ShareData data;
  final bool showAthlete;

  /// Adds the start conditions beside the date, when known.
  final bool showWeather;

  /// Which PR the medal shows; defaults to the longest distance.
  final String? prLabel;

  /// The real map for map designs; without it they show the drawn grid.
  final Widget Function(MapLayout layout)? mapBuilder;

  /// The replay at a moment (with its map); without it a drawn frame.
  final Widget Function(double progress)? replayBuilder;

  /// Which moment of the replay a still shows (1 = the finish).
  final double replayProgress;

  @override
  Widget build(BuildContext context) {
    final s = _Stats(data);
    final child = switch (template) {
      ShareTemplate.prMedal => _prMedal(),
      ShareTemplate.muscles => _muscles(s),
      ShareTemplate.musclesOnly => _musclesOnly(),
      ShareTemplate.topExercise => _topExercise(),
      ShareTemplate.exerciseList => _exerciseList(s),
      ShareTemplate.sportBadge => _sportBadge(s),
      ShareTemplate.startTime => _startTime(),
      ShareTemplate.dayStamp => _dayStamp(),
      ShareTemplate.statsLine => _statsLine(s),
      ShareTemplate.statsGrid => _statsGrid(s),
      ShareTemplate.routeStats => _routeStats(s),
      ShareTemplate.routeBehind => _routeBehind(s),
      ShareTemplate.bigStack => _bigStack(s),
      ShareTemplate.dottedList => _dottedList(s),
      ShareTemplate.chips => _chips(s),
      ShareTemplate.sideways => _sideways(s),
      ShareTemplate.routeOnly => _routeOnly(),
      ShareTemplate.routeWordmark => _routeWordmark(),
      ShareTemplate.splits => _splits(),
      ShareTemplate.elevation => _elevation(s),
      ShareTemplate.ticket => _ticket(s),
      ShareTemplate.mapCard => _mapCard(s),
      ShareTemplate.mapFull => _mapFull(s),
      ShareTemplate.mapStory => _mapStory(s),
      ShareTemplate.story => _story(s),
      ShareTemplate.replay =>
        replayBuilder?.call(replayProgress) ??
            CustomPaint(
              size: shareCardSize,
              painter: ReplayFramePainter(data: data, progress: replayProgress),
            ),
    };
    return SizedBox.fromSize(
      size: shareCardSize,
      child: DefaultTextStyle(
        style: AppText.body.copyWith(color: _white),
        child: child,
      ),
    );
  }

  // ── shared pieces ─────────────────────────────────────────────────────

  Widget _brand({Color color = AppColors.lime}) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      'AAWARA RUN',
      style: _big(15, color: color).copyWith(letterSpacing: 3.5),
    ),
  );

  /// Brand on the left, [trailing] on the right; both shrink to fit.
  Widget _header(String trailing) => Row(
    children: [
      Flexible(child: _brand()),
      const SizedBox(width: 12),
      Flexible(
        child: Align(
          alignment: Alignment.centerRight,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(trailing, style: _small()),
          ),
        ),
      ),
    ],
  );

  Widget _athlete({double avatar = 22}) {
    final name = data.athleteName;
    if (!showAthlete || name == null || name.isEmpty) {
      return const SizedBox.shrink();
    }
    final photo = data.athletePhotoPath;
    final hasPhoto = photo != null && File(photo).existsSync();
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: avatar,
          height: avatar,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.lime,
            image: hasPhoto
                ? DecorationImage(
                    image: FileImage(File(photo)),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: hasPhoto
              ? null
              : Text(
                  name.characters.first.toUpperCase(),
                  style: AppText.bodyStrong.copyWith(
                    color: AppColors.onLime,
                    fontSize: avatar * 0.5,
                  ),
                ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodyStrong.copyWith(color: _white, shadows: _shadow),
          ),
        ),
      ],
    );
  }

  String get _date => DateFormat('d MMM y').format(data.startedAt);

  /// " · 24° · Clear" when weather is shown and known, else "".
  String get _weather {
    final w = data.weather;
    return showWeather && w != null
        ? ' · ${w.short(useMiles: data.useMiles)}'
        : '';
  }

  /// The date, with the weather when shown.
  String get _dateWeather => '$_date$_weather';

  Widget _metric(_Stat s, {double size = 40, bool center = true}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start,
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(s.label.toUpperCase(), style: _small()),
      ),
      const SizedBox(height: 2),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(s.value, style: _big(size)),
            if (s.unit != null) ...[
              const SizedBox(width: 3),
              Text(s.unit!, style: _small(size: size * 0.32)),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _row(List<_Stat> stats, {double size = 40}) => Row(
    children: [
      for (final st in stats) Expanded(child: _metric(st, size: size)),
    ],
  );

  Widget _route({double stroke = 4, Color color = AppColors.lime}) =>
      CustomPaint(
        size: Size.infinite,
        painter: ShareRoutePainter(
          data.route,
          strokeWidth: stroke,
          color: color,
        ),
      );

  Widget _map(ShareTemplate t) {
    final layout = t.mapLayout!;
    return mapBuilder?.call(layout) ??
        DrawnMap(route: data.route, layout: layout);
  }

  /// A dark fade behind text that sits on a map.
  Widget _scrim({required bool top, double height = 140, double alpha = 0.7}) =>
      IgnorePointer(
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: top ? Alignment.topCenter : Alignment.bottomCenter,
              end: top ? Alignment.bottomCenter : Alignment.topCenter,
              colors: [
                Colors.black.withValues(alpha: alpha),
                Colors.black.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      );

  String _withUnit(_Stat st) =>
      st.unit == null ? st.value : '${st.value} ${st.unit}';

  // ── templates ─────────────────────────────────────────────────────────

  Widget _statsLine(_Stats s) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _row(s.line, size: 44),
        const SizedBox(height: 18),
        _athlete(),
        const SizedBox(height: 10),
        _brand(),
      ],
    ),
  );

  Widget _statsGrid(_Stats s) {
    final g = s.grid;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            data.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.title.copyWith(color: _white, shadows: _shadow),
          ),
          const SizedBox(height: 4),
          Text(_dateWeather, style: _small()),
          const SizedBox(height: 28),
          for (var i = 0; i < g.length; i += 2) ...[
            Row(
              children: [
                Expanded(child: _metric(g[i], size: 52)),
                Expanded(
                  child: i + 1 < g.length
                      ? _metric(g[i + 1], size: 52)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            const SizedBox(height: 22),
          ],
          _athlete(),
          const SizedBox(height: 10),
          _brand(),
        ],
      ),
    );
  }

  Widget _routeStats(_Stats s) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
    child: Column(
      children: [
        Expanded(child: _route(stroke: 5)),
        const SizedBox(height: 24),
        _row(s.line, size: 40),
        const SizedBox(height: 16),
        _athlete(),
        const SizedBox(height: 10),
        _brand(),
      ],
    ),
  );

  Widget _routeOnly() => Padding(
    padding: const EdgeInsets.fromLTRB(24, 80, 24, 80),
    child: Column(
      children: [
        Expanded(child: _route(stroke: 6)),
        const SizedBox(height: 20),
        _brand(),
      ],
    ),
  );

  SharePr get _pr {
    final chosen = [
      for (final p in data.prs)
        if (p.label == prLabel) p,
    ];
    return chosen.isNotEmpty ? chosen.first : data.prs.last;
  }

  Widget _prMedal() {
    final pr = _pr;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.bg,
            border: Border.all(color: _gold, width: 8),
            boxShadow: const [
              BoxShadow(color: Color(0x66E7B84A), blurRadius: 30),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events_rounded, color: _gold, size: 34),
              FittedBox(
                child: Text(pr.label, style: _big(44, color: _gold)),
              ),
              Text(
                Fmt.duration(Duration(seconds: pr.seconds)),
                style: _big(40),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Text(
          'PERSONAL RECORD',
          style: _small(size: 14, color: _gold, spacing: 3),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            '${data.name} · $_date$_weather',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.body.copyWith(color: _white, shadows: _shadow),
          ),
        ),
        const SizedBox(height: 16),
        _athlete(),
        const SizedBox(height: 10),
        _brand(),
      ],
    );
  }

  Widget _splits() {
    const maxBars = 12;
    final splits = data.splits.take(maxBars).toList();
    final secs = [for (final d in splits) d.inSeconds];
    final fastest = secs.reduce((a, b) => a < b ? a : b);
    final slowest = secs.reduce((a, b) => a > b ? a : b);
    // Fastest is the longest bar; the slowest gets 45 % of the width, so
    // small differences in pace are still visible.
    double widthFor(int sec) => slowest == fastest
        ? 1.0
        : 1.0 - 0.55 * (sec - fastest) / (slowest - fastest);
    final unit = Fmt.unitLabel(useMiles: data.useMiles);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SPLITS', style: _small(size: 13, spacing: 3)),
          const SizedBox(height: 12),
          for (var i = 0; i < splits.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text('$unit ${i + 1}', style: _small(size: 10)),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final sec = secs[i];
                        final f = widthFor(sec);
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: c.maxWidth * f,
                            height: 20,
                            decoration: BoxDecoration(
                              color: sec == fastest
                                  ? AppColors.lime
                                  : const Color(0xB3FFFFFF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 52,
                    child: Text(
                      Fmt.duration(splits[i]),
                      textAlign: TextAlign.right,
                      style: _big(20),
                    ),
                  ),
                ],
              ),
            ),
          if (data.splits.length > maxBars)
            Text('+${data.splits.length - maxBars} more', style: _small()),
          const SizedBox(height: 18),
          Center(child: _athlete()),
          const SizedBox(height: 10),
          Center(child: _brand()),
        ],
      ),
    );
  }

  Widget _ticket(_Stats s) => Center(
    child: ClipPath(
      clipper: _TicketClipper(),
      child: Container(
        width: 300,
        color: AppColors.surfaceRaised,
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(data.sport.label.toUpperCase()),
            const SizedBox(height: 18),
            Text(
              data.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.title.copyWith(color: _white),
            ),
            const SizedBox(height: 4),
            Text(
              '$_date · ${DateFormat('HH:mm').format(data.startedAt)}$_weather',
              style: _small(),
            ),
            const SizedBox(height: 22),
            CustomPaint(
              size: const Size(double.infinity, 1),
              painter: _DashPainter(),
            ),
            const SizedBox(height: 22),
            for (final st in s.grid) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(st.label.toUpperCase(), style: _small()),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(st.value, style: _big(30)),
                    ),
                  ),
                  if (st.unit != null) ...[
                    const SizedBox(width: 3),
                    Text(st.unit!, style: _small(size: 10)),
                  ],
                ],
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            _athlete(avatar: 20),
          ],
        ),
      ),
    ),
  );

  Widget _chips(_Stats s) {
    final stats = s.grid;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < stats.length; i++)
          Align(
            alignment: Alignment(i.isEven ? -0.45 : 0.45, 0),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: i == 0 ? AppColors.lime : const Color(0xE60B0C0E),
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: AppColors.lime, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      stats[i].value,
                      style: AppText.metric(
                        size: 34,
                        color: i == 0 ? AppColors.onLime : _white,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      stats[i].unit ?? stats[i].label.toLowerCase(),
                      style: AppText.label.copyWith(
                        fontSize: 12,
                        color: i == 0 ? AppColors.onLime : _soft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        _athlete(),
        const SizedBox(height: 10),
        _brand(),
      ],
    );
  }

  Widget _mapCard(_Stats s) => Container(
    color: AppColors.bg,
    child: Stack(
      children: [
        Positioned.fill(child: _map(ShareTemplate.mapCard)),
        Positioned(top: 0, left: 0, right: 0, child: _scrim(top: true)),
        Positioned(left: 24, right: 24, top: 28, child: _header(_dateWeather)),
        Positioned(
          left: 16,
          right: 16,
          bottom: 24,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Column(
              children: [
                Text(
                  data.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyStrong.copyWith(color: _white),
                ),
                const SizedBox(height: 12),
                _row(s.line, size: 32),
                const SizedBox(height: 12),
                _athlete(avatar: 20),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _mapFull(_Stats s) => Container(
    color: AppColors.bg,
    child: Stack(
      children: [
        Positioned.fill(child: _map(ShareTemplate.mapFull)),
        Positioned(top: 0, left: 0, right: 0, child: _scrim(top: true)),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _scrim(top: false, height: 240, alpha: 0.88),
        ),
        Positioned(left: 22, right: 22, top: 26, child: _header(_dateWeather)),
        Positioned(
          left: 22,
          right: 22,
          bottom: 26,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.title.copyWith(
                  color: _white,
                  fontSize: 22,
                  shadows: _shadow,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final st in s.line)
                    Expanded(child: _metric(st, size: 30, center: false)),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: _athlete(avatar: 20),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _mapStory(_Stats s) {
    final layout = ShareTemplate.mapStory.mapLayout!;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF26311A), AppColors.bg, Color(0xFF0E1008)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _StripesPainter())),
          Positioned(
            top: 36,
            left: 24,
            right: 24,
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox.fromSize(
                    size: layout.size,
                    child: Stack(
                      children: [
                        _map(ShareTemplate.mapStory),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: _scrim(top: false, height: 120, alpha: 0.85),
                        ),
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 14,
                          child: _row(s.line, size: 26),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  data.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.title.copyWith(
                    color: _white,
                    fontSize: 24,
                    shadows: _shadow,
                  ),
                ),
                const SizedBox(height: 4),
                Text(_dateWeather, style: _small()),
                const SizedBox(height: 12),
                _athlete(),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 34,
            child: Center(child: _brand()),
          ),
        ],
      ),
    );
  }

  Widget _routeBehind(_Stats s) => Stack(
    children: [
      Positioned.fill(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(36, 110, 36, 110),
          child: _route(stroke: 7),
        ),
      ),
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final st in s.line) ...[
              _metric(st, size: 46),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 4),
            _brand(color: _white),
          ],
        ),
      ),
    ],
  );

  Widget _bigStack(_Stats s) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final st in s.line) ...[
          _metric(st, size: 64),
          const SizedBox(height: 16),
        ],
        _athlete(),
        const SizedBox(height: 10),
        _brand(),
      ],
    ),
  );

  Widget _dottedList(_Stats s) {
    final rows = [
      ...s.grid,
      if (s.hasDistance &&
          !data.hasStrength &&
          data.elevationGain > 0 &&
          data.calories > 0)
        s.calories,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 34),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Align(alignment: Alignment.centerLeft, child: _brand()),
          const SizedBox(height: 14),
          for (final st in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    st.label,
                    style: _small(size: 13, color: _white, spacing: 0.6),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: CustomPaint(
                        size: const Size(double.infinity, 2),
                        painter: _DotLeaderPainter(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(_withUnit(st), style: _big(22)),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          _athlete(),
        ],
      ),
    );
  }

  Widget _sideways(_Stats s) => Row(
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 120, 10, 120),
          child: _route(stroke: 5),
        ),
      ),
      SizedBox(
        width: 96,
        child: RotatedBox(
          quarterTurns: 3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 56),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final st in s.grid)
                  Flexible(child: _metric(st, size: 30, center: false)),
                Flexible(child: _brand()),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _routeWordmark() => Padding(
    padding: const EdgeInsets.fromLTRB(26, 96, 26, 70),
    child: Column(
      children: [
        Expanded(child: _route(stroke: 6)),
        const SizedBox(height: 22),
        Text(
          data.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.title.copyWith(color: _white, shadows: _shadow),
        ),
        const SizedBox(height: 4),
        Text(_dateWeather, style: _small()),
        const SizedBox(height: 12),
        _brand(),
      ],
    ),
  );

  Widget _elevation(_Stats s) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 26),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _metric(
          _Stat('Elevation gain', '${data.elevationGain.round()}', 'm'),
          size: 64,
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 150,
          width: double.infinity,
          child: CustomPaint(painter: _ProfilePainter(data.elevations)),
        ),
        const SizedBox(height: 18),
        _row([if (s.hasDistance) s.distance, s.time], size: 32),
        const SizedBox(height: 14),
        _athlete(),
        const SizedBox(height: 10),
        _brand(),
      ],
    ),
  );

  Widget _story(_Stats s) => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1B2210), AppColors.bg],
      ),
    ),
    padding: const EdgeInsets.fromLTRB(28, 36, 28, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(_dateWeather),
        const SizedBox(height: 14),
        _athlete(),
        const Spacer(),
        Text(
          data.sport.label.toUpperCase(),
          style: _small(size: 13, color: AppColors.lime, spacing: 3),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(s.line.first.value, style: _big(110)),
              if (s.line.first.unit != null) ...[
                const SizedBox(width: 6),
                Text(s.line.first.unit!, style: _small(size: 22)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final st in s.grid.skip(1))
              Expanded(child: _metric(st, size: 28, center: false)),
          ],
        ),
        if (data.route.length >= 2) ...[
          const SizedBox(height: 18),
          SizedBox(height: 130, child: _route(stroke: 3.5)),
        ],
        // Left empty for a link sticker added in the story editor.
        const SizedBox(height: 150),
      ],
    ),
  );

  // ── strength and no-route designs ─────────────────────────────────────

  Map<Muscle, double> get _worked => MuscleMap.of(data.exercises);

  /// The worked muscles by name, most worked first.
  String get _muscleNames {
    final worked = _worked.entries.where((e) => e.value >= 0.5).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return worked.take(4).map((e) => _muscleLabel(e.key)).join(' · ');
  }

  static String _muscleLabel(Muscle m) => switch (m) {
    Muscle.upperBack => 'Back',
    Muscle.lowerBack => 'Lower back',
    Muscle.abs => 'Abs',
    _ => '${m.name[0].toUpperCase()}${m.name.substring(1)}',
  };

  Widget _sportIcon(double size, {Color color = AppColors.lime}) =>
      Icon(sportIcon(data.sport), size: size, color: color, shadows: _shadow);

  Widget _figures(double height) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      BodyFigure(muscles: _worked, height: height),
      BodyFigure(muscles: _worked, back: true, height: height),
    ],
  );

  Widget _muscles(_Stats s) => Center(
    child: Container(
      width: 316,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: const Color(0xE60B0C0E),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Flexible(child: _brand()),
              const Spacer(),
              _sportIcon(22),
            ],
          ),
          const SizedBox(height: 16),
          _row(s.line, size: 30),
          const SizedBox(height: 18),
          _figures(236),
          const SizedBox(height: 12),
          Text(
            _muscleNames,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _small(size: 11, color: AppColors.lime),
          ),
          const SizedBox(height: 10),
          _athlete(avatar: 20),
        ],
      ),
    ),
  );

  Widget _musclesOnly() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _figures(290),
      ),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Text(
          _muscleNames.toUpperCase(),
          textAlign: TextAlign.center,
          maxLines: 2,
          style: _small(size: 13, color: _white, spacing: 2),
        ),
      ),
      const SizedBox(height: 12),
      _brand(),
    ],
  );

  Widget _topExercise() {
    final top = ExerciseLog.top(data.exercises)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(child: _brand()),
              const SizedBox(width: 10),
              _sportIcon(26),
            ],
          ),
          const SizedBox(height: 18),
          Text('TOP EXERCISE', style: _small(size: 11, spacing: 2)),
          const SizedBox(height: 4),
          Text(
            top.name,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppText.title.copyWith(
              color: _white,
              fontSize: 28,
              height: 1.1,
              shadows: _shadow,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(top.summary, style: _big(34, color: AppColors.lime)),
          ),
          const SizedBox(height: 18),
          _athlete(),
        ],
      ),
    );
  }

  Widget _exerciseList(_Stats s) {
    const maxRows = 7;
    final shown = data.exercises.take(maxRows).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(child: _brand()),
              const Spacer(),
              _sportIcon(22),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            data.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.title.copyWith(color: _white, shadows: _shadow),
          ),
          Text(_dateWeather, style: _small()),
          const SizedBox(height: 16),
          for (final e in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      e.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyStrong.copyWith(
                        color: _white,
                        fontSize: 13.5,
                        shadows: _shadow,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    e.summary,
                    style: _small(
                      size: 11,
                      color: AppColors.lime,
                      spacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          if (data.exercises.length > maxRows)
            Text('+${data.exercises.length - maxRows} more', style: _small()),
          const SizedBox(height: 14),
          _row(s.line, size: 28),
          const SizedBox(height: 14),
          Center(child: _athlete()),
        ],
      ),
    );
  }

  Widget _sportBadge(_Stats s) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _sportIcon(150),
      const SizedBox(height: 10),
      _brand(),
      const SizedBox(height: 18),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: _row(s.line, size: 30),
      ),
      const SizedBox(height: 14),
      _athlete(),
    ],
  );

  Widget _startTime() {
    final t = data.startedAt;
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final clock =
        '${hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('START TIME', style: _small(size: 12, spacing: 2.4)),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 6, 26, 6),
              decoration: BoxDecoration(
                color: const Color(0x590B0C0E),
                borderRadius: BorderRadius.circular(60),
                border: Border.all(color: _white, width: 2.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _sportIcon(34),
                  const SizedBox(width: 12),
                  Text(
                    clock,
                    style: _big(64).copyWith(fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 22),
                    child: Text(
                      t.hour < 12 ? 'am' : 'pm',
                      style: _small(size: 15, color: _white, spacing: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _brand(color: _white),
      ],
    );
  }

  Widget _dayStamp() => Center(
    child: SizedBox(
      width: 190,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            decoration: BoxDecoration(
              color: const Color(0x590B0C0E),
              border: Border.all(color: _white, width: 1.6),
            ),
            child: Column(
              children: [
                _brand(color: _white),
                const SizedBox(height: 14),
                _sportIcon(54),
                const SizedBox(height: 12),
                Text(
                  DateFormat('EEEE').format(data.startedAt),
                  style: AppText.title.copyWith(
                    color: _white,
                    fontSize: 24,
                    shadows: _shadow,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('d MMM').format(data.startedAt).toUpperCase(),
                  style: _small(size: 11, spacing: 2),
                ),
              ],
            ),
          ),
          CustomPaint(
            size: const Size(double.infinity, 8),
            painter: _ZigzagPainter(),
          ),
        ],
      ),
    ),
  );
}

class _TicketClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)),
      );
    final y = size.height * 0.36;
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: 14))
      ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: 14));
    return Path.combine(PathOperation.difference, body, notches);
  }

  @override
  bool shouldReclip(_TicketClipper old) => false;
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.textTertiary
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, 0), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

/// Dots between a label and its value.
class _DotLeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xCCFFFFFF);
    for (var x = 1.5; x < size.width; x += 6) {
      canvas.drawCircle(Offset(x, size.height / 2), 1.1, p);
    }
  }

  @override
  bool shouldRepaint(_DotLeaderPainter old) => false;
}

/// An elevation profile: filled area with a lime edge.
class _ProfilePainter extends CustomPainter {
  _ProfilePainter(this.values);
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    var lo = values.first, hi = values.first;
    for (final v in values) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    final span = (hi - lo) < 5 ? 5.0 : hi - lo;
    Offset at(int i) => Offset(
      size.width * i / (values.length - 1),
      size.height - 6 - (values[i] - lo) / span * (size.height - 16),
    );
    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.lime.withValues(alpha: 0.45),
            AppColors.lime.withValues(alpha: 0.02),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.lime,
    );
  }

  @override
  bool shouldRepaint(_ProfilePainter old) => old.values != values;
}

/// Faint diagonal lime stripes for the map story backdrop.
class _StripesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.lime.withValues(alpha: 0.07)
      ..strokeWidth = 26;
    for (var x = -size.height; x < size.width; x += 90) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
  }

  @override
  bool shouldRepaint(_StripesPainter old) => false;
}

/// A torn-paper edge under the day stamp.
class _ZigzagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const step = 10.0;
    final path = Path()..moveTo(0, 0);
    var x = 0.0;
    var down = true;
    while (x < size.width) {
      x = (x + step / 2).clamp(0, size.width);
      path.lineTo(x, down ? size.height : 0);
      down = !down;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(_ZigzagPainter old) => false;
}
