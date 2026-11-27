import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/monthly_recap.dart';
import '../../domain/engines/progress_engine.dart';
import '../../domain/models/sport.dart';
import '../widgets/progress_chart.dart';
import 'share_card.dart' show shareCardSize;

/// "▲ 10.0 km vs October".
String recapComparison(RecapStats s, {bool useMiles = false}) {
  final prev = s.previous;
  if (prev == null) return '';
  final name = DateFormat('MMMM').format(prev.month);
  final delta = s.distanceMeters - prev.distanceMeters;
  if (delta.abs() < 1) return 'Same distance as $name';
  final arrow = delta > 0 ? '▲' : '▼';
  return '$arrow ${formatMetric(ProgressMetric.distance, delta.abs(), useMiles: useMiles)}'
      ' vs $name';
}

/// A full-frame 360×640 story summarising one month.
class RecapCard extends StatelessWidget {
  const RecapCard({
    super.key,
    required this.stats,
    this.athleteName,
    this.athletePhotoPath,
    this.showAthlete = true,
    this.compare = true,
    this.useMiles = false,
    this.sport,
  });

  final RecapStats stats;
  final String? athleteName;
  final String? athletePhotoPath;
  final bool showAthlete;
  final bool compare;
  final bool useMiles;

  /// When set, the card says which sport it covers.
  final SportType? sport;

  @override
  Widget build(BuildContext context) {
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    return SizedBox.fromSize(
      size: shareCardSize,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1B2210), AppColors.bg, AppColors.bg],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 34, 28, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'AAWARA RUN',
                        style: AppText.metric(
                          size: 15,
                          color: AppColors.lime,
                        ).copyWith(letterSpacing: 3.5),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    sport == null
                        ? 'MONTHLY RECAP'
                        : '${sport!.label.toUpperCase()} RECAP',
                    style: AppText.label.copyWith(letterSpacing: 2),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Text(
                DateFormat('MMMM y').format(stats.month).toUpperCase(),
                style: AppText.metric(size: 30),
              ),
              if (showAthlete && (athleteName ?? '').isNotEmpty) ...[
                const SizedBox(height: 10),
                _athlete(),
              ],
              const Spacer(),
              Text('DISTANCE', style: AppText.label.copyWith(letterSpacing: 2)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      Fmt.distance(stats.distanceMeters, useMiles: useMiles),
                      style: AppText.metric(size: 96),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      unit,
                      style: AppText.label.copyWith(
                        fontSize: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (compare && stats.previous != null)
                Text(
                  recapComparison(stats, useMiles: useMiles),
                  key: const Key('recap-vs'),
                  style: AppText.bodyStrong.copyWith(color: AppColors.lime),
                ),
              const SizedBox(height: 22),
              Row(
                children: [
                  _stat('Activities', '${stats.count}'),
                  _stat(
                    'Time',
                    hoursMinutes(stats.moving.inSeconds.toDouble()),
                  ),
                  _stat('Elevation', '${stats.elevationGain.round()} m'),
                ],
              ),
              const SizedBox(height: 24),
              _calendar(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${stats.activeDays} active '
                      '${stats.activeDays == 1 ? 'day' : 'days'}',
                      style: AppText.caption,
                    ),
                  ),
                  if (stats.longestMeters > 0)
                    Text(
                      'Longest ${Fmt.distance(stats.longestMeters, useMiles: useMiles, decimals: 1)} $unit',
                      style: AppText.caption,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _athlete() {
    final photo = athletePhotoPath;
    final hasPhoto = photo != null && File(photo).existsSync();
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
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
                  athleteName!.characters.first.toUpperCase(),
                  style: AppText.bodyStrong.copyWith(
                    color: AppColors.onLime,
                    fontSize: 12,
                  ),
                ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            athleteName!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodyStrong,
          ),
        ),
      ],
    );
  }

  Widget _stat(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppText.label.copyWith(fontSize: 9.5)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: AppText.metric(size: 26)),
        ),
      ],
    ),
  );

  /// One dot per day, Monday first; bigger dots for longer days.
  Widget _calendar() {
    final leading = stats.month.weekday - DateTime.monday;
    final days = stats.perDayMeters;
    final most = days.fold<double>(0, math.max);
    final cells = <double?>[for (var i = 0; i < leading; i++) null, ...days];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return Column(
      children: [
        Row(
          children: [
            for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: AppText.label.copyWith(
                      fontSize: 9,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var r = 0; r < cells.length ~/ 7; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: SizedBox(
                    height: 22,
                    child: Center(child: _dot(cells[r * 7 + c], most)),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _dot(double? meters, double most) {
    if (meters == null) return const SizedBox.shrink();
    if (meters <= 0) {
      return Container(
        width: 4,
        height: 4,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.chartTrack,
        ),
      );
    }
    final size = 8 + 12 * (most <= 0 ? 0.0 : meters / most);
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.lime,
      ),
    );
  }
}
