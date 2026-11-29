// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, ActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Run'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _movingMsMeta = const VerificationMeta(
    'movingMs',
  );
  @override
  late final GeneratedColumn<int> movingMs = GeneratedColumn<int>(
    'moving_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _elevationGainMeta = const VerificationMeta(
    'elevationGain',
  );
  @override
  late final GeneratedColumn<double> elevationGain = GeneratedColumn<double>(
    'elevation_gain',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _avgPaceSecondsPerKmMeta =
      const VerificationMeta('avgPaceSecondsPerKm');
  @override
  late final GeneratedColumn<double> avgPaceSecondsPerKm =
      GeneratedColumn<double>(
        'avg_pace_seconds_per_km',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _bestPaceSecondsPerKmMeta =
      const VerificationMeta('bestPaceSecondsPerKm');
  @override
  late final GeneratedColumn<double> bestPaceSecondsPerKm =
      GeneratedColumn<double>(
        'best_pace_seconds_per_km',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _avgSpeedKmhMeta = const VerificationMeta(
    'avgSpeedKmh',
  );
  @override
  late final GeneratedColumn<double> avgSpeedKmh = GeneratedColumn<double>(
    'avg_speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _caloriesMeta = const VerificationMeta(
    'calories',
  );
  @override
  late final GeneratedColumn<int> calories = GeneratedColumn<int>(
    'calories',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _loopCountMeta = const VerificationMeta(
    'loopCount',
  );
  @override
  late final GeneratedColumn<int> loopCount = GeneratedColumn<int>(
    'loop_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _milestoneCountMeta = const VerificationMeta(
    'milestoneCount',
  );
  @override
  late final GeneratedColumn<int> milestoneCount = GeneratedColumn<int>(
    'milestone_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _newPrCountMeta = const VerificationMeta(
    'newPrCount',
  );
  @override
  late final GeneratedColumn<int> newPrCount = GeneratedColumn<int>(
    'new_pr_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pointCountMeta = const VerificationMeta(
    'pointCount',
  );
  @override
  late final GeneratedColumn<int> pointCount = GeneratedColumn<int>(
    'point_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _avgAccuracyMeta = const VerificationMeta(
    'avgAccuracy',
  );
  @override
  late final GeneratedColumn<double> avgAccuracy = GeneratedColumn<double>(
    'avg_accuracy',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _maxElevationMeta = const VerificationMeta(
    'maxElevation',
  );
  @override
  late final GeneratedColumn<double> maxElevation = GeneratedColumn<double>(
    'max_elevation',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _minElevationMeta = const VerificationMeta(
    'minElevation',
  );
  @override
  late final GeneratedColumn<double> minElevation = GeneratedColumn<double>(
    'min_elevation',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _maxSpeedKmhMeta = const VerificationMeta(
    'maxSpeedKmh',
  );
  @override
  late final GeneratedColumn<double> maxSpeedKmh = GeneratedColumn<double>(
    'max_speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fastestSplitSecondsPerKmMeta =
      const VerificationMeta('fastestSplitSecondsPerKm');
  @override
  late final GeneratedColumn<double> fastestSplitSecondsPerKm =
      GeneratedColumn<double>(
        'fastest_split_seconds_per_km',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('completed'),
  );
  static const VerificationMeta _boundsJsonMeta = const VerificationMeta(
    'boundsJson',
  );
  @override
  late final GeneratedColumn<String> boundsJson = GeneratedColumn<String>(
    'bounds_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sportTypeMeta = const VerificationMeta(
    'sportType',
  );
  @override
  late final GeneratedColumn<String> sportType = GeneratedColumn<String>(
    'sport_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('run'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _privateNotesMeta = const VerificationMeta(
    'privateNotes',
  );
  @override
  late final GeneratedColumn<String> privateNotes = GeneratedColumn<String>(
    'private_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _perceivedEffortMeta = const VerificationMeta(
    'perceivedEffort',
  );
  @override
  late final GeneratedColumn<int> perceivedEffort = GeneratedColumn<int>(
    'perceived_effort',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gearIdMeta = const VerificationMeta('gearId');
  @override
  late final GeneratedColumn<String> gearId = GeneratedColumn<String>(
    'gear_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isManualMeta = const VerificationMeta(
    'isManual',
  );
  @override
  late final GeneratedColumn<bool> isManual = GeneratedColumn<bool>(
    'is_manual',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_manual" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hideStartMetersMeta = const VerificationMeta(
    'hideStartMeters',
  );
  @override
  late final GeneratedColumn<double> hideStartMeters = GeneratedColumn<double>(
    'hide_start_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hideEndMetersMeta = const VerificationMeta(
    'hideEndMeters',
  );
  @override
  late final GeneratedColumn<double> hideEndMeters = GeneratedColumn<double>(
    'hide_end_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('recorded'),
  );
  static const VerificationMeta _externalIdMeta = const VerificationMeta(
    'externalId',
  );
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avgHeartRateMeta = const VerificationMeta(
    'avgHeartRate',
  );
  @override
  late final GeneratedColumn<int> avgHeartRate = GeneratedColumn<int>(
    'avg_heart_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxHeartRateMeta = const VerificationMeta(
    'maxHeartRate',
  );
  @override
  late final GeneratedColumn<int> maxHeartRate = GeneratedColumn<int>(
    'max_heart_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalWeightKgMeta = const VerificationMeta(
    'totalWeightKg',
  );
  @override
  late final GeneratedColumn<double> totalWeightKg = GeneratedColumn<double>(
    'total_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalSetsMeta = const VerificationMeta(
    'totalSets',
  );
  @override
  late final GeneratedColumn<int> totalSets = GeneratedColumn<int>(
    'total_sets',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalRepsMeta = const VerificationMeta(
    'totalReps',
  );
  @override
  late final GeneratedColumn<int> totalReps = GeneratedColumn<int>(
    'total_reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    startedAt,
    endedAt,
    distanceMeters,
    elapsedMs,
    movingMs,
    elevationGain,
    avgPaceSecondsPerKm,
    bestPaceSecondsPerKm,
    avgSpeedKmh,
    calories,
    loopCount,
    milestoneCount,
    newPrCount,
    pointCount,
    avgAccuracy,
    maxElevation,
    minElevation,
    maxSpeedKmh,
    fastestSplitSecondsPerKm,
    status,
    boundsJson,
    sportType,
    description,
    privateNotes,
    tag,
    perceivedEffort,
    gearId,
    isManual,
    hideStartMeters,
    hideEndMeters,
    source,
    externalId,
    avgHeartRate,
    maxHeartRate,
    totalWeightKg,
    totalSets,
    totalReps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    }
    if (data.containsKey('moving_ms')) {
      context.handle(
        _movingMsMeta,
        movingMs.isAcceptableOrUnknown(data['moving_ms']!, _movingMsMeta),
      );
    }
    if (data.containsKey('elevation_gain')) {
      context.handle(
        _elevationGainMeta,
        elevationGain.isAcceptableOrUnknown(
          data['elevation_gain']!,
          _elevationGainMeta,
        ),
      );
    }
    if (data.containsKey('avg_pace_seconds_per_km')) {
      context.handle(
        _avgPaceSecondsPerKmMeta,
        avgPaceSecondsPerKm.isAcceptableOrUnknown(
          data['avg_pace_seconds_per_km']!,
          _avgPaceSecondsPerKmMeta,
        ),
      );
    }
    if (data.containsKey('best_pace_seconds_per_km')) {
      context.handle(
        _bestPaceSecondsPerKmMeta,
        bestPaceSecondsPerKm.isAcceptableOrUnknown(
          data['best_pace_seconds_per_km']!,
          _bestPaceSecondsPerKmMeta,
        ),
      );
    }
    if (data.containsKey('avg_speed_kmh')) {
      context.handle(
        _avgSpeedKmhMeta,
        avgSpeedKmh.isAcceptableOrUnknown(
          data['avg_speed_kmh']!,
          _avgSpeedKmhMeta,
        ),
      );
    }
    if (data.containsKey('calories')) {
      context.handle(
        _caloriesMeta,
        calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta),
      );
    }
    if (data.containsKey('loop_count')) {
      context.handle(
        _loopCountMeta,
        loopCount.isAcceptableOrUnknown(data['loop_count']!, _loopCountMeta),
      );
    }
    if (data.containsKey('milestone_count')) {
      context.handle(
        _milestoneCountMeta,
        milestoneCount.isAcceptableOrUnknown(
          data['milestone_count']!,
          _milestoneCountMeta,
        ),
      );
    }
    if (data.containsKey('new_pr_count')) {
      context.handle(
        _newPrCountMeta,
        newPrCount.isAcceptableOrUnknown(
          data['new_pr_count']!,
          _newPrCountMeta,
        ),
      );
    }
    if (data.containsKey('point_count')) {
      context.handle(
        _pointCountMeta,
        pointCount.isAcceptableOrUnknown(data['point_count']!, _pointCountMeta),
      );
    }
    if (data.containsKey('avg_accuracy')) {
      context.handle(
        _avgAccuracyMeta,
        avgAccuracy.isAcceptableOrUnknown(
          data['avg_accuracy']!,
          _avgAccuracyMeta,
        ),
      );
    }
    if (data.containsKey('max_elevation')) {
      context.handle(
        _maxElevationMeta,
        maxElevation.isAcceptableOrUnknown(
          data['max_elevation']!,
          _maxElevationMeta,
        ),
      );
    }
    if (data.containsKey('min_elevation')) {
      context.handle(
        _minElevationMeta,
        minElevation.isAcceptableOrUnknown(
          data['min_elevation']!,
          _minElevationMeta,
        ),
      );
    }
    if (data.containsKey('max_speed_kmh')) {
      context.handle(
        _maxSpeedKmhMeta,
        maxSpeedKmh.isAcceptableOrUnknown(
          data['max_speed_kmh']!,
          _maxSpeedKmhMeta,
        ),
      );
    }
    if (data.containsKey('fastest_split_seconds_per_km')) {
      context.handle(
        _fastestSplitSecondsPerKmMeta,
        fastestSplitSecondsPerKm.isAcceptableOrUnknown(
          data['fastest_split_seconds_per_km']!,
          _fastestSplitSecondsPerKmMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('bounds_json')) {
      context.handle(
        _boundsJsonMeta,
        boundsJson.isAcceptableOrUnknown(data['bounds_json']!, _boundsJsonMeta),
      );
    }
    if (data.containsKey('sport_type')) {
      context.handle(
        _sportTypeMeta,
        sportType.isAcceptableOrUnknown(data['sport_type']!, _sportTypeMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('private_notes')) {
      context.handle(
        _privateNotesMeta,
        privateNotes.isAcceptableOrUnknown(
          data['private_notes']!,
          _privateNotesMeta,
        ),
      );
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    }
    if (data.containsKey('perceived_effort')) {
      context.handle(
        _perceivedEffortMeta,
        perceivedEffort.isAcceptableOrUnknown(
          data['perceived_effort']!,
          _perceivedEffortMeta,
        ),
      );
    }
    if (data.containsKey('gear_id')) {
      context.handle(
        _gearIdMeta,
        gearId.isAcceptableOrUnknown(data['gear_id']!, _gearIdMeta),
      );
    }
    if (data.containsKey('is_manual')) {
      context.handle(
        _isManualMeta,
        isManual.isAcceptableOrUnknown(data['is_manual']!, _isManualMeta),
      );
    }
    if (data.containsKey('hide_start_meters')) {
      context.handle(
        _hideStartMetersMeta,
        hideStartMeters.isAcceptableOrUnknown(
          data['hide_start_meters']!,
          _hideStartMetersMeta,
        ),
      );
    }
    if (data.containsKey('hide_end_meters')) {
      context.handle(
        _hideEndMetersMeta,
        hideEndMeters.isAcceptableOrUnknown(
          data['hide_end_meters']!,
          _hideEndMetersMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('external_id')) {
      context.handle(
        _externalIdMeta,
        externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta),
      );
    }
    if (data.containsKey('avg_heart_rate')) {
      context.handle(
        _avgHeartRateMeta,
        avgHeartRate.isAcceptableOrUnknown(
          data['avg_heart_rate']!,
          _avgHeartRateMeta,
        ),
      );
    }
    if (data.containsKey('max_heart_rate')) {
      context.handle(
        _maxHeartRateMeta,
        maxHeartRate.isAcceptableOrUnknown(
          data['max_heart_rate']!,
          _maxHeartRateMeta,
        ),
      );
    }
    if (data.containsKey('total_weight_kg')) {
      context.handle(
        _totalWeightKgMeta,
        totalWeightKg.isAcceptableOrUnknown(
          data['total_weight_kg']!,
          _totalWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('total_sets')) {
      context.handle(
        _totalSetsMeta,
        totalSets.isAcceptableOrUnknown(data['total_sets']!, _totalSetsMeta),
      );
    }
    if (data.containsKey('total_reps')) {
      context.handle(
        _totalRepsMeta,
        totalReps.isAcceptableOrUnknown(data['total_reps']!, _totalRepsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      )!,
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      )!,
      movingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moving_ms'],
      )!,
      elevationGain: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_gain'],
      )!,
      avgPaceSecondsPerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_pace_seconds_per_km'],
      )!,
      bestPaceSecondsPerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}best_pace_seconds_per_km'],
      )!,
      avgSpeedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_speed_kmh'],
      )!,
      calories: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calories'],
      )!,
      loopCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loop_count'],
      )!,
      milestoneCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}milestone_count'],
      )!,
      newPrCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_pr_count'],
      )!,
      pointCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}point_count'],
      )!,
      avgAccuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_accuracy'],
      )!,
      maxElevation: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_elevation'],
      )!,
      minElevation: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_elevation'],
      )!,
      maxSpeedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_speed_kmh'],
      )!,
      fastestSplitSecondsPerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fastest_split_seconds_per_km'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      boundsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bounds_json'],
      ),
      sportType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sport_type'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      privateNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}private_notes'],
      ),
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      ),
      perceivedEffort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}perceived_effort'],
      ),
      gearId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gear_id'],
      ),
      isManual: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_manual'],
      )!,
      hideStartMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hide_start_meters'],
      )!,
      hideEndMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hide_end_meters'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      externalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_id'],
      ),
      avgHeartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avg_heart_rate'],
      ),
      maxHeartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_heart_rate'],
      ),
      totalWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_weight_kg'],
      ),
      totalSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_sets'],
      ),
      totalReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_reps'],
      ),
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class ActivityRow extends DataClass implements Insertable<ActivityRow> {
  final String id;
  final String name;
  final DateTime startedAt;
  final DateTime? endedAt;

  /// Total distance in metres.
  final double distanceMeters;

  /// Wall-clock duration including pauses, in milliseconds.
  final int elapsedMs;

  /// Duration excluding pauses, in milliseconds.
  final int movingMs;
  final double elevationGain;
  final double avgPaceSecondsPerKm;
  final double bestPaceSecondsPerKm;
  final double avgSpeedKmh;
  final int calories;
  final int loopCount;
  final int milestoneCount;
  final int newPrCount;
  final int pointCount;
  final double avgAccuracy;

  /// Highest and lowest recorded altitude, in metres.
  final double maxElevation;
  final double minElevation;

  /// Peak instantaneous speed, in km/h.
  final double maxSpeedKmh;

  /// Fastest complete split, in seconds per kilometre.
  final double fastestSplitSecondsPerKm;

  /// `completed`, `active`, or `recovered`.
  final String status;

  /// JSON-encoded summary of the route bounds for fast list rendering.
  final String? boundsJson;

  /// `SportType.id`, e.g. `run`, `trail_run`, `ride`.
  final String sportType;
  final String? description;

  /// Visible only to the owner; never rendered on share cards.
  final String? privateNotes;

  /// `ActivityTag.id`, e.g. `race`, `long_run`.
  final String? tag;

  /// Perceived effort, 1 (very easy) … 10 (max).
  final int? perceivedEffort;

  /// Shoe (gear) used. Cleared when the shoe is deleted.
  final String? gearId;

  /// Entered by hand rather than recorded with GPS.
  final bool isManual;

  /// Metres trimmed from the start/end of the route on share images.
  final double hideStartMeters;
  final double hideEndMeters;

  /// Where the activity came from: 'recorded' (this app) or 'imported'.
  final String source;

  /// The id in the file or archive it was imported from, e.g.
  /// `strava:1234`, so importing again skips it.
  final String? externalId;

  /// Average and highest heart rate (v8); null without heart rate.
  final int? avgHeartRate;
  final int? maxHeartRate;

  /// Strength totals (v11), e.g. from a Hevy workout synced to Strava;
  /// null when not a strength session or not reported.
  final double? totalWeightKg;
  final int? totalSets;
  final int? totalReps;
  const ActivityRow({
    required this.id,
    required this.name,
    required this.startedAt,
    this.endedAt,
    required this.distanceMeters,
    required this.elapsedMs,
    required this.movingMs,
    required this.elevationGain,
    required this.avgPaceSecondsPerKm,
    required this.bestPaceSecondsPerKm,
    required this.avgSpeedKmh,
    required this.calories,
    required this.loopCount,
    required this.milestoneCount,
    required this.newPrCount,
    required this.pointCount,
    required this.avgAccuracy,
    required this.maxElevation,
    required this.minElevation,
    required this.maxSpeedKmh,
    required this.fastestSplitSecondsPerKm,
    required this.status,
    this.boundsJson,
    required this.sportType,
    this.description,
    this.privateNotes,
    this.tag,
    this.perceivedEffort,
    this.gearId,
    required this.isManual,
    required this.hideStartMeters,
    required this.hideEndMeters,
    required this.source,
    this.externalId,
    this.avgHeartRate,
    this.maxHeartRate,
    this.totalWeightKg,
    this.totalSets,
    this.totalReps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['distance_meters'] = Variable<double>(distanceMeters);
    map['elapsed_ms'] = Variable<int>(elapsedMs);
    map['moving_ms'] = Variable<int>(movingMs);
    map['elevation_gain'] = Variable<double>(elevationGain);
    map['avg_pace_seconds_per_km'] = Variable<double>(avgPaceSecondsPerKm);
    map['best_pace_seconds_per_km'] = Variable<double>(bestPaceSecondsPerKm);
    map['avg_speed_kmh'] = Variable<double>(avgSpeedKmh);
    map['calories'] = Variable<int>(calories);
    map['loop_count'] = Variable<int>(loopCount);
    map['milestone_count'] = Variable<int>(milestoneCount);
    map['new_pr_count'] = Variable<int>(newPrCount);
    map['point_count'] = Variable<int>(pointCount);
    map['avg_accuracy'] = Variable<double>(avgAccuracy);
    map['max_elevation'] = Variable<double>(maxElevation);
    map['min_elevation'] = Variable<double>(minElevation);
    map['max_speed_kmh'] = Variable<double>(maxSpeedKmh);
    map['fastest_split_seconds_per_km'] = Variable<double>(
      fastestSplitSecondsPerKm,
    );
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || boundsJson != null) {
      map['bounds_json'] = Variable<String>(boundsJson);
    }
    map['sport_type'] = Variable<String>(sportType);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || privateNotes != null) {
      map['private_notes'] = Variable<String>(privateNotes);
    }
    if (!nullToAbsent || tag != null) {
      map['tag'] = Variable<String>(tag);
    }
    if (!nullToAbsent || perceivedEffort != null) {
      map['perceived_effort'] = Variable<int>(perceivedEffort);
    }
    if (!nullToAbsent || gearId != null) {
      map['gear_id'] = Variable<String>(gearId);
    }
    map['is_manual'] = Variable<bool>(isManual);
    map['hide_start_meters'] = Variable<double>(hideStartMeters);
    map['hide_end_meters'] = Variable<double>(hideEndMeters);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || externalId != null) {
      map['external_id'] = Variable<String>(externalId);
    }
    if (!nullToAbsent || avgHeartRate != null) {
      map['avg_heart_rate'] = Variable<int>(avgHeartRate);
    }
    if (!nullToAbsent || maxHeartRate != null) {
      map['max_heart_rate'] = Variable<int>(maxHeartRate);
    }
    if (!nullToAbsent || totalWeightKg != null) {
      map['total_weight_kg'] = Variable<double>(totalWeightKg);
    }
    if (!nullToAbsent || totalSets != null) {
      map['total_sets'] = Variable<int>(totalSets);
    }
    if (!nullToAbsent || totalReps != null) {
      map['total_reps'] = Variable<int>(totalReps);
    }
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      name: Value(name),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      distanceMeters: Value(distanceMeters),
      elapsedMs: Value(elapsedMs),
      movingMs: Value(movingMs),
      elevationGain: Value(elevationGain),
      avgPaceSecondsPerKm: Value(avgPaceSecondsPerKm),
      bestPaceSecondsPerKm: Value(bestPaceSecondsPerKm),
      avgSpeedKmh: Value(avgSpeedKmh),
      calories: Value(calories),
      loopCount: Value(loopCount),
      milestoneCount: Value(milestoneCount),
      newPrCount: Value(newPrCount),
      pointCount: Value(pointCount),
      avgAccuracy: Value(avgAccuracy),
      maxElevation: Value(maxElevation),
      minElevation: Value(minElevation),
      maxSpeedKmh: Value(maxSpeedKmh),
      fastestSplitSecondsPerKm: Value(fastestSplitSecondsPerKm),
      status: Value(status),
      boundsJson: boundsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(boundsJson),
      sportType: Value(sportType),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      privateNotes: privateNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(privateNotes),
      tag: tag == null && nullToAbsent ? const Value.absent() : Value(tag),
      perceivedEffort: perceivedEffort == null && nullToAbsent
          ? const Value.absent()
          : Value(perceivedEffort),
      gearId: gearId == null && nullToAbsent
          ? const Value.absent()
          : Value(gearId),
      isManual: Value(isManual),
      hideStartMeters: Value(hideStartMeters),
      hideEndMeters: Value(hideEndMeters),
      source: Value(source),
      externalId: externalId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalId),
      avgHeartRate: avgHeartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(avgHeartRate),
      maxHeartRate: maxHeartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(maxHeartRate),
      totalWeightKg: totalWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(totalWeightKg),
      totalSets: totalSets == null && nullToAbsent
          ? const Value.absent()
          : Value(totalSets),
      totalReps: totalReps == null && nullToAbsent
          ? const Value.absent()
          : Value(totalReps),
    );
  }

  factory ActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      distanceMeters: serializer.fromJson<double>(json['distanceMeters']),
      elapsedMs: serializer.fromJson<int>(json['elapsedMs']),
      movingMs: serializer.fromJson<int>(json['movingMs']),
      elevationGain: serializer.fromJson<double>(json['elevationGain']),
      avgPaceSecondsPerKm: serializer.fromJson<double>(
        json['avgPaceSecondsPerKm'],
      ),
      bestPaceSecondsPerKm: serializer.fromJson<double>(
        json['bestPaceSecondsPerKm'],
      ),
      avgSpeedKmh: serializer.fromJson<double>(json['avgSpeedKmh']),
      calories: serializer.fromJson<int>(json['calories']),
      loopCount: serializer.fromJson<int>(json['loopCount']),
      milestoneCount: serializer.fromJson<int>(json['milestoneCount']),
      newPrCount: serializer.fromJson<int>(json['newPrCount']),
      pointCount: serializer.fromJson<int>(json['pointCount']),
      avgAccuracy: serializer.fromJson<double>(json['avgAccuracy']),
      maxElevation: serializer.fromJson<double>(json['maxElevation']),
      minElevation: serializer.fromJson<double>(json['minElevation']),
      maxSpeedKmh: serializer.fromJson<double>(json['maxSpeedKmh']),
      fastestSplitSecondsPerKm: serializer.fromJson<double>(
        json['fastestSplitSecondsPerKm'],
      ),
      status: serializer.fromJson<String>(json['status']),
      boundsJson: serializer.fromJson<String?>(json['boundsJson']),
      sportType: serializer.fromJson<String>(json['sportType']),
      description: serializer.fromJson<String?>(json['description']),
      privateNotes: serializer.fromJson<String?>(json['privateNotes']),
      tag: serializer.fromJson<String?>(json['tag']),
      perceivedEffort: serializer.fromJson<int?>(json['perceivedEffort']),
      gearId: serializer.fromJson<String?>(json['gearId']),
      isManual: serializer.fromJson<bool>(json['isManual']),
      hideStartMeters: serializer.fromJson<double>(json['hideStartMeters']),
      hideEndMeters: serializer.fromJson<double>(json['hideEndMeters']),
      source: serializer.fromJson<String>(json['source']),
      externalId: serializer.fromJson<String?>(json['externalId']),
      avgHeartRate: serializer.fromJson<int?>(json['avgHeartRate']),
      maxHeartRate: serializer.fromJson<int?>(json['maxHeartRate']),
      totalWeightKg: serializer.fromJson<double?>(json['totalWeightKg']),
      totalSets: serializer.fromJson<int?>(json['totalSets']),
      totalReps: serializer.fromJson<int?>(json['totalReps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'distanceMeters': serializer.toJson<double>(distanceMeters),
      'elapsedMs': serializer.toJson<int>(elapsedMs),
      'movingMs': serializer.toJson<int>(movingMs),
      'elevationGain': serializer.toJson<double>(elevationGain),
      'avgPaceSecondsPerKm': serializer.toJson<double>(avgPaceSecondsPerKm),
      'bestPaceSecondsPerKm': serializer.toJson<double>(bestPaceSecondsPerKm),
      'avgSpeedKmh': serializer.toJson<double>(avgSpeedKmh),
      'calories': serializer.toJson<int>(calories),
      'loopCount': serializer.toJson<int>(loopCount),
      'milestoneCount': serializer.toJson<int>(milestoneCount),
      'newPrCount': serializer.toJson<int>(newPrCount),
      'pointCount': serializer.toJson<int>(pointCount),
      'avgAccuracy': serializer.toJson<double>(avgAccuracy),
      'maxElevation': serializer.toJson<double>(maxElevation),
      'minElevation': serializer.toJson<double>(minElevation),
      'maxSpeedKmh': serializer.toJson<double>(maxSpeedKmh),
      'fastestSplitSecondsPerKm': serializer.toJson<double>(
        fastestSplitSecondsPerKm,
      ),
      'status': serializer.toJson<String>(status),
      'boundsJson': serializer.toJson<String?>(boundsJson),
      'sportType': serializer.toJson<String>(sportType),
      'description': serializer.toJson<String?>(description),
      'privateNotes': serializer.toJson<String?>(privateNotes),
      'tag': serializer.toJson<String?>(tag),
      'perceivedEffort': serializer.toJson<int?>(perceivedEffort),
      'gearId': serializer.toJson<String?>(gearId),
      'isManual': serializer.toJson<bool>(isManual),
      'hideStartMeters': serializer.toJson<double>(hideStartMeters),
      'hideEndMeters': serializer.toJson<double>(hideEndMeters),
      'source': serializer.toJson<String>(source),
      'externalId': serializer.toJson<String?>(externalId),
      'avgHeartRate': serializer.toJson<int?>(avgHeartRate),
      'maxHeartRate': serializer.toJson<int?>(maxHeartRate),
      'totalWeightKg': serializer.toJson<double?>(totalWeightKg),
      'totalSets': serializer.toJson<int?>(totalSets),
      'totalReps': serializer.toJson<int?>(totalReps),
    };
  }

  ActivityRow copyWith({
    String? id,
    String? name,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    double? distanceMeters,
    int? elapsedMs,
    int? movingMs,
    double? elevationGain,
    double? avgPaceSecondsPerKm,
    double? bestPaceSecondsPerKm,
    double? avgSpeedKmh,
    int? calories,
    int? loopCount,
    int? milestoneCount,
    int? newPrCount,
    int? pointCount,
    double? avgAccuracy,
    double? maxElevation,
    double? minElevation,
    double? maxSpeedKmh,
    double? fastestSplitSecondsPerKm,
    String? status,
    Value<String?> boundsJson = const Value.absent(),
    String? sportType,
    Value<String?> description = const Value.absent(),
    Value<String?> privateNotes = const Value.absent(),
    Value<String?> tag = const Value.absent(),
    Value<int?> perceivedEffort = const Value.absent(),
    Value<String?> gearId = const Value.absent(),
    bool? isManual,
    double? hideStartMeters,
    double? hideEndMeters,
    String? source,
    Value<String?> externalId = const Value.absent(),
    Value<int?> avgHeartRate = const Value.absent(),
    Value<int?> maxHeartRate = const Value.absent(),
    Value<double?> totalWeightKg = const Value.absent(),
    Value<int?> totalSets = const Value.absent(),
    Value<int?> totalReps = const Value.absent(),
  }) => ActivityRow(
    id: id ?? this.id,
    name: name ?? this.name,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    distanceMeters: distanceMeters ?? this.distanceMeters,
    elapsedMs: elapsedMs ?? this.elapsedMs,
    movingMs: movingMs ?? this.movingMs,
    elevationGain: elevationGain ?? this.elevationGain,
    avgPaceSecondsPerKm: avgPaceSecondsPerKm ?? this.avgPaceSecondsPerKm,
    bestPaceSecondsPerKm: bestPaceSecondsPerKm ?? this.bestPaceSecondsPerKm,
    avgSpeedKmh: avgSpeedKmh ?? this.avgSpeedKmh,
    calories: calories ?? this.calories,
    loopCount: loopCount ?? this.loopCount,
    milestoneCount: milestoneCount ?? this.milestoneCount,
    newPrCount: newPrCount ?? this.newPrCount,
    pointCount: pointCount ?? this.pointCount,
    avgAccuracy: avgAccuracy ?? this.avgAccuracy,
    maxElevation: maxElevation ?? this.maxElevation,
    minElevation: minElevation ?? this.minElevation,
    maxSpeedKmh: maxSpeedKmh ?? this.maxSpeedKmh,
    fastestSplitSecondsPerKm:
        fastestSplitSecondsPerKm ?? this.fastestSplitSecondsPerKm,
    status: status ?? this.status,
    boundsJson: boundsJson.present ? boundsJson.value : this.boundsJson,
    sportType: sportType ?? this.sportType,
    description: description.present ? description.value : this.description,
    privateNotes: privateNotes.present ? privateNotes.value : this.privateNotes,
    tag: tag.present ? tag.value : this.tag,
    perceivedEffort: perceivedEffort.present
        ? perceivedEffort.value
        : this.perceivedEffort,
    gearId: gearId.present ? gearId.value : this.gearId,
    isManual: isManual ?? this.isManual,
    hideStartMeters: hideStartMeters ?? this.hideStartMeters,
    hideEndMeters: hideEndMeters ?? this.hideEndMeters,
    source: source ?? this.source,
    externalId: externalId.present ? externalId.value : this.externalId,
    avgHeartRate: avgHeartRate.present ? avgHeartRate.value : this.avgHeartRate,
    maxHeartRate: maxHeartRate.present ? maxHeartRate.value : this.maxHeartRate,
    totalWeightKg: totalWeightKg.present
        ? totalWeightKg.value
        : this.totalWeightKg,
    totalSets: totalSets.present ? totalSets.value : this.totalSets,
    totalReps: totalReps.present ? totalReps.value : this.totalReps,
  );
  ActivityRow copyWithCompanion(ActivitiesCompanion data) {
    return ActivityRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      movingMs: data.movingMs.present ? data.movingMs.value : this.movingMs,
      elevationGain: data.elevationGain.present
          ? data.elevationGain.value
          : this.elevationGain,
      avgPaceSecondsPerKm: data.avgPaceSecondsPerKm.present
          ? data.avgPaceSecondsPerKm.value
          : this.avgPaceSecondsPerKm,
      bestPaceSecondsPerKm: data.bestPaceSecondsPerKm.present
          ? data.bestPaceSecondsPerKm.value
          : this.bestPaceSecondsPerKm,
      avgSpeedKmh: data.avgSpeedKmh.present
          ? data.avgSpeedKmh.value
          : this.avgSpeedKmh,
      calories: data.calories.present ? data.calories.value : this.calories,
      loopCount: data.loopCount.present ? data.loopCount.value : this.loopCount,
      milestoneCount: data.milestoneCount.present
          ? data.milestoneCount.value
          : this.milestoneCount,
      newPrCount: data.newPrCount.present
          ? data.newPrCount.value
          : this.newPrCount,
      pointCount: data.pointCount.present
          ? data.pointCount.value
          : this.pointCount,
      avgAccuracy: data.avgAccuracy.present
          ? data.avgAccuracy.value
          : this.avgAccuracy,
      maxElevation: data.maxElevation.present
          ? data.maxElevation.value
          : this.maxElevation,
      minElevation: data.minElevation.present
          ? data.minElevation.value
          : this.minElevation,
      maxSpeedKmh: data.maxSpeedKmh.present
          ? data.maxSpeedKmh.value
          : this.maxSpeedKmh,
      fastestSplitSecondsPerKm: data.fastestSplitSecondsPerKm.present
          ? data.fastestSplitSecondsPerKm.value
          : this.fastestSplitSecondsPerKm,
      status: data.status.present ? data.status.value : this.status,
      boundsJson: data.boundsJson.present
          ? data.boundsJson.value
          : this.boundsJson,
      sportType: data.sportType.present ? data.sportType.value : this.sportType,
      description: data.description.present
          ? data.description.value
          : this.description,
      privateNotes: data.privateNotes.present
          ? data.privateNotes.value
          : this.privateNotes,
      tag: data.tag.present ? data.tag.value : this.tag,
      perceivedEffort: data.perceivedEffort.present
          ? data.perceivedEffort.value
          : this.perceivedEffort,
      gearId: data.gearId.present ? data.gearId.value : this.gearId,
      isManual: data.isManual.present ? data.isManual.value : this.isManual,
      hideStartMeters: data.hideStartMeters.present
          ? data.hideStartMeters.value
          : this.hideStartMeters,
      hideEndMeters: data.hideEndMeters.present
          ? data.hideEndMeters.value
          : this.hideEndMeters,
      source: data.source.present ? data.source.value : this.source,
      externalId: data.externalId.present
          ? data.externalId.value
          : this.externalId,
      avgHeartRate: data.avgHeartRate.present
          ? data.avgHeartRate.value
          : this.avgHeartRate,
      maxHeartRate: data.maxHeartRate.present
          ? data.maxHeartRate.value
          : this.maxHeartRate,
      totalWeightKg: data.totalWeightKg.present
          ? data.totalWeightKg.value
          : this.totalWeightKg,
      totalSets: data.totalSets.present ? data.totalSets.value : this.totalSets,
      totalReps: data.totalReps.present ? data.totalReps.value : this.totalReps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('movingMs: $movingMs, ')
          ..write('elevationGain: $elevationGain, ')
          ..write('avgPaceSecondsPerKm: $avgPaceSecondsPerKm, ')
          ..write('bestPaceSecondsPerKm: $bestPaceSecondsPerKm, ')
          ..write('avgSpeedKmh: $avgSpeedKmh, ')
          ..write('calories: $calories, ')
          ..write('loopCount: $loopCount, ')
          ..write('milestoneCount: $milestoneCount, ')
          ..write('newPrCount: $newPrCount, ')
          ..write('pointCount: $pointCount, ')
          ..write('avgAccuracy: $avgAccuracy, ')
          ..write('maxElevation: $maxElevation, ')
          ..write('minElevation: $minElevation, ')
          ..write('maxSpeedKmh: $maxSpeedKmh, ')
          ..write('fastestSplitSecondsPerKm: $fastestSplitSecondsPerKm, ')
          ..write('status: $status, ')
          ..write('boundsJson: $boundsJson, ')
          ..write('sportType: $sportType, ')
          ..write('description: $description, ')
          ..write('privateNotes: $privateNotes, ')
          ..write('tag: $tag, ')
          ..write('perceivedEffort: $perceivedEffort, ')
          ..write('gearId: $gearId, ')
          ..write('isManual: $isManual, ')
          ..write('hideStartMeters: $hideStartMeters, ')
          ..write('hideEndMeters: $hideEndMeters, ')
          ..write('source: $source, ')
          ..write('externalId: $externalId, ')
          ..write('avgHeartRate: $avgHeartRate, ')
          ..write('maxHeartRate: $maxHeartRate, ')
          ..write('totalWeightKg: $totalWeightKg, ')
          ..write('totalSets: $totalSets, ')
          ..write('totalReps: $totalReps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    startedAt,
    endedAt,
    distanceMeters,
    elapsedMs,
    movingMs,
    elevationGain,
    avgPaceSecondsPerKm,
    bestPaceSecondsPerKm,
    avgSpeedKmh,
    calories,
    loopCount,
    milestoneCount,
    newPrCount,
    pointCount,
    avgAccuracy,
    maxElevation,
    minElevation,
    maxSpeedKmh,
    fastestSplitSecondsPerKm,
    status,
    boundsJson,
    sportType,
    description,
    privateNotes,
    tag,
    perceivedEffort,
    gearId,
    isManual,
    hideStartMeters,
    hideEndMeters,
    source,
    externalId,
    avgHeartRate,
    maxHeartRate,
    totalWeightKg,
    totalSets,
    totalReps,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.distanceMeters == this.distanceMeters &&
          other.elapsedMs == this.elapsedMs &&
          other.movingMs == this.movingMs &&
          other.elevationGain == this.elevationGain &&
          other.avgPaceSecondsPerKm == this.avgPaceSecondsPerKm &&
          other.bestPaceSecondsPerKm == this.bestPaceSecondsPerKm &&
          other.avgSpeedKmh == this.avgSpeedKmh &&
          other.calories == this.calories &&
          other.loopCount == this.loopCount &&
          other.milestoneCount == this.milestoneCount &&
          other.newPrCount == this.newPrCount &&
          other.pointCount == this.pointCount &&
          other.avgAccuracy == this.avgAccuracy &&
          other.maxElevation == this.maxElevation &&
          other.minElevation == this.minElevation &&
          other.maxSpeedKmh == this.maxSpeedKmh &&
          other.fastestSplitSecondsPerKm == this.fastestSplitSecondsPerKm &&
          other.status == this.status &&
          other.boundsJson == this.boundsJson &&
          other.sportType == this.sportType &&
          other.description == this.description &&
          other.privateNotes == this.privateNotes &&
          other.tag == this.tag &&
          other.perceivedEffort == this.perceivedEffort &&
          other.gearId == this.gearId &&
          other.isManual == this.isManual &&
          other.hideStartMeters == this.hideStartMeters &&
          other.hideEndMeters == this.hideEndMeters &&
          other.source == this.source &&
          other.externalId == this.externalId &&
          other.avgHeartRate == this.avgHeartRate &&
          other.maxHeartRate == this.maxHeartRate &&
          other.totalWeightKg == this.totalWeightKg &&
          other.totalSets == this.totalSets &&
          other.totalReps == this.totalReps);
}

class ActivitiesCompanion extends UpdateCompanion<ActivityRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<double> distanceMeters;
  final Value<int> elapsedMs;
  final Value<int> movingMs;
  final Value<double> elevationGain;
  final Value<double> avgPaceSecondsPerKm;
  final Value<double> bestPaceSecondsPerKm;
  final Value<double> avgSpeedKmh;
  final Value<int> calories;
  final Value<int> loopCount;
  final Value<int> milestoneCount;
  final Value<int> newPrCount;
  final Value<int> pointCount;
  final Value<double> avgAccuracy;
  final Value<double> maxElevation;
  final Value<double> minElevation;
  final Value<double> maxSpeedKmh;
  final Value<double> fastestSplitSecondsPerKm;
  final Value<String> status;
  final Value<String?> boundsJson;
  final Value<String> sportType;
  final Value<String?> description;
  final Value<String?> privateNotes;
  final Value<String?> tag;
  final Value<int?> perceivedEffort;
  final Value<String?> gearId;
  final Value<bool> isManual;
  final Value<double> hideStartMeters;
  final Value<double> hideEndMeters;
  final Value<String> source;
  final Value<String?> externalId;
  final Value<int?> avgHeartRate;
  final Value<int?> maxHeartRate;
  final Value<double?> totalWeightKg;
  final Value<int?> totalSets;
  final Value<int?> totalReps;
  final Value<int> rowid;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.movingMs = const Value.absent(),
    this.elevationGain = const Value.absent(),
    this.avgPaceSecondsPerKm = const Value.absent(),
    this.bestPaceSecondsPerKm = const Value.absent(),
    this.avgSpeedKmh = const Value.absent(),
    this.calories = const Value.absent(),
    this.loopCount = const Value.absent(),
    this.milestoneCount = const Value.absent(),
    this.newPrCount = const Value.absent(),
    this.pointCount = const Value.absent(),
    this.avgAccuracy = const Value.absent(),
    this.maxElevation = const Value.absent(),
    this.minElevation = const Value.absent(),
    this.maxSpeedKmh = const Value.absent(),
    this.fastestSplitSecondsPerKm = const Value.absent(),
    this.status = const Value.absent(),
    this.boundsJson = const Value.absent(),
    this.sportType = const Value.absent(),
    this.description = const Value.absent(),
    this.privateNotes = const Value.absent(),
    this.tag = const Value.absent(),
    this.perceivedEffort = const Value.absent(),
    this.gearId = const Value.absent(),
    this.isManual = const Value.absent(),
    this.hideStartMeters = const Value.absent(),
    this.hideEndMeters = const Value.absent(),
    this.source = const Value.absent(),
    this.externalId = const Value.absent(),
    this.avgHeartRate = const Value.absent(),
    this.maxHeartRate = const Value.absent(),
    this.totalWeightKg = const Value.absent(),
    this.totalSets = const Value.absent(),
    this.totalReps = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    required String id,
    this.name = const Value.absent(),
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.movingMs = const Value.absent(),
    this.elevationGain = const Value.absent(),
    this.avgPaceSecondsPerKm = const Value.absent(),
    this.bestPaceSecondsPerKm = const Value.absent(),
    this.avgSpeedKmh = const Value.absent(),
    this.calories = const Value.absent(),
    this.loopCount = const Value.absent(),
    this.milestoneCount = const Value.absent(),
    this.newPrCount = const Value.absent(),
    this.pointCount = const Value.absent(),
    this.avgAccuracy = const Value.absent(),
    this.maxElevation = const Value.absent(),
    this.minElevation = const Value.absent(),
    this.maxSpeedKmh = const Value.absent(),
    this.fastestSplitSecondsPerKm = const Value.absent(),
    this.status = const Value.absent(),
    this.boundsJson = const Value.absent(),
    this.sportType = const Value.absent(),
    this.description = const Value.absent(),
    this.privateNotes = const Value.absent(),
    this.tag = const Value.absent(),
    this.perceivedEffort = const Value.absent(),
    this.gearId = const Value.absent(),
    this.isManual = const Value.absent(),
    this.hideStartMeters = const Value.absent(),
    this.hideEndMeters = const Value.absent(),
    this.source = const Value.absent(),
    this.externalId = const Value.absent(),
    this.avgHeartRate = const Value.absent(),
    this.maxHeartRate = const Value.absent(),
    this.totalWeightKg = const Value.absent(),
    this.totalSets = const Value.absent(),
    this.totalReps = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAt = Value(startedAt);
  static Insertable<ActivityRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<double>? distanceMeters,
    Expression<int>? elapsedMs,
    Expression<int>? movingMs,
    Expression<double>? elevationGain,
    Expression<double>? avgPaceSecondsPerKm,
    Expression<double>? bestPaceSecondsPerKm,
    Expression<double>? avgSpeedKmh,
    Expression<int>? calories,
    Expression<int>? loopCount,
    Expression<int>? milestoneCount,
    Expression<int>? newPrCount,
    Expression<int>? pointCount,
    Expression<double>? avgAccuracy,
    Expression<double>? maxElevation,
    Expression<double>? minElevation,
    Expression<double>? maxSpeedKmh,
    Expression<double>? fastestSplitSecondsPerKm,
    Expression<String>? status,
    Expression<String>? boundsJson,
    Expression<String>? sportType,
    Expression<String>? description,
    Expression<String>? privateNotes,
    Expression<String>? tag,
    Expression<int>? perceivedEffort,
    Expression<String>? gearId,
    Expression<bool>? isManual,
    Expression<double>? hideStartMeters,
    Expression<double>? hideEndMeters,
    Expression<String>? source,
    Expression<String>? externalId,
    Expression<int>? avgHeartRate,
    Expression<int>? maxHeartRate,
    Expression<double>? totalWeightKg,
    Expression<int>? totalSets,
    Expression<int>? totalReps,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (movingMs != null) 'moving_ms': movingMs,
      if (elevationGain != null) 'elevation_gain': elevationGain,
      if (avgPaceSecondsPerKm != null)
        'avg_pace_seconds_per_km': avgPaceSecondsPerKm,
      if (bestPaceSecondsPerKm != null)
        'best_pace_seconds_per_km': bestPaceSecondsPerKm,
      if (avgSpeedKmh != null) 'avg_speed_kmh': avgSpeedKmh,
      if (calories != null) 'calories': calories,
      if (loopCount != null) 'loop_count': loopCount,
      if (milestoneCount != null) 'milestone_count': milestoneCount,
      if (newPrCount != null) 'new_pr_count': newPrCount,
      if (pointCount != null) 'point_count': pointCount,
      if (avgAccuracy != null) 'avg_accuracy': avgAccuracy,
      if (maxElevation != null) 'max_elevation': maxElevation,
      if (minElevation != null) 'min_elevation': minElevation,
      if (maxSpeedKmh != null) 'max_speed_kmh': maxSpeedKmh,
      if (fastestSplitSecondsPerKm != null)
        'fastest_split_seconds_per_km': fastestSplitSecondsPerKm,
      if (status != null) 'status': status,
      if (boundsJson != null) 'bounds_json': boundsJson,
      if (sportType != null) 'sport_type': sportType,
      if (description != null) 'description': description,
      if (privateNotes != null) 'private_notes': privateNotes,
      if (tag != null) 'tag': tag,
      if (perceivedEffort != null) 'perceived_effort': perceivedEffort,
      if (gearId != null) 'gear_id': gearId,
      if (isManual != null) 'is_manual': isManual,
      if (hideStartMeters != null) 'hide_start_meters': hideStartMeters,
      if (hideEndMeters != null) 'hide_end_meters': hideEndMeters,
      if (source != null) 'source': source,
      if (externalId != null) 'external_id': externalId,
      if (avgHeartRate != null) 'avg_heart_rate': avgHeartRate,
      if (maxHeartRate != null) 'max_heart_rate': maxHeartRate,
      if (totalWeightKg != null) 'total_weight_kg': totalWeightKg,
      if (totalSets != null) 'total_sets': totalSets,
      if (totalReps != null) 'total_reps': totalReps,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivitiesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<double>? distanceMeters,
    Value<int>? elapsedMs,
    Value<int>? movingMs,
    Value<double>? elevationGain,
    Value<double>? avgPaceSecondsPerKm,
    Value<double>? bestPaceSecondsPerKm,
    Value<double>? avgSpeedKmh,
    Value<int>? calories,
    Value<int>? loopCount,
    Value<int>? milestoneCount,
    Value<int>? newPrCount,
    Value<int>? pointCount,
    Value<double>? avgAccuracy,
    Value<double>? maxElevation,
    Value<double>? minElevation,
    Value<double>? maxSpeedKmh,
    Value<double>? fastestSplitSecondsPerKm,
    Value<String>? status,
    Value<String?>? boundsJson,
    Value<String>? sportType,
    Value<String?>? description,
    Value<String?>? privateNotes,
    Value<String?>? tag,
    Value<int?>? perceivedEffort,
    Value<String?>? gearId,
    Value<bool>? isManual,
    Value<double>? hideStartMeters,
    Value<double>? hideEndMeters,
    Value<String>? source,
    Value<String?>? externalId,
    Value<int?>? avgHeartRate,
    Value<int?>? maxHeartRate,
    Value<double?>? totalWeightKg,
    Value<int?>? totalSets,
    Value<int?>? totalReps,
    Value<int>? rowid,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      movingMs: movingMs ?? this.movingMs,
      elevationGain: elevationGain ?? this.elevationGain,
      avgPaceSecondsPerKm: avgPaceSecondsPerKm ?? this.avgPaceSecondsPerKm,
      bestPaceSecondsPerKm: bestPaceSecondsPerKm ?? this.bestPaceSecondsPerKm,
      avgSpeedKmh: avgSpeedKmh ?? this.avgSpeedKmh,
      calories: calories ?? this.calories,
      loopCount: loopCount ?? this.loopCount,
      milestoneCount: milestoneCount ?? this.milestoneCount,
      newPrCount: newPrCount ?? this.newPrCount,
      pointCount: pointCount ?? this.pointCount,
      avgAccuracy: avgAccuracy ?? this.avgAccuracy,
      maxElevation: maxElevation ?? this.maxElevation,
      minElevation: minElevation ?? this.minElevation,
      maxSpeedKmh: maxSpeedKmh ?? this.maxSpeedKmh,
      fastestSplitSecondsPerKm:
          fastestSplitSecondsPerKm ?? this.fastestSplitSecondsPerKm,
      status: status ?? this.status,
      boundsJson: boundsJson ?? this.boundsJson,
      sportType: sportType ?? this.sportType,
      description: description ?? this.description,
      privateNotes: privateNotes ?? this.privateNotes,
      tag: tag ?? this.tag,
      perceivedEffort: perceivedEffort ?? this.perceivedEffort,
      gearId: gearId ?? this.gearId,
      isManual: isManual ?? this.isManual,
      hideStartMeters: hideStartMeters ?? this.hideStartMeters,
      hideEndMeters: hideEndMeters ?? this.hideEndMeters,
      source: source ?? this.source,
      externalId: externalId ?? this.externalId,
      avgHeartRate: avgHeartRate ?? this.avgHeartRate,
      maxHeartRate: maxHeartRate ?? this.maxHeartRate,
      totalWeightKg: totalWeightKg ?? this.totalWeightKg,
      totalSets: totalSets ?? this.totalSets,
      totalReps: totalReps ?? this.totalReps,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (movingMs.present) {
      map['moving_ms'] = Variable<int>(movingMs.value);
    }
    if (elevationGain.present) {
      map['elevation_gain'] = Variable<double>(elevationGain.value);
    }
    if (avgPaceSecondsPerKm.present) {
      map['avg_pace_seconds_per_km'] = Variable<double>(
        avgPaceSecondsPerKm.value,
      );
    }
    if (bestPaceSecondsPerKm.present) {
      map['best_pace_seconds_per_km'] = Variable<double>(
        bestPaceSecondsPerKm.value,
      );
    }
    if (avgSpeedKmh.present) {
      map['avg_speed_kmh'] = Variable<double>(avgSpeedKmh.value);
    }
    if (calories.present) {
      map['calories'] = Variable<int>(calories.value);
    }
    if (loopCount.present) {
      map['loop_count'] = Variable<int>(loopCount.value);
    }
    if (milestoneCount.present) {
      map['milestone_count'] = Variable<int>(milestoneCount.value);
    }
    if (newPrCount.present) {
      map['new_pr_count'] = Variable<int>(newPrCount.value);
    }
    if (pointCount.present) {
      map['point_count'] = Variable<int>(pointCount.value);
    }
    if (avgAccuracy.present) {
      map['avg_accuracy'] = Variable<double>(avgAccuracy.value);
    }
    if (maxElevation.present) {
      map['max_elevation'] = Variable<double>(maxElevation.value);
    }
    if (minElevation.present) {
      map['min_elevation'] = Variable<double>(minElevation.value);
    }
    if (maxSpeedKmh.present) {
      map['max_speed_kmh'] = Variable<double>(maxSpeedKmh.value);
    }
    if (fastestSplitSecondsPerKm.present) {
      map['fastest_split_seconds_per_km'] = Variable<double>(
        fastestSplitSecondsPerKm.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (boundsJson.present) {
      map['bounds_json'] = Variable<String>(boundsJson.value);
    }
    if (sportType.present) {
      map['sport_type'] = Variable<String>(sportType.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (privateNotes.present) {
      map['private_notes'] = Variable<String>(privateNotes.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (perceivedEffort.present) {
      map['perceived_effort'] = Variable<int>(perceivedEffort.value);
    }
    if (gearId.present) {
      map['gear_id'] = Variable<String>(gearId.value);
    }
    if (isManual.present) {
      map['is_manual'] = Variable<bool>(isManual.value);
    }
    if (hideStartMeters.present) {
      map['hide_start_meters'] = Variable<double>(hideStartMeters.value);
    }
    if (hideEndMeters.present) {
      map['hide_end_meters'] = Variable<double>(hideEndMeters.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (avgHeartRate.present) {
      map['avg_heart_rate'] = Variable<int>(avgHeartRate.value);
    }
    if (maxHeartRate.present) {
      map['max_heart_rate'] = Variable<int>(maxHeartRate.value);
    }
    if (totalWeightKg.present) {
      map['total_weight_kg'] = Variable<double>(totalWeightKg.value);
    }
    if (totalSets.present) {
      map['total_sets'] = Variable<int>(totalSets.value);
    }
    if (totalReps.present) {
      map['total_reps'] = Variable<int>(totalReps.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('movingMs: $movingMs, ')
          ..write('elevationGain: $elevationGain, ')
          ..write('avgPaceSecondsPerKm: $avgPaceSecondsPerKm, ')
          ..write('bestPaceSecondsPerKm: $bestPaceSecondsPerKm, ')
          ..write('avgSpeedKmh: $avgSpeedKmh, ')
          ..write('calories: $calories, ')
          ..write('loopCount: $loopCount, ')
          ..write('milestoneCount: $milestoneCount, ')
          ..write('newPrCount: $newPrCount, ')
          ..write('pointCount: $pointCount, ')
          ..write('avgAccuracy: $avgAccuracy, ')
          ..write('maxElevation: $maxElevation, ')
          ..write('minElevation: $minElevation, ')
          ..write('maxSpeedKmh: $maxSpeedKmh, ')
          ..write('fastestSplitSecondsPerKm: $fastestSplitSecondsPerKm, ')
          ..write('status: $status, ')
          ..write('boundsJson: $boundsJson, ')
          ..write('sportType: $sportType, ')
          ..write('description: $description, ')
          ..write('privateNotes: $privateNotes, ')
          ..write('tag: $tag, ')
          ..write('perceivedEffort: $perceivedEffort, ')
          ..write('gearId: $gearId, ')
          ..write('isManual: $isManual, ')
          ..write('hideStartMeters: $hideStartMeters, ')
          ..write('hideEndMeters: $hideEndMeters, ')
          ..write('source: $source, ')
          ..write('externalId: $externalId, ')
          ..write('avgHeartRate: $avgHeartRate, ')
          ..write('maxHeartRate: $maxHeartRate, ')
          ..write('totalWeightKg: $totalWeightKg, ')
          ..write('totalSets: $totalSets, ')
          ..write('totalReps: $totalReps, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GpsPointsTable extends GpsPoints
    with TableInfo<$GpsPointsTable, GpsPointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GpsPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _altitudeMeta = const VerificationMeta(
    'altitude',
  );
  @override
  late final GeneratedColumn<double> altitude = GeneratedColumn<double>(
    'altitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
    'accuracy',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speedMeta = const VerificationMeta('speed');
  @override
  late final GeneratedColumn<double> speed = GeneratedColumn<double>(
    'speed',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bearingMeta = const VerificationMeta(
    'bearing',
  );
  @override
  late final GeneratedColumn<double> bearing = GeneratedColumn<double>(
    'bearing',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cumulativeMetersMeta = const VerificationMeta(
    'cumulativeMeters',
  );
  @override
  late final GeneratedColumn<double> cumulativeMeters = GeneratedColumn<double>(
    'cumulative_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _movingMsMeta = const VerificationMeta(
    'movingMs',
  );
  @override
  late final GeneratedColumn<int> movingMs = GeneratedColumn<int>(
    'moving_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isPausedMeta = const VerificationMeta(
    'isPaused',
  );
  @override
  late final GeneratedColumn<bool> isPaused = GeneratedColumn<bool>(
    'is_paused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_paused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _heartRateMeta = const VerificationMeta(
    'heartRate',
  );
  @override
  late final GeneratedColumn<int> heartRate = GeneratedColumn<int>(
    'heart_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityId,
    sequence,
    lat,
    lon,
    timestamp,
    altitude,
    accuracy,
    speed,
    bearing,
    cumulativeMeters,
    movingMs,
    isPaused,
    heartRate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gps_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<GpsPointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    } else if (isInserting) {
      context.missing(_lonMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('altitude')) {
      context.handle(
        _altitudeMeta,
        altitude.isAcceptableOrUnknown(data['altitude']!, _altitudeMeta),
      );
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    }
    if (data.containsKey('speed')) {
      context.handle(
        _speedMeta,
        speed.isAcceptableOrUnknown(data['speed']!, _speedMeta),
      );
    }
    if (data.containsKey('bearing')) {
      context.handle(
        _bearingMeta,
        bearing.isAcceptableOrUnknown(data['bearing']!, _bearingMeta),
      );
    }
    if (data.containsKey('cumulative_meters')) {
      context.handle(
        _cumulativeMetersMeta,
        cumulativeMeters.isAcceptableOrUnknown(
          data['cumulative_meters']!,
          _cumulativeMetersMeta,
        ),
      );
    }
    if (data.containsKey('moving_ms')) {
      context.handle(
        _movingMsMeta,
        movingMs.isAcceptableOrUnknown(data['moving_ms']!, _movingMsMeta),
      );
    }
    if (data.containsKey('is_paused')) {
      context.handle(
        _isPausedMeta,
        isPaused.isAcceptableOrUnknown(data['is_paused']!, _isPausedMeta),
      );
    }
    if (data.containsKey('heart_rate')) {
      context.handle(
        _heartRateMeta,
        heartRate.isAcceptableOrUnknown(data['heart_rate']!, _heartRateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GpsPointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GpsPointRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      altitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}altitude'],
      ),
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy'],
      ),
      speed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed'],
      ),
      bearing: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bearing'],
      ),
      cumulativeMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cumulative_meters'],
      )!,
      movingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moving_ms'],
      )!,
      isPaused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_paused'],
      )!,
      heartRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}heart_rate'],
      ),
    );
  }

  @override
  $GpsPointsTable createAlias(String alias) {
    return $GpsPointsTable(attachedDatabase, alias);
  }
}

class GpsPointRow extends DataClass implements Insertable<GpsPointRow> {
  final int id;
  final String activityId;
  final int sequence;
  final double lat;
  final double lon;
  final DateTime timestamp;
  final double? altitude;
  final double? accuracy;
  final double? speed;
  final double? bearing;

  /// Cumulative distance at this point, in metres.
  final double cumulativeMeters;

  /// Moving time at this point, in milliseconds.
  final int movingMs;

  /// True when the point was recorded while paused (position only).
  final bool isPaused;

  /// Beats per minute at this point (v8), from a sensor or imported file.
  final int? heartRate;
  const GpsPointRow({
    required this.id,
    required this.activityId,
    required this.sequence,
    required this.lat,
    required this.lon,
    required this.timestamp,
    this.altitude,
    this.accuracy,
    this.speed,
    this.bearing,
    required this.cumulativeMeters,
    required this.movingMs,
    required this.isPaused,
    this.heartRate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity_id'] = Variable<String>(activityId);
    map['sequence'] = Variable<int>(sequence);
    map['lat'] = Variable<double>(lat);
    map['lon'] = Variable<double>(lon);
    map['timestamp'] = Variable<DateTime>(timestamp);
    if (!nullToAbsent || altitude != null) {
      map['altitude'] = Variable<double>(altitude);
    }
    if (!nullToAbsent || accuracy != null) {
      map['accuracy'] = Variable<double>(accuracy);
    }
    if (!nullToAbsent || speed != null) {
      map['speed'] = Variable<double>(speed);
    }
    if (!nullToAbsent || bearing != null) {
      map['bearing'] = Variable<double>(bearing);
    }
    map['cumulative_meters'] = Variable<double>(cumulativeMeters);
    map['moving_ms'] = Variable<int>(movingMs);
    map['is_paused'] = Variable<bool>(isPaused);
    if (!nullToAbsent || heartRate != null) {
      map['heart_rate'] = Variable<int>(heartRate);
    }
    return map;
  }

  GpsPointsCompanion toCompanion(bool nullToAbsent) {
    return GpsPointsCompanion(
      id: Value(id),
      activityId: Value(activityId),
      sequence: Value(sequence),
      lat: Value(lat),
      lon: Value(lon),
      timestamp: Value(timestamp),
      altitude: altitude == null && nullToAbsent
          ? const Value.absent()
          : Value(altitude),
      accuracy: accuracy == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracy),
      speed: speed == null && nullToAbsent
          ? const Value.absent()
          : Value(speed),
      bearing: bearing == null && nullToAbsent
          ? const Value.absent()
          : Value(bearing),
      cumulativeMeters: Value(cumulativeMeters),
      movingMs: Value(movingMs),
      isPaused: Value(isPaused),
      heartRate: heartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(heartRate),
    );
  }

  factory GpsPointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GpsPointRow(
      id: serializer.fromJson<int>(json['id']),
      activityId: serializer.fromJson<String>(json['activityId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      lat: serializer.fromJson<double>(json['lat']),
      lon: serializer.fromJson<double>(json['lon']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      altitude: serializer.fromJson<double?>(json['altitude']),
      accuracy: serializer.fromJson<double?>(json['accuracy']),
      speed: serializer.fromJson<double?>(json['speed']),
      bearing: serializer.fromJson<double?>(json['bearing']),
      cumulativeMeters: serializer.fromJson<double>(json['cumulativeMeters']),
      movingMs: serializer.fromJson<int>(json['movingMs']),
      isPaused: serializer.fromJson<bool>(json['isPaused']),
      heartRate: serializer.fromJson<int?>(json['heartRate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activityId': serializer.toJson<String>(activityId),
      'sequence': serializer.toJson<int>(sequence),
      'lat': serializer.toJson<double>(lat),
      'lon': serializer.toJson<double>(lon),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'altitude': serializer.toJson<double?>(altitude),
      'accuracy': serializer.toJson<double?>(accuracy),
      'speed': serializer.toJson<double?>(speed),
      'bearing': serializer.toJson<double?>(bearing),
      'cumulativeMeters': serializer.toJson<double>(cumulativeMeters),
      'movingMs': serializer.toJson<int>(movingMs),
      'isPaused': serializer.toJson<bool>(isPaused),
      'heartRate': serializer.toJson<int?>(heartRate),
    };
  }

  GpsPointRow copyWith({
    int? id,
    String? activityId,
    int? sequence,
    double? lat,
    double? lon,
    DateTime? timestamp,
    Value<double?> altitude = const Value.absent(),
    Value<double?> accuracy = const Value.absent(),
    Value<double?> speed = const Value.absent(),
    Value<double?> bearing = const Value.absent(),
    double? cumulativeMeters,
    int? movingMs,
    bool? isPaused,
    Value<int?> heartRate = const Value.absent(),
  }) => GpsPointRow(
    id: id ?? this.id,
    activityId: activityId ?? this.activityId,
    sequence: sequence ?? this.sequence,
    lat: lat ?? this.lat,
    lon: lon ?? this.lon,
    timestamp: timestamp ?? this.timestamp,
    altitude: altitude.present ? altitude.value : this.altitude,
    accuracy: accuracy.present ? accuracy.value : this.accuracy,
    speed: speed.present ? speed.value : this.speed,
    bearing: bearing.present ? bearing.value : this.bearing,
    cumulativeMeters: cumulativeMeters ?? this.cumulativeMeters,
    movingMs: movingMs ?? this.movingMs,
    isPaused: isPaused ?? this.isPaused,
    heartRate: heartRate.present ? heartRate.value : this.heartRate,
  );
  GpsPointRow copyWithCompanion(GpsPointsCompanion data) {
    return GpsPointRow(
      id: data.id.present ? data.id.value : this.id,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      altitude: data.altitude.present ? data.altitude.value : this.altitude,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      speed: data.speed.present ? data.speed.value : this.speed,
      bearing: data.bearing.present ? data.bearing.value : this.bearing,
      cumulativeMeters: data.cumulativeMeters.present
          ? data.cumulativeMeters.value
          : this.cumulativeMeters,
      movingMs: data.movingMs.present ? data.movingMs.value : this.movingMs,
      isPaused: data.isPaused.present ? data.isPaused.value : this.isPaused,
      heartRate: data.heartRate.present ? data.heartRate.value : this.heartRate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GpsPointRow(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('sequence: $sequence, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('timestamp: $timestamp, ')
          ..write('altitude: $altitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('speed: $speed, ')
          ..write('bearing: $bearing, ')
          ..write('cumulativeMeters: $cumulativeMeters, ')
          ..write('movingMs: $movingMs, ')
          ..write('isPaused: $isPaused, ')
          ..write('heartRate: $heartRate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activityId,
    sequence,
    lat,
    lon,
    timestamp,
    altitude,
    accuracy,
    speed,
    bearing,
    cumulativeMeters,
    movingMs,
    isPaused,
    heartRate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GpsPointRow &&
          other.id == this.id &&
          other.activityId == this.activityId &&
          other.sequence == this.sequence &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.timestamp == this.timestamp &&
          other.altitude == this.altitude &&
          other.accuracy == this.accuracy &&
          other.speed == this.speed &&
          other.bearing == this.bearing &&
          other.cumulativeMeters == this.cumulativeMeters &&
          other.movingMs == this.movingMs &&
          other.isPaused == this.isPaused &&
          other.heartRate == this.heartRate);
}

class GpsPointsCompanion extends UpdateCompanion<GpsPointRow> {
  final Value<int> id;
  final Value<String> activityId;
  final Value<int> sequence;
  final Value<double> lat;
  final Value<double> lon;
  final Value<DateTime> timestamp;
  final Value<double?> altitude;
  final Value<double?> accuracy;
  final Value<double?> speed;
  final Value<double?> bearing;
  final Value<double> cumulativeMeters;
  final Value<int> movingMs;
  final Value<bool> isPaused;
  final Value<int?> heartRate;
  const GpsPointsCompanion({
    this.id = const Value.absent(),
    this.activityId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.altitude = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.speed = const Value.absent(),
    this.bearing = const Value.absent(),
    this.cumulativeMeters = const Value.absent(),
    this.movingMs = const Value.absent(),
    this.isPaused = const Value.absent(),
    this.heartRate = const Value.absent(),
  });
  GpsPointsCompanion.insert({
    this.id = const Value.absent(),
    required String activityId,
    required int sequence,
    required double lat,
    required double lon,
    required DateTime timestamp,
    this.altitude = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.speed = const Value.absent(),
    this.bearing = const Value.absent(),
    this.cumulativeMeters = const Value.absent(),
    this.movingMs = const Value.absent(),
    this.isPaused = const Value.absent(),
    this.heartRate = const Value.absent(),
  }) : activityId = Value(activityId),
       sequence = Value(sequence),
       lat = Value(lat),
       lon = Value(lon),
       timestamp = Value(timestamp);
  static Insertable<GpsPointRow> custom({
    Expression<int>? id,
    Expression<String>? activityId,
    Expression<int>? sequence,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<DateTime>? timestamp,
    Expression<double>? altitude,
    Expression<double>? accuracy,
    Expression<double>? speed,
    Expression<double>? bearing,
    Expression<double>? cumulativeMeters,
    Expression<int>? movingMs,
    Expression<bool>? isPaused,
    Expression<int>? heartRate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityId != null) 'activity_id': activityId,
      if (sequence != null) 'sequence': sequence,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (timestamp != null) 'timestamp': timestamp,
      if (altitude != null) 'altitude': altitude,
      if (accuracy != null) 'accuracy': accuracy,
      if (speed != null) 'speed': speed,
      if (bearing != null) 'bearing': bearing,
      if (cumulativeMeters != null) 'cumulative_meters': cumulativeMeters,
      if (movingMs != null) 'moving_ms': movingMs,
      if (isPaused != null) 'is_paused': isPaused,
      if (heartRate != null) 'heart_rate': heartRate,
    });
  }

  GpsPointsCompanion copyWith({
    Value<int>? id,
    Value<String>? activityId,
    Value<int>? sequence,
    Value<double>? lat,
    Value<double>? lon,
    Value<DateTime>? timestamp,
    Value<double?>? altitude,
    Value<double?>? accuracy,
    Value<double?>? speed,
    Value<double?>? bearing,
    Value<double>? cumulativeMeters,
    Value<int>? movingMs,
    Value<bool>? isPaused,
    Value<int?>? heartRate,
  }) {
    return GpsPointsCompanion(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      sequence: sequence ?? this.sequence,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      timestamp: timestamp ?? this.timestamp,
      altitude: altitude ?? this.altitude,
      accuracy: accuracy ?? this.accuracy,
      speed: speed ?? this.speed,
      bearing: bearing ?? this.bearing,
      cumulativeMeters: cumulativeMeters ?? this.cumulativeMeters,
      movingMs: movingMs ?? this.movingMs,
      isPaused: isPaused ?? this.isPaused,
      heartRate: heartRate ?? this.heartRate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (altitude.present) {
      map['altitude'] = Variable<double>(altitude.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (speed.present) {
      map['speed'] = Variable<double>(speed.value);
    }
    if (bearing.present) {
      map['bearing'] = Variable<double>(bearing.value);
    }
    if (cumulativeMeters.present) {
      map['cumulative_meters'] = Variable<double>(cumulativeMeters.value);
    }
    if (movingMs.present) {
      map['moving_ms'] = Variable<int>(movingMs.value);
    }
    if (isPaused.present) {
      map['is_paused'] = Variable<bool>(isPaused.value);
    }
    if (heartRate.present) {
      map['heart_rate'] = Variable<int>(heartRate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GpsPointsCompanion(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('sequence: $sequence, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('timestamp: $timestamp, ')
          ..write('altitude: $altitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('speed: $speed, ')
          ..write('bearing: $bearing, ')
          ..write('cumulativeMeters: $cumulativeMeters, ')
          ..write('movingMs: $movingMs, ')
          ..write('isPaused: $isPaused, ')
          ..write('heartRate: $heartRate')
          ..write(')'))
        .toString();
  }
}

class $SplitsTable extends Splits with TableInfo<$SplitsTable, SplitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SplitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _indexMeta = const VerificationMeta('index');
  @override
  late final GeneratedColumn<int> index = GeneratedColumn<int>(
    'index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMetersMeta = const VerificationMeta(
    'startMeters',
  );
  @override
  late final GeneratedColumn<double> startMeters = GeneratedColumn<double>(
    'start_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMetersMeta = const VerificationMeta(
    'endMeters',
  );
  @override
  late final GeneratedColumn<double> endMeters = GeneratedColumn<double>(
    'end_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elevationGainMeta = const VerificationMeta(
    'elevationGain',
  );
  @override
  late final GeneratedColumn<double> elevationGain = GeneratedColumn<double>(
    'elevation_gain',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<String> quality = GeneratedColumn<String>(
    'quality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fair'),
  );
  static const VerificationMeta _isPartialMeta = const VerificationMeta(
    'isPartial',
  );
  @override
  late final GeneratedColumn<bool> isPartial = GeneratedColumn<bool>(
    'is_partial',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_partial" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityId,
    index,
    unit,
    startMeters,
    endMeters,
    startTime,
    endTime,
    durationMs,
    elevationGain,
    quality,
    isPartial,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'splits';
  @override
  VerificationContext validateIntegrity(
    Insertable<SplitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('index')) {
      context.handle(
        _indexMeta,
        index.isAcceptableOrUnknown(data['index']!, _indexMeta),
      );
    } else if (isInserting) {
      context.missing(_indexMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('start_meters')) {
      context.handle(
        _startMetersMeta,
        startMeters.isAcceptableOrUnknown(
          data['start_meters']!,
          _startMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMetersMeta);
    }
    if (data.containsKey('end_meters')) {
      context.handle(
        _endMetersMeta,
        endMeters.isAcceptableOrUnknown(data['end_meters']!, _endMetersMeta),
      );
    } else if (isInserting) {
      context.missing(_endMetersMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('elevation_gain')) {
      context.handle(
        _elevationGainMeta,
        elevationGain.isAcceptableOrUnknown(
          data['elevation_gain']!,
          _elevationGainMeta,
        ),
      );
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    }
    if (data.containsKey('is_partial')) {
      context.handle(
        _isPartialMeta,
        isPartial.isAcceptableOrUnknown(data['is_partial']!, _isPartialMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SplitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SplitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      index: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}index'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      startMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_meters'],
      )!,
      endMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_meters'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      elevationGain: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_gain'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality'],
      )!,
      isPartial: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_partial'],
      )!,
    );
  }

  @override
  $SplitsTable createAlias(String alias) {
    return $SplitsTable(attachedDatabase, alias);
  }
}

class SplitRow extends DataClass implements Insertable<SplitRow> {
  final int id;
  final String activityId;
  final int index;

  /// `km` or `mi`.
  final String unit;
  final double startMeters;
  final double endMeters;
  final DateTime startTime;
  final DateTime endTime;
  final int durationMs;
  final double elevationGain;
  final String quality;
  final bool isPartial;
  const SplitRow({
    required this.id,
    required this.activityId,
    required this.index,
    required this.unit,
    required this.startMeters,
    required this.endMeters,
    required this.startTime,
    required this.endTime,
    required this.durationMs,
    required this.elevationGain,
    required this.quality,
    required this.isPartial,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity_id'] = Variable<String>(activityId);
    map['index'] = Variable<int>(index);
    map['unit'] = Variable<String>(unit);
    map['start_meters'] = Variable<double>(startMeters);
    map['end_meters'] = Variable<double>(endMeters);
    map['start_time'] = Variable<DateTime>(startTime);
    map['end_time'] = Variable<DateTime>(endTime);
    map['duration_ms'] = Variable<int>(durationMs);
    map['elevation_gain'] = Variable<double>(elevationGain);
    map['quality'] = Variable<String>(quality);
    map['is_partial'] = Variable<bool>(isPartial);
    return map;
  }

  SplitsCompanion toCompanion(bool nullToAbsent) {
    return SplitsCompanion(
      id: Value(id),
      activityId: Value(activityId),
      index: Value(index),
      unit: Value(unit),
      startMeters: Value(startMeters),
      endMeters: Value(endMeters),
      startTime: Value(startTime),
      endTime: Value(endTime),
      durationMs: Value(durationMs),
      elevationGain: Value(elevationGain),
      quality: Value(quality),
      isPartial: Value(isPartial),
    );
  }

  factory SplitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SplitRow(
      id: serializer.fromJson<int>(json['id']),
      activityId: serializer.fromJson<String>(json['activityId']),
      index: serializer.fromJson<int>(json['index']),
      unit: serializer.fromJson<String>(json['unit']),
      startMeters: serializer.fromJson<double>(json['startMeters']),
      endMeters: serializer.fromJson<double>(json['endMeters']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime>(json['endTime']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      elevationGain: serializer.fromJson<double>(json['elevationGain']),
      quality: serializer.fromJson<String>(json['quality']),
      isPartial: serializer.fromJson<bool>(json['isPartial']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activityId': serializer.toJson<String>(activityId),
      'index': serializer.toJson<int>(index),
      'unit': serializer.toJson<String>(unit),
      'startMeters': serializer.toJson<double>(startMeters),
      'endMeters': serializer.toJson<double>(endMeters),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime>(endTime),
      'durationMs': serializer.toJson<int>(durationMs),
      'elevationGain': serializer.toJson<double>(elevationGain),
      'quality': serializer.toJson<String>(quality),
      'isPartial': serializer.toJson<bool>(isPartial),
    };
  }

  SplitRow copyWith({
    int? id,
    String? activityId,
    int? index,
    String? unit,
    double? startMeters,
    double? endMeters,
    DateTime? startTime,
    DateTime? endTime,
    int? durationMs,
    double? elevationGain,
    String? quality,
    bool? isPartial,
  }) => SplitRow(
    id: id ?? this.id,
    activityId: activityId ?? this.activityId,
    index: index ?? this.index,
    unit: unit ?? this.unit,
    startMeters: startMeters ?? this.startMeters,
    endMeters: endMeters ?? this.endMeters,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    durationMs: durationMs ?? this.durationMs,
    elevationGain: elevationGain ?? this.elevationGain,
    quality: quality ?? this.quality,
    isPartial: isPartial ?? this.isPartial,
  );
  SplitRow copyWithCompanion(SplitsCompanion data) {
    return SplitRow(
      id: data.id.present ? data.id.value : this.id,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      index: data.index.present ? data.index.value : this.index,
      unit: data.unit.present ? data.unit.value : this.unit,
      startMeters: data.startMeters.present
          ? data.startMeters.value
          : this.startMeters,
      endMeters: data.endMeters.present ? data.endMeters.value : this.endMeters,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      elevationGain: data.elevationGain.present
          ? data.elevationGain.value
          : this.elevationGain,
      quality: data.quality.present ? data.quality.value : this.quality,
      isPartial: data.isPartial.present ? data.isPartial.value : this.isPartial,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SplitRow(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('index: $index, ')
          ..write('unit: $unit, ')
          ..write('startMeters: $startMeters, ')
          ..write('endMeters: $endMeters, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('durationMs: $durationMs, ')
          ..write('elevationGain: $elevationGain, ')
          ..write('quality: $quality, ')
          ..write('isPartial: $isPartial')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activityId,
    index,
    unit,
    startMeters,
    endMeters,
    startTime,
    endTime,
    durationMs,
    elevationGain,
    quality,
    isPartial,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SplitRow &&
          other.id == this.id &&
          other.activityId == this.activityId &&
          other.index == this.index &&
          other.unit == this.unit &&
          other.startMeters == this.startMeters &&
          other.endMeters == this.endMeters &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.durationMs == this.durationMs &&
          other.elevationGain == this.elevationGain &&
          other.quality == this.quality &&
          other.isPartial == this.isPartial);
}

class SplitsCompanion extends UpdateCompanion<SplitRow> {
  final Value<int> id;
  final Value<String> activityId;
  final Value<int> index;
  final Value<String> unit;
  final Value<double> startMeters;
  final Value<double> endMeters;
  final Value<DateTime> startTime;
  final Value<DateTime> endTime;
  final Value<int> durationMs;
  final Value<double> elevationGain;
  final Value<String> quality;
  final Value<bool> isPartial;
  const SplitsCompanion({
    this.id = const Value.absent(),
    this.activityId = const Value.absent(),
    this.index = const Value.absent(),
    this.unit = const Value.absent(),
    this.startMeters = const Value.absent(),
    this.endMeters = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.elevationGain = const Value.absent(),
    this.quality = const Value.absent(),
    this.isPartial = const Value.absent(),
  });
  SplitsCompanion.insert({
    this.id = const Value.absent(),
    required String activityId,
    required int index,
    required String unit,
    required double startMeters,
    required double endMeters,
    required DateTime startTime,
    required DateTime endTime,
    required int durationMs,
    this.elevationGain = const Value.absent(),
    this.quality = const Value.absent(),
    this.isPartial = const Value.absent(),
  }) : activityId = Value(activityId),
       index = Value(index),
       unit = Value(unit),
       startMeters = Value(startMeters),
       endMeters = Value(endMeters),
       startTime = Value(startTime),
       endTime = Value(endTime),
       durationMs = Value(durationMs);
  static Insertable<SplitRow> custom({
    Expression<int>? id,
    Expression<String>? activityId,
    Expression<int>? index,
    Expression<String>? unit,
    Expression<double>? startMeters,
    Expression<double>? endMeters,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<int>? durationMs,
    Expression<double>? elevationGain,
    Expression<String>? quality,
    Expression<bool>? isPartial,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityId != null) 'activity_id': activityId,
      if (index != null) 'index': index,
      if (unit != null) 'unit': unit,
      if (startMeters != null) 'start_meters': startMeters,
      if (endMeters != null) 'end_meters': endMeters,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (durationMs != null) 'duration_ms': durationMs,
      if (elevationGain != null) 'elevation_gain': elevationGain,
      if (quality != null) 'quality': quality,
      if (isPartial != null) 'is_partial': isPartial,
    });
  }

  SplitsCompanion copyWith({
    Value<int>? id,
    Value<String>? activityId,
    Value<int>? index,
    Value<String>? unit,
    Value<double>? startMeters,
    Value<double>? endMeters,
    Value<DateTime>? startTime,
    Value<DateTime>? endTime,
    Value<int>? durationMs,
    Value<double>? elevationGain,
    Value<String>? quality,
    Value<bool>? isPartial,
  }) {
    return SplitsCompanion(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      index: index ?? this.index,
      unit: unit ?? this.unit,
      startMeters: startMeters ?? this.startMeters,
      endMeters: endMeters ?? this.endMeters,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMs: durationMs ?? this.durationMs,
      elevationGain: elevationGain ?? this.elevationGain,
      quality: quality ?? this.quality,
      isPartial: isPartial ?? this.isPartial,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (index.present) {
      map['index'] = Variable<int>(index.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (startMeters.present) {
      map['start_meters'] = Variable<double>(startMeters.value);
    }
    if (endMeters.present) {
      map['end_meters'] = Variable<double>(endMeters.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (elevationGain.present) {
      map['elevation_gain'] = Variable<double>(elevationGain.value);
    }
    if (quality.present) {
      map['quality'] = Variable<String>(quality.value);
    }
    if (isPartial.present) {
      map['is_partial'] = Variable<bool>(isPartial.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SplitsCompanion(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('index: $index, ')
          ..write('unit: $unit, ')
          ..write('startMeters: $startMeters, ')
          ..write('endMeters: $endMeters, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('durationMs: $durationMs, ')
          ..write('elevationGain: $elevationGain, ')
          ..write('quality: $quality, ')
          ..write('isPartial: $isPartial')
          ..write(')'))
        .toString();
  }
}

class $LapsTable extends Laps with TableInfo<$LapsTable, LapRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LapsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _indexMeta = const VerificationMeta('index');
  @override
  late final GeneratedColumn<int> index = GeneratedColumn<int>(
    'index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMetersMeta = const VerificationMeta(
    'startMeters',
  );
  @override
  late final GeneratedColumn<double> startMeters = GeneratedColumn<double>(
    'start_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMetersMeta = const VerificationMeta(
    'endMeters',
  );
  @override
  late final GeneratedColumn<double> endMeters = GeneratedColumn<double>(
    'end_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startLatMeta = const VerificationMeta(
    'startLat',
  );
  @override
  late final GeneratedColumn<double> startLat = GeneratedColumn<double>(
    'start_lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startLonMeta = const VerificationMeta(
    'startLon',
  );
  @override
  late final GeneratedColumn<double> startLon = GeneratedColumn<double>(
    'start_lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endLatMeta = const VerificationMeta('endLat');
  @override
  late final GeneratedColumn<double> endLat = GeneratedColumn<double>(
    'end_lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endLonMeta = const VerificationMeta('endLon');
  @override
  late final GeneratedColumn<double> endLon = GeneratedColumn<double>(
    'end_lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elevationGainMeta = const VerificationMeta(
    'elevationGain',
  );
  @override
  late final GeneratedColumn<double> elevationGain = GeneratedColumn<double>(
    'elevation_gain',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetFastMeta = const VerificationMeta(
    'targetFast',
  );
  @override
  late final GeneratedColumn<double> targetFast = GeneratedColumn<double>(
    'target_fast',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetSlowMeta = const VerificationMeta(
    'targetSlow',
  );
  @override
  late final GeneratedColumn<double> targetSlow = GeneratedColumn<double>(
    'target_slow',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityId,
    index,
    startTime,
    endTime,
    startMeters,
    endMeters,
    startLat,
    startLon,
    endLat,
    endLon,
    durationMs,
    elevationGain,
    label,
    kind,
    targetFast,
    targetSlow,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'laps';
  @override
  VerificationContext validateIntegrity(
    Insertable<LapRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('index')) {
      context.handle(
        _indexMeta,
        index.isAcceptableOrUnknown(data['index']!, _indexMeta),
      );
    } else if (isInserting) {
      context.missing(_indexMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('start_meters')) {
      context.handle(
        _startMetersMeta,
        startMeters.isAcceptableOrUnknown(
          data['start_meters']!,
          _startMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMetersMeta);
    }
    if (data.containsKey('end_meters')) {
      context.handle(
        _endMetersMeta,
        endMeters.isAcceptableOrUnknown(data['end_meters']!, _endMetersMeta),
      );
    } else if (isInserting) {
      context.missing(_endMetersMeta);
    }
    if (data.containsKey('start_lat')) {
      context.handle(
        _startLatMeta,
        startLat.isAcceptableOrUnknown(data['start_lat']!, _startLatMeta),
      );
    } else if (isInserting) {
      context.missing(_startLatMeta);
    }
    if (data.containsKey('start_lon')) {
      context.handle(
        _startLonMeta,
        startLon.isAcceptableOrUnknown(data['start_lon']!, _startLonMeta),
      );
    } else if (isInserting) {
      context.missing(_startLonMeta);
    }
    if (data.containsKey('end_lat')) {
      context.handle(
        _endLatMeta,
        endLat.isAcceptableOrUnknown(data['end_lat']!, _endLatMeta),
      );
    } else if (isInserting) {
      context.missing(_endLatMeta);
    }
    if (data.containsKey('end_lon')) {
      context.handle(
        _endLonMeta,
        endLon.isAcceptableOrUnknown(data['end_lon']!, _endLonMeta),
      );
    } else if (isInserting) {
      context.missing(_endLonMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('elevation_gain')) {
      context.handle(
        _elevationGainMeta,
        elevationGain.isAcceptableOrUnknown(
          data['elevation_gain']!,
          _elevationGainMeta,
        ),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('target_fast')) {
      context.handle(
        _targetFastMeta,
        targetFast.isAcceptableOrUnknown(data['target_fast']!, _targetFastMeta),
      );
    }
    if (data.containsKey('target_slow')) {
      context.handle(
        _targetSlowMeta,
        targetSlow.isAcceptableOrUnknown(data['target_slow']!, _targetSlowMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LapRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LapRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      index: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}index'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      )!,
      startMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_meters'],
      )!,
      endMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_meters'],
      )!,
      startLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_lat'],
      )!,
      startLon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_lon'],
      )!,
      endLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_lat'],
      )!,
      endLon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_lon'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      elevationGain: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_gain'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      targetFast: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_fast'],
      ),
      targetSlow: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_slow'],
      ),
    );
  }

  @override
  $LapsTable createAlias(String alias) {
    return $LapsTable(attachedDatabase, alias);
  }
}

class LapRow extends DataClass implements Insertable<LapRow> {
  final int id;
  final String activityId;
  final int index;
  final DateTime startTime;
  final DateTime endTime;
  final double startMeters;
  final double endMeters;
  final double startLat;
  final double startLon;
  final double endLat;
  final double endLon;
  final int durationMs;
  final double elevationGain;

  /// Workout step this lap was (v6), e.g. "Rep 3 of 6 · 400 m".
  final String? label;
  final String? kind;
  final double? targetFast;
  final double? targetSlow;
  const LapRow({
    required this.id,
    required this.activityId,
    required this.index,
    required this.startTime,
    required this.endTime,
    required this.startMeters,
    required this.endMeters,
    required this.startLat,
    required this.startLon,
    required this.endLat,
    required this.endLon,
    required this.durationMs,
    required this.elevationGain,
    this.label,
    this.kind,
    this.targetFast,
    this.targetSlow,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity_id'] = Variable<String>(activityId);
    map['index'] = Variable<int>(index);
    map['start_time'] = Variable<DateTime>(startTime);
    map['end_time'] = Variable<DateTime>(endTime);
    map['start_meters'] = Variable<double>(startMeters);
    map['end_meters'] = Variable<double>(endMeters);
    map['start_lat'] = Variable<double>(startLat);
    map['start_lon'] = Variable<double>(startLon);
    map['end_lat'] = Variable<double>(endLat);
    map['end_lon'] = Variable<double>(endLon);
    map['duration_ms'] = Variable<int>(durationMs);
    map['elevation_gain'] = Variable<double>(elevationGain);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || targetFast != null) {
      map['target_fast'] = Variable<double>(targetFast);
    }
    if (!nullToAbsent || targetSlow != null) {
      map['target_slow'] = Variable<double>(targetSlow);
    }
    return map;
  }

  LapsCompanion toCompanion(bool nullToAbsent) {
    return LapsCompanion(
      id: Value(id),
      activityId: Value(activityId),
      index: Value(index),
      startTime: Value(startTime),
      endTime: Value(endTime),
      startMeters: Value(startMeters),
      endMeters: Value(endMeters),
      startLat: Value(startLat),
      startLon: Value(startLon),
      endLat: Value(endLat),
      endLon: Value(endLon),
      durationMs: Value(durationMs),
      elevationGain: Value(elevationGain),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      targetFast: targetFast == null && nullToAbsent
          ? const Value.absent()
          : Value(targetFast),
      targetSlow: targetSlow == null && nullToAbsent
          ? const Value.absent()
          : Value(targetSlow),
    );
  }

  factory LapRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LapRow(
      id: serializer.fromJson<int>(json['id']),
      activityId: serializer.fromJson<String>(json['activityId']),
      index: serializer.fromJson<int>(json['index']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime>(json['endTime']),
      startMeters: serializer.fromJson<double>(json['startMeters']),
      endMeters: serializer.fromJson<double>(json['endMeters']),
      startLat: serializer.fromJson<double>(json['startLat']),
      startLon: serializer.fromJson<double>(json['startLon']),
      endLat: serializer.fromJson<double>(json['endLat']),
      endLon: serializer.fromJson<double>(json['endLon']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      elevationGain: serializer.fromJson<double>(json['elevationGain']),
      label: serializer.fromJson<String?>(json['label']),
      kind: serializer.fromJson<String?>(json['kind']),
      targetFast: serializer.fromJson<double?>(json['targetFast']),
      targetSlow: serializer.fromJson<double?>(json['targetSlow']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activityId': serializer.toJson<String>(activityId),
      'index': serializer.toJson<int>(index),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime>(endTime),
      'startMeters': serializer.toJson<double>(startMeters),
      'endMeters': serializer.toJson<double>(endMeters),
      'startLat': serializer.toJson<double>(startLat),
      'startLon': serializer.toJson<double>(startLon),
      'endLat': serializer.toJson<double>(endLat),
      'endLon': serializer.toJson<double>(endLon),
      'durationMs': serializer.toJson<int>(durationMs),
      'elevationGain': serializer.toJson<double>(elevationGain),
      'label': serializer.toJson<String?>(label),
      'kind': serializer.toJson<String?>(kind),
      'targetFast': serializer.toJson<double?>(targetFast),
      'targetSlow': serializer.toJson<double?>(targetSlow),
    };
  }

  LapRow copyWith({
    int? id,
    String? activityId,
    int? index,
    DateTime? startTime,
    DateTime? endTime,
    double? startMeters,
    double? endMeters,
    double? startLat,
    double? startLon,
    double? endLat,
    double? endLon,
    int? durationMs,
    double? elevationGain,
    Value<String?> label = const Value.absent(),
    Value<String?> kind = const Value.absent(),
    Value<double?> targetFast = const Value.absent(),
    Value<double?> targetSlow = const Value.absent(),
  }) => LapRow(
    id: id ?? this.id,
    activityId: activityId ?? this.activityId,
    index: index ?? this.index,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    startMeters: startMeters ?? this.startMeters,
    endMeters: endMeters ?? this.endMeters,
    startLat: startLat ?? this.startLat,
    startLon: startLon ?? this.startLon,
    endLat: endLat ?? this.endLat,
    endLon: endLon ?? this.endLon,
    durationMs: durationMs ?? this.durationMs,
    elevationGain: elevationGain ?? this.elevationGain,
    label: label.present ? label.value : this.label,
    kind: kind.present ? kind.value : this.kind,
    targetFast: targetFast.present ? targetFast.value : this.targetFast,
    targetSlow: targetSlow.present ? targetSlow.value : this.targetSlow,
  );
  LapRow copyWithCompanion(LapsCompanion data) {
    return LapRow(
      id: data.id.present ? data.id.value : this.id,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      index: data.index.present ? data.index.value : this.index,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      startMeters: data.startMeters.present
          ? data.startMeters.value
          : this.startMeters,
      endMeters: data.endMeters.present ? data.endMeters.value : this.endMeters,
      startLat: data.startLat.present ? data.startLat.value : this.startLat,
      startLon: data.startLon.present ? data.startLon.value : this.startLon,
      endLat: data.endLat.present ? data.endLat.value : this.endLat,
      endLon: data.endLon.present ? data.endLon.value : this.endLon,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      elevationGain: data.elevationGain.present
          ? data.elevationGain.value
          : this.elevationGain,
      label: data.label.present ? data.label.value : this.label,
      kind: data.kind.present ? data.kind.value : this.kind,
      targetFast: data.targetFast.present
          ? data.targetFast.value
          : this.targetFast,
      targetSlow: data.targetSlow.present
          ? data.targetSlow.value
          : this.targetSlow,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LapRow(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('index: $index, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('startMeters: $startMeters, ')
          ..write('endMeters: $endMeters, ')
          ..write('startLat: $startLat, ')
          ..write('startLon: $startLon, ')
          ..write('endLat: $endLat, ')
          ..write('endLon: $endLon, ')
          ..write('durationMs: $durationMs, ')
          ..write('elevationGain: $elevationGain, ')
          ..write('label: $label, ')
          ..write('kind: $kind, ')
          ..write('targetFast: $targetFast, ')
          ..write('targetSlow: $targetSlow')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activityId,
    index,
    startTime,
    endTime,
    startMeters,
    endMeters,
    startLat,
    startLon,
    endLat,
    endLon,
    durationMs,
    elevationGain,
    label,
    kind,
    targetFast,
    targetSlow,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LapRow &&
          other.id == this.id &&
          other.activityId == this.activityId &&
          other.index == this.index &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.startMeters == this.startMeters &&
          other.endMeters == this.endMeters &&
          other.startLat == this.startLat &&
          other.startLon == this.startLon &&
          other.endLat == this.endLat &&
          other.endLon == this.endLon &&
          other.durationMs == this.durationMs &&
          other.elevationGain == this.elevationGain &&
          other.label == this.label &&
          other.kind == this.kind &&
          other.targetFast == this.targetFast &&
          other.targetSlow == this.targetSlow);
}

class LapsCompanion extends UpdateCompanion<LapRow> {
  final Value<int> id;
  final Value<String> activityId;
  final Value<int> index;
  final Value<DateTime> startTime;
  final Value<DateTime> endTime;
  final Value<double> startMeters;
  final Value<double> endMeters;
  final Value<double> startLat;
  final Value<double> startLon;
  final Value<double> endLat;
  final Value<double> endLon;
  final Value<int> durationMs;
  final Value<double> elevationGain;
  final Value<String?> label;
  final Value<String?> kind;
  final Value<double?> targetFast;
  final Value<double?> targetSlow;
  const LapsCompanion({
    this.id = const Value.absent(),
    this.activityId = const Value.absent(),
    this.index = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.startMeters = const Value.absent(),
    this.endMeters = const Value.absent(),
    this.startLat = const Value.absent(),
    this.startLon = const Value.absent(),
    this.endLat = const Value.absent(),
    this.endLon = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.elevationGain = const Value.absent(),
    this.label = const Value.absent(),
    this.kind = const Value.absent(),
    this.targetFast = const Value.absent(),
    this.targetSlow = const Value.absent(),
  });
  LapsCompanion.insert({
    this.id = const Value.absent(),
    required String activityId,
    required int index,
    required DateTime startTime,
    required DateTime endTime,
    required double startMeters,
    required double endMeters,
    required double startLat,
    required double startLon,
    required double endLat,
    required double endLon,
    required int durationMs,
    this.elevationGain = const Value.absent(),
    this.label = const Value.absent(),
    this.kind = const Value.absent(),
    this.targetFast = const Value.absent(),
    this.targetSlow = const Value.absent(),
  }) : activityId = Value(activityId),
       index = Value(index),
       startTime = Value(startTime),
       endTime = Value(endTime),
       startMeters = Value(startMeters),
       endMeters = Value(endMeters),
       startLat = Value(startLat),
       startLon = Value(startLon),
       endLat = Value(endLat),
       endLon = Value(endLon),
       durationMs = Value(durationMs);
  static Insertable<LapRow> custom({
    Expression<int>? id,
    Expression<String>? activityId,
    Expression<int>? index,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<double>? startMeters,
    Expression<double>? endMeters,
    Expression<double>? startLat,
    Expression<double>? startLon,
    Expression<double>? endLat,
    Expression<double>? endLon,
    Expression<int>? durationMs,
    Expression<double>? elevationGain,
    Expression<String>? label,
    Expression<String>? kind,
    Expression<double>? targetFast,
    Expression<double>? targetSlow,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityId != null) 'activity_id': activityId,
      if (index != null) 'index': index,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (startMeters != null) 'start_meters': startMeters,
      if (endMeters != null) 'end_meters': endMeters,
      if (startLat != null) 'start_lat': startLat,
      if (startLon != null) 'start_lon': startLon,
      if (endLat != null) 'end_lat': endLat,
      if (endLon != null) 'end_lon': endLon,
      if (durationMs != null) 'duration_ms': durationMs,
      if (elevationGain != null) 'elevation_gain': elevationGain,
      if (label != null) 'label': label,
      if (kind != null) 'kind': kind,
      if (targetFast != null) 'target_fast': targetFast,
      if (targetSlow != null) 'target_slow': targetSlow,
    });
  }

  LapsCompanion copyWith({
    Value<int>? id,
    Value<String>? activityId,
    Value<int>? index,
    Value<DateTime>? startTime,
    Value<DateTime>? endTime,
    Value<double>? startMeters,
    Value<double>? endMeters,
    Value<double>? startLat,
    Value<double>? startLon,
    Value<double>? endLat,
    Value<double>? endLon,
    Value<int>? durationMs,
    Value<double>? elevationGain,
    Value<String?>? label,
    Value<String?>? kind,
    Value<double?>? targetFast,
    Value<double?>? targetSlow,
  }) {
    return LapsCompanion(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      index: index ?? this.index,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startMeters: startMeters ?? this.startMeters,
      endMeters: endMeters ?? this.endMeters,
      startLat: startLat ?? this.startLat,
      startLon: startLon ?? this.startLon,
      endLat: endLat ?? this.endLat,
      endLon: endLon ?? this.endLon,
      durationMs: durationMs ?? this.durationMs,
      elevationGain: elevationGain ?? this.elevationGain,
      label: label ?? this.label,
      kind: kind ?? this.kind,
      targetFast: targetFast ?? this.targetFast,
      targetSlow: targetSlow ?? this.targetSlow,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (index.present) {
      map['index'] = Variable<int>(index.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (startMeters.present) {
      map['start_meters'] = Variable<double>(startMeters.value);
    }
    if (endMeters.present) {
      map['end_meters'] = Variable<double>(endMeters.value);
    }
    if (startLat.present) {
      map['start_lat'] = Variable<double>(startLat.value);
    }
    if (startLon.present) {
      map['start_lon'] = Variable<double>(startLon.value);
    }
    if (endLat.present) {
      map['end_lat'] = Variable<double>(endLat.value);
    }
    if (endLon.present) {
      map['end_lon'] = Variable<double>(endLon.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (elevationGain.present) {
      map['elevation_gain'] = Variable<double>(elevationGain.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (targetFast.present) {
      map['target_fast'] = Variable<double>(targetFast.value);
    }
    if (targetSlow.present) {
      map['target_slow'] = Variable<double>(targetSlow.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LapsCompanion(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('index: $index, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('startMeters: $startMeters, ')
          ..write('endMeters: $endMeters, ')
          ..write('startLat: $startLat, ')
          ..write('startLon: $startLon, ')
          ..write('endLat: $endLat, ')
          ..write('endLon: $endLon, ')
          ..write('durationMs: $durationMs, ')
          ..write('elevationGain: $elevationGain, ')
          ..write('label: $label, ')
          ..write('kind: $kind, ')
          ..write('targetFast: $targetFast, ')
          ..write('targetSlow: $targetSlow')
          ..write(')'))
        .toString();
  }
}

class $LoopsTable extends Loops with TableInfo<$LoopsTable, LoopRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _indexMeta = const VerificationMeta('index');
  @override
  late final GeneratedColumn<int> index = GeneratedColumn<int>(
    'index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMetersMeta = const VerificationMeta(
    'startMeters',
  );
  @override
  late final GeneratedColumn<double> startMeters = GeneratedColumn<double>(
    'start_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMetersMeta = const VerificationMeta(
    'endMeters',
  );
  @override
  late final GeneratedColumn<double> endMeters = GeneratedColumn<double>(
    'end_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startLatMeta = const VerificationMeta(
    'startLat',
  );
  @override
  late final GeneratedColumn<double> startLat = GeneratedColumn<double>(
    'start_lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startLonMeta = const VerificationMeta(
    'startLon',
  );
  @override
  late final GeneratedColumn<double> startLon = GeneratedColumn<double>(
    'start_lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elevationGainMeta = const VerificationMeta(
    'elevationGain',
  );
  @override
  late final GeneratedColumn<double> elevationGain = GeneratedColumn<double>(
    'elevation_gain',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _autoDetectedMeta = const VerificationMeta(
    'autoDetected',
  );
  @override
  late final GeneratedColumn<bool> autoDetected = GeneratedColumn<bool>(
    'auto_detected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_detected" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityId,
    index,
    startTime,
    endTime,
    startMeters,
    endMeters,
    startLat,
    startLon,
    durationMs,
    elevationGain,
    autoDetected,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loops';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoopRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('index')) {
      context.handle(
        _indexMeta,
        index.isAcceptableOrUnknown(data['index']!, _indexMeta),
      );
    } else if (isInserting) {
      context.missing(_indexMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('start_meters')) {
      context.handle(
        _startMetersMeta,
        startMeters.isAcceptableOrUnknown(
          data['start_meters']!,
          _startMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMetersMeta);
    }
    if (data.containsKey('end_meters')) {
      context.handle(
        _endMetersMeta,
        endMeters.isAcceptableOrUnknown(data['end_meters']!, _endMetersMeta),
      );
    } else if (isInserting) {
      context.missing(_endMetersMeta);
    }
    if (data.containsKey('start_lat')) {
      context.handle(
        _startLatMeta,
        startLat.isAcceptableOrUnknown(data['start_lat']!, _startLatMeta),
      );
    } else if (isInserting) {
      context.missing(_startLatMeta);
    }
    if (data.containsKey('start_lon')) {
      context.handle(
        _startLonMeta,
        startLon.isAcceptableOrUnknown(data['start_lon']!, _startLonMeta),
      );
    } else if (isInserting) {
      context.missing(_startLonMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('elevation_gain')) {
      context.handle(
        _elevationGainMeta,
        elevationGain.isAcceptableOrUnknown(
          data['elevation_gain']!,
          _elevationGainMeta,
        ),
      );
    }
    if (data.containsKey('auto_detected')) {
      context.handle(
        _autoDetectedMeta,
        autoDetected.isAcceptableOrUnknown(
          data['auto_detected']!,
          _autoDetectedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoopRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoopRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      index: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}index'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      )!,
      startMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_meters'],
      )!,
      endMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_meters'],
      )!,
      startLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_lat'],
      )!,
      startLon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_lon'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      elevationGain: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_gain'],
      )!,
      autoDetected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_detected'],
      )!,
    );
  }

  @override
  $LoopsTable createAlias(String alias) {
    return $LoopsTable(attachedDatabase, alias);
  }
}

class LoopRow extends DataClass implements Insertable<LoopRow> {
  final int id;
  final String activityId;
  final int index;
  final DateTime startTime;
  final DateTime endTime;
  final double startMeters;
  final double endMeters;
  final double startLat;
  final double startLon;
  final int durationMs;
  final double elevationGain;
  final bool autoDetected;
  const LoopRow({
    required this.id,
    required this.activityId,
    required this.index,
    required this.startTime,
    required this.endTime,
    required this.startMeters,
    required this.endMeters,
    required this.startLat,
    required this.startLon,
    required this.durationMs,
    required this.elevationGain,
    required this.autoDetected,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity_id'] = Variable<String>(activityId);
    map['index'] = Variable<int>(index);
    map['start_time'] = Variable<DateTime>(startTime);
    map['end_time'] = Variable<DateTime>(endTime);
    map['start_meters'] = Variable<double>(startMeters);
    map['end_meters'] = Variable<double>(endMeters);
    map['start_lat'] = Variable<double>(startLat);
    map['start_lon'] = Variable<double>(startLon);
    map['duration_ms'] = Variable<int>(durationMs);
    map['elevation_gain'] = Variable<double>(elevationGain);
    map['auto_detected'] = Variable<bool>(autoDetected);
    return map;
  }

  LoopsCompanion toCompanion(bool nullToAbsent) {
    return LoopsCompanion(
      id: Value(id),
      activityId: Value(activityId),
      index: Value(index),
      startTime: Value(startTime),
      endTime: Value(endTime),
      startMeters: Value(startMeters),
      endMeters: Value(endMeters),
      startLat: Value(startLat),
      startLon: Value(startLon),
      durationMs: Value(durationMs),
      elevationGain: Value(elevationGain),
      autoDetected: Value(autoDetected),
    );
  }

  factory LoopRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoopRow(
      id: serializer.fromJson<int>(json['id']),
      activityId: serializer.fromJson<String>(json['activityId']),
      index: serializer.fromJson<int>(json['index']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime>(json['endTime']),
      startMeters: serializer.fromJson<double>(json['startMeters']),
      endMeters: serializer.fromJson<double>(json['endMeters']),
      startLat: serializer.fromJson<double>(json['startLat']),
      startLon: serializer.fromJson<double>(json['startLon']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      elevationGain: serializer.fromJson<double>(json['elevationGain']),
      autoDetected: serializer.fromJson<bool>(json['autoDetected']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activityId': serializer.toJson<String>(activityId),
      'index': serializer.toJson<int>(index),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime>(endTime),
      'startMeters': serializer.toJson<double>(startMeters),
      'endMeters': serializer.toJson<double>(endMeters),
      'startLat': serializer.toJson<double>(startLat),
      'startLon': serializer.toJson<double>(startLon),
      'durationMs': serializer.toJson<int>(durationMs),
      'elevationGain': serializer.toJson<double>(elevationGain),
      'autoDetected': serializer.toJson<bool>(autoDetected),
    };
  }

  LoopRow copyWith({
    int? id,
    String? activityId,
    int? index,
    DateTime? startTime,
    DateTime? endTime,
    double? startMeters,
    double? endMeters,
    double? startLat,
    double? startLon,
    int? durationMs,
    double? elevationGain,
    bool? autoDetected,
  }) => LoopRow(
    id: id ?? this.id,
    activityId: activityId ?? this.activityId,
    index: index ?? this.index,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    startMeters: startMeters ?? this.startMeters,
    endMeters: endMeters ?? this.endMeters,
    startLat: startLat ?? this.startLat,
    startLon: startLon ?? this.startLon,
    durationMs: durationMs ?? this.durationMs,
    elevationGain: elevationGain ?? this.elevationGain,
    autoDetected: autoDetected ?? this.autoDetected,
  );
  LoopRow copyWithCompanion(LoopsCompanion data) {
    return LoopRow(
      id: data.id.present ? data.id.value : this.id,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      index: data.index.present ? data.index.value : this.index,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      startMeters: data.startMeters.present
          ? data.startMeters.value
          : this.startMeters,
      endMeters: data.endMeters.present ? data.endMeters.value : this.endMeters,
      startLat: data.startLat.present ? data.startLat.value : this.startLat,
      startLon: data.startLon.present ? data.startLon.value : this.startLon,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      elevationGain: data.elevationGain.present
          ? data.elevationGain.value
          : this.elevationGain,
      autoDetected: data.autoDetected.present
          ? data.autoDetected.value
          : this.autoDetected,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoopRow(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('index: $index, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('startMeters: $startMeters, ')
          ..write('endMeters: $endMeters, ')
          ..write('startLat: $startLat, ')
          ..write('startLon: $startLon, ')
          ..write('durationMs: $durationMs, ')
          ..write('elevationGain: $elevationGain, ')
          ..write('autoDetected: $autoDetected')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activityId,
    index,
    startTime,
    endTime,
    startMeters,
    endMeters,
    startLat,
    startLon,
    durationMs,
    elevationGain,
    autoDetected,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoopRow &&
          other.id == this.id &&
          other.activityId == this.activityId &&
          other.index == this.index &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.startMeters == this.startMeters &&
          other.endMeters == this.endMeters &&
          other.startLat == this.startLat &&
          other.startLon == this.startLon &&
          other.durationMs == this.durationMs &&
          other.elevationGain == this.elevationGain &&
          other.autoDetected == this.autoDetected);
}

class LoopsCompanion extends UpdateCompanion<LoopRow> {
  final Value<int> id;
  final Value<String> activityId;
  final Value<int> index;
  final Value<DateTime> startTime;
  final Value<DateTime> endTime;
  final Value<double> startMeters;
  final Value<double> endMeters;
  final Value<double> startLat;
  final Value<double> startLon;
  final Value<int> durationMs;
  final Value<double> elevationGain;
  final Value<bool> autoDetected;
  const LoopsCompanion({
    this.id = const Value.absent(),
    this.activityId = const Value.absent(),
    this.index = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.startMeters = const Value.absent(),
    this.endMeters = const Value.absent(),
    this.startLat = const Value.absent(),
    this.startLon = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.elevationGain = const Value.absent(),
    this.autoDetected = const Value.absent(),
  });
  LoopsCompanion.insert({
    this.id = const Value.absent(),
    required String activityId,
    required int index,
    required DateTime startTime,
    required DateTime endTime,
    required double startMeters,
    required double endMeters,
    required double startLat,
    required double startLon,
    required int durationMs,
    this.elevationGain = const Value.absent(),
    this.autoDetected = const Value.absent(),
  }) : activityId = Value(activityId),
       index = Value(index),
       startTime = Value(startTime),
       endTime = Value(endTime),
       startMeters = Value(startMeters),
       endMeters = Value(endMeters),
       startLat = Value(startLat),
       startLon = Value(startLon),
       durationMs = Value(durationMs);
  static Insertable<LoopRow> custom({
    Expression<int>? id,
    Expression<String>? activityId,
    Expression<int>? index,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<double>? startMeters,
    Expression<double>? endMeters,
    Expression<double>? startLat,
    Expression<double>? startLon,
    Expression<int>? durationMs,
    Expression<double>? elevationGain,
    Expression<bool>? autoDetected,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityId != null) 'activity_id': activityId,
      if (index != null) 'index': index,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (startMeters != null) 'start_meters': startMeters,
      if (endMeters != null) 'end_meters': endMeters,
      if (startLat != null) 'start_lat': startLat,
      if (startLon != null) 'start_lon': startLon,
      if (durationMs != null) 'duration_ms': durationMs,
      if (elevationGain != null) 'elevation_gain': elevationGain,
      if (autoDetected != null) 'auto_detected': autoDetected,
    });
  }

  LoopsCompanion copyWith({
    Value<int>? id,
    Value<String>? activityId,
    Value<int>? index,
    Value<DateTime>? startTime,
    Value<DateTime>? endTime,
    Value<double>? startMeters,
    Value<double>? endMeters,
    Value<double>? startLat,
    Value<double>? startLon,
    Value<int>? durationMs,
    Value<double>? elevationGain,
    Value<bool>? autoDetected,
  }) {
    return LoopsCompanion(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      index: index ?? this.index,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startMeters: startMeters ?? this.startMeters,
      endMeters: endMeters ?? this.endMeters,
      startLat: startLat ?? this.startLat,
      startLon: startLon ?? this.startLon,
      durationMs: durationMs ?? this.durationMs,
      elevationGain: elevationGain ?? this.elevationGain,
      autoDetected: autoDetected ?? this.autoDetected,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (index.present) {
      map['index'] = Variable<int>(index.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (startMeters.present) {
      map['start_meters'] = Variable<double>(startMeters.value);
    }
    if (endMeters.present) {
      map['end_meters'] = Variable<double>(endMeters.value);
    }
    if (startLat.present) {
      map['start_lat'] = Variable<double>(startLat.value);
    }
    if (startLon.present) {
      map['start_lon'] = Variable<double>(startLon.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (elevationGain.present) {
      map['elevation_gain'] = Variable<double>(elevationGain.value);
    }
    if (autoDetected.present) {
      map['auto_detected'] = Variable<bool>(autoDetected.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoopsCompanion(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('index: $index, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('startMeters: $startMeters, ')
          ..write('endMeters: $endMeters, ')
          ..write('startLat: $startLat, ')
          ..write('startLon: $startLon, ')
          ..write('durationMs: $durationMs, ')
          ..write('elevationGain: $elevationGain, ')
          ..write('autoDetected: $autoDetected')
          ..write(')'))
        .toString();
  }
}

class $MilestonesTable extends Milestones
    with TableInfo<$MilestonesTable, MilestoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _metersMeta = const VerificationMeta('meters');
  @override
  late final GeneratedColumn<double> meters = GeneratedColumn<double>(
    'meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _crossedAtMeta = const VerificationMeta(
    'crossedAt',
  );
  @override
  late final GeneratedColumn<DateTime> crossedAt = GeneratedColumn<DateTime>(
    'crossed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movingMsMeta = const VerificationMeta(
    'movingMs',
  );
  @override
  late final GeneratedColumn<int> movingMs = GeneratedColumn<int>(
    'moving_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paceSecondsPerKmMeta = const VerificationMeta(
    'paceSecondsPerKm',
  );
  @override
  late final GeneratedColumn<double> paceSecondsPerKm = GeneratedColumn<double>(
    'pace_seconds_per_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speedKmhMeta = const VerificationMeta(
    'speedKmh',
  );
  @override
  late final GeneratedColumn<double> speedKmh = GeneratedColumn<double>(
    'speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousBestSecondsMeta =
      const VerificationMeta('previousBestSeconds');
  @override
  late final GeneratedColumn<int> previousBestSeconds = GeneratedColumn<int>(
    'previous_best_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPersonalRecordMeta = const VerificationMeta(
    'isPersonalRecord',
  );
  @override
  late final GeneratedColumn<bool> isPersonalRecord = GeneratedColumn<bool>(
    'is_personal_record',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_personal_record" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityId,
    meters,
    label,
    crossedAt,
    movingMs,
    paceSecondsPerKm,
    speedKmh,
    previousBestSeconds,
    isPersonalRecord,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<MilestoneRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('meters')) {
      context.handle(
        _metersMeta,
        meters.isAcceptableOrUnknown(data['meters']!, _metersMeta),
      );
    } else if (isInserting) {
      context.missing(_metersMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('crossed_at')) {
      context.handle(
        _crossedAtMeta,
        crossedAt.isAcceptableOrUnknown(data['crossed_at']!, _crossedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_crossedAtMeta);
    }
    if (data.containsKey('moving_ms')) {
      context.handle(
        _movingMsMeta,
        movingMs.isAcceptableOrUnknown(data['moving_ms']!, _movingMsMeta),
      );
    } else if (isInserting) {
      context.missing(_movingMsMeta);
    }
    if (data.containsKey('pace_seconds_per_km')) {
      context.handle(
        _paceSecondsPerKmMeta,
        paceSecondsPerKm.isAcceptableOrUnknown(
          data['pace_seconds_per_km']!,
          _paceSecondsPerKmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paceSecondsPerKmMeta);
    }
    if (data.containsKey('speed_kmh')) {
      context.handle(
        _speedKmhMeta,
        speedKmh.isAcceptableOrUnknown(data['speed_kmh']!, _speedKmhMeta),
      );
    } else if (isInserting) {
      context.missing(_speedKmhMeta);
    }
    if (data.containsKey('previous_best_seconds')) {
      context.handle(
        _previousBestSecondsMeta,
        previousBestSeconds.isAcceptableOrUnknown(
          data['previous_best_seconds']!,
          _previousBestSecondsMeta,
        ),
      );
    }
    if (data.containsKey('is_personal_record')) {
      context.handle(
        _isPersonalRecordMeta,
        isPersonalRecord.isAcceptableOrUnknown(
          data['is_personal_record']!,
          _isPersonalRecordMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MilestoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MilestoneRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      meters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}meters'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      crossedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}crossed_at'],
      )!,
      movingMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moving_ms'],
      )!,
      paceSecondsPerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pace_seconds_per_km'],
      )!,
      speedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_kmh'],
      )!,
      previousBestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_best_seconds'],
      ),
      isPersonalRecord: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_personal_record'],
      )!,
    );
  }

  @override
  $MilestonesTable createAlias(String alias) {
    return $MilestonesTable(attachedDatabase, alias);
  }
}

class MilestoneRow extends DataClass implements Insertable<MilestoneRow> {
  final int id;
  final String activityId;
  final double meters;
  final String label;
  final DateTime crossedAt;
  final int movingMs;
  final double paceSecondsPerKm;
  final double speedKmh;
  final int? previousBestSeconds;
  final bool isPersonalRecord;
  const MilestoneRow({
    required this.id,
    required this.activityId,
    required this.meters,
    required this.label,
    required this.crossedAt,
    required this.movingMs,
    required this.paceSecondsPerKm,
    required this.speedKmh,
    this.previousBestSeconds,
    required this.isPersonalRecord,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity_id'] = Variable<String>(activityId);
    map['meters'] = Variable<double>(meters);
    map['label'] = Variable<String>(label);
    map['crossed_at'] = Variable<DateTime>(crossedAt);
    map['moving_ms'] = Variable<int>(movingMs);
    map['pace_seconds_per_km'] = Variable<double>(paceSecondsPerKm);
    map['speed_kmh'] = Variable<double>(speedKmh);
    if (!nullToAbsent || previousBestSeconds != null) {
      map['previous_best_seconds'] = Variable<int>(previousBestSeconds);
    }
    map['is_personal_record'] = Variable<bool>(isPersonalRecord);
    return map;
  }

  MilestonesCompanion toCompanion(bool nullToAbsent) {
    return MilestonesCompanion(
      id: Value(id),
      activityId: Value(activityId),
      meters: Value(meters),
      label: Value(label),
      crossedAt: Value(crossedAt),
      movingMs: Value(movingMs),
      paceSecondsPerKm: Value(paceSecondsPerKm),
      speedKmh: Value(speedKmh),
      previousBestSeconds: previousBestSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(previousBestSeconds),
      isPersonalRecord: Value(isPersonalRecord),
    );
  }

  factory MilestoneRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MilestoneRow(
      id: serializer.fromJson<int>(json['id']),
      activityId: serializer.fromJson<String>(json['activityId']),
      meters: serializer.fromJson<double>(json['meters']),
      label: serializer.fromJson<String>(json['label']),
      crossedAt: serializer.fromJson<DateTime>(json['crossedAt']),
      movingMs: serializer.fromJson<int>(json['movingMs']),
      paceSecondsPerKm: serializer.fromJson<double>(json['paceSecondsPerKm']),
      speedKmh: serializer.fromJson<double>(json['speedKmh']),
      previousBestSeconds: serializer.fromJson<int?>(
        json['previousBestSeconds'],
      ),
      isPersonalRecord: serializer.fromJson<bool>(json['isPersonalRecord']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activityId': serializer.toJson<String>(activityId),
      'meters': serializer.toJson<double>(meters),
      'label': serializer.toJson<String>(label),
      'crossedAt': serializer.toJson<DateTime>(crossedAt),
      'movingMs': serializer.toJson<int>(movingMs),
      'paceSecondsPerKm': serializer.toJson<double>(paceSecondsPerKm),
      'speedKmh': serializer.toJson<double>(speedKmh),
      'previousBestSeconds': serializer.toJson<int?>(previousBestSeconds),
      'isPersonalRecord': serializer.toJson<bool>(isPersonalRecord),
    };
  }

  MilestoneRow copyWith({
    int? id,
    String? activityId,
    double? meters,
    String? label,
    DateTime? crossedAt,
    int? movingMs,
    double? paceSecondsPerKm,
    double? speedKmh,
    Value<int?> previousBestSeconds = const Value.absent(),
    bool? isPersonalRecord,
  }) => MilestoneRow(
    id: id ?? this.id,
    activityId: activityId ?? this.activityId,
    meters: meters ?? this.meters,
    label: label ?? this.label,
    crossedAt: crossedAt ?? this.crossedAt,
    movingMs: movingMs ?? this.movingMs,
    paceSecondsPerKm: paceSecondsPerKm ?? this.paceSecondsPerKm,
    speedKmh: speedKmh ?? this.speedKmh,
    previousBestSeconds: previousBestSeconds.present
        ? previousBestSeconds.value
        : this.previousBestSeconds,
    isPersonalRecord: isPersonalRecord ?? this.isPersonalRecord,
  );
  MilestoneRow copyWithCompanion(MilestonesCompanion data) {
    return MilestoneRow(
      id: data.id.present ? data.id.value : this.id,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      meters: data.meters.present ? data.meters.value : this.meters,
      label: data.label.present ? data.label.value : this.label,
      crossedAt: data.crossedAt.present ? data.crossedAt.value : this.crossedAt,
      movingMs: data.movingMs.present ? data.movingMs.value : this.movingMs,
      paceSecondsPerKm: data.paceSecondsPerKm.present
          ? data.paceSecondsPerKm.value
          : this.paceSecondsPerKm,
      speedKmh: data.speedKmh.present ? data.speedKmh.value : this.speedKmh,
      previousBestSeconds: data.previousBestSeconds.present
          ? data.previousBestSeconds.value
          : this.previousBestSeconds,
      isPersonalRecord: data.isPersonalRecord.present
          ? data.isPersonalRecord.value
          : this.isPersonalRecord,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MilestoneRow(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('meters: $meters, ')
          ..write('label: $label, ')
          ..write('crossedAt: $crossedAt, ')
          ..write('movingMs: $movingMs, ')
          ..write('paceSecondsPerKm: $paceSecondsPerKm, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('previousBestSeconds: $previousBestSeconds, ')
          ..write('isPersonalRecord: $isPersonalRecord')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activityId,
    meters,
    label,
    crossedAt,
    movingMs,
    paceSecondsPerKm,
    speedKmh,
    previousBestSeconds,
    isPersonalRecord,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MilestoneRow &&
          other.id == this.id &&
          other.activityId == this.activityId &&
          other.meters == this.meters &&
          other.label == this.label &&
          other.crossedAt == this.crossedAt &&
          other.movingMs == this.movingMs &&
          other.paceSecondsPerKm == this.paceSecondsPerKm &&
          other.speedKmh == this.speedKmh &&
          other.previousBestSeconds == this.previousBestSeconds &&
          other.isPersonalRecord == this.isPersonalRecord);
}

class MilestonesCompanion extends UpdateCompanion<MilestoneRow> {
  final Value<int> id;
  final Value<String> activityId;
  final Value<double> meters;
  final Value<String> label;
  final Value<DateTime> crossedAt;
  final Value<int> movingMs;
  final Value<double> paceSecondsPerKm;
  final Value<double> speedKmh;
  final Value<int?> previousBestSeconds;
  final Value<bool> isPersonalRecord;
  const MilestonesCompanion({
    this.id = const Value.absent(),
    this.activityId = const Value.absent(),
    this.meters = const Value.absent(),
    this.label = const Value.absent(),
    this.crossedAt = const Value.absent(),
    this.movingMs = const Value.absent(),
    this.paceSecondsPerKm = const Value.absent(),
    this.speedKmh = const Value.absent(),
    this.previousBestSeconds = const Value.absent(),
    this.isPersonalRecord = const Value.absent(),
  });
  MilestonesCompanion.insert({
    this.id = const Value.absent(),
    required String activityId,
    required double meters,
    required String label,
    required DateTime crossedAt,
    required int movingMs,
    required double paceSecondsPerKm,
    required double speedKmh,
    this.previousBestSeconds = const Value.absent(),
    this.isPersonalRecord = const Value.absent(),
  }) : activityId = Value(activityId),
       meters = Value(meters),
       label = Value(label),
       crossedAt = Value(crossedAt),
       movingMs = Value(movingMs),
       paceSecondsPerKm = Value(paceSecondsPerKm),
       speedKmh = Value(speedKmh);
  static Insertable<MilestoneRow> custom({
    Expression<int>? id,
    Expression<String>? activityId,
    Expression<double>? meters,
    Expression<String>? label,
    Expression<DateTime>? crossedAt,
    Expression<int>? movingMs,
    Expression<double>? paceSecondsPerKm,
    Expression<double>? speedKmh,
    Expression<int>? previousBestSeconds,
    Expression<bool>? isPersonalRecord,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityId != null) 'activity_id': activityId,
      if (meters != null) 'meters': meters,
      if (label != null) 'label': label,
      if (crossedAt != null) 'crossed_at': crossedAt,
      if (movingMs != null) 'moving_ms': movingMs,
      if (paceSecondsPerKm != null) 'pace_seconds_per_km': paceSecondsPerKm,
      if (speedKmh != null) 'speed_kmh': speedKmh,
      if (previousBestSeconds != null)
        'previous_best_seconds': previousBestSeconds,
      if (isPersonalRecord != null) 'is_personal_record': isPersonalRecord,
    });
  }

  MilestonesCompanion copyWith({
    Value<int>? id,
    Value<String>? activityId,
    Value<double>? meters,
    Value<String>? label,
    Value<DateTime>? crossedAt,
    Value<int>? movingMs,
    Value<double>? paceSecondsPerKm,
    Value<double>? speedKmh,
    Value<int?>? previousBestSeconds,
    Value<bool>? isPersonalRecord,
  }) {
    return MilestonesCompanion(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      meters: meters ?? this.meters,
      label: label ?? this.label,
      crossedAt: crossedAt ?? this.crossedAt,
      movingMs: movingMs ?? this.movingMs,
      paceSecondsPerKm: paceSecondsPerKm ?? this.paceSecondsPerKm,
      speedKmh: speedKmh ?? this.speedKmh,
      previousBestSeconds: previousBestSeconds ?? this.previousBestSeconds,
      isPersonalRecord: isPersonalRecord ?? this.isPersonalRecord,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (meters.present) {
      map['meters'] = Variable<double>(meters.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (crossedAt.present) {
      map['crossed_at'] = Variable<DateTime>(crossedAt.value);
    }
    if (movingMs.present) {
      map['moving_ms'] = Variable<int>(movingMs.value);
    }
    if (paceSecondsPerKm.present) {
      map['pace_seconds_per_km'] = Variable<double>(paceSecondsPerKm.value);
    }
    if (speedKmh.present) {
      map['speed_kmh'] = Variable<double>(speedKmh.value);
    }
    if (previousBestSeconds.present) {
      map['previous_best_seconds'] = Variable<int>(previousBestSeconds.value);
    }
    if (isPersonalRecord.present) {
      map['is_personal_record'] = Variable<bool>(isPersonalRecord.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilestonesCompanion(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('meters: $meters, ')
          ..write('label: $label, ')
          ..write('crossedAt: $crossedAt, ')
          ..write('movingMs: $movingMs, ')
          ..write('paceSecondsPerKm: $paceSecondsPerKm, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('previousBestSeconds: $previousBestSeconds, ')
          ..write('isPersonalRecord: $isPersonalRecord')
          ..write(')'))
        .toString();
  }
}

class $PersonalRecordsTable extends PersonalRecords
    with TableInfo<$PersonalRecordsTable, PersonalRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestSecondsMeta = const VerificationMeta(
    'bestSeconds',
  );
  @override
  late final GeneratedColumn<int> bestSeconds = GeneratedColumn<int>(
    'best_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _achievedAtMeta = const VerificationMeta(
    'achievedAt',
  );
  @override
  late final GeneratedColumn<DateTime> achievedAt = GeneratedColumn<DateTime>(
    'achieved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousBestSecondsMeta =
      const VerificationMeta('previousBestSeconds');
  @override
  late final GeneratedColumn<int> previousBestSeconds = GeneratedColumn<int>(
    'previous_best_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousAchievedAtMeta =
      const VerificationMeta('previousAchievedAt');
  @override
  late final GeneratedColumn<DateTime> previousAchievedAt =
      GeneratedColumn<DateTime>(
        'previous_achieved_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _startMetersInActivityMeta =
      const VerificationMeta('startMetersInActivity');
  @override
  late final GeneratedColumn<double> startMetersInActivity =
      GeneratedColumn<double>(
        'start_meters_in_activity',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    distanceMeters,
    label,
    bestSeconds,
    achievedAt,
    activityId,
    previousBestSeconds,
    previousAchievedAt,
    startMetersInActivity,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distanceMetersMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('best_seconds')) {
      context.handle(
        _bestSecondsMeta,
        bestSeconds.isAcceptableOrUnknown(
          data['best_seconds']!,
          _bestSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bestSecondsMeta);
    }
    if (data.containsKey('achieved_at')) {
      context.handle(
        _achievedAtMeta,
        achievedAt.isAcceptableOrUnknown(data['achieved_at']!, _achievedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_achievedAtMeta);
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('previous_best_seconds')) {
      context.handle(
        _previousBestSecondsMeta,
        previousBestSeconds.isAcceptableOrUnknown(
          data['previous_best_seconds']!,
          _previousBestSecondsMeta,
        ),
      );
    }
    if (data.containsKey('previous_achieved_at')) {
      context.handle(
        _previousAchievedAtMeta,
        previousAchievedAt.isAcceptableOrUnknown(
          data['previous_achieved_at']!,
          _previousAchievedAtMeta,
        ),
      );
    }
    if (data.containsKey('start_meters_in_activity')) {
      context.handle(
        _startMetersInActivityMeta,
        startMetersInActivity.isAcceptableOrUnknown(
          data['start_meters_in_activity']!,
          _startMetersInActivityMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {distanceMeters},
  ];
  @override
  PersonalRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      bestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_seconds'],
      )!,
      achievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}achieved_at'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      previousBestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_best_seconds'],
      ),
      previousAchievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}previous_achieved_at'],
      ),
      startMetersInActivity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_meters_in_activity'],
      )!,
    );
  }

  @override
  $PersonalRecordsTable createAlias(String alias) {
    return $PersonalRecordsTable(attachedDatabase, alias);
  }
}

class PersonalRecordRow extends DataClass
    implements Insertable<PersonalRecordRow> {
  final int id;
  final double distanceMeters;
  final String label;
  final int bestSeconds;
  final DateTime achievedAt;
  final String activityId;
  final int? previousBestSeconds;
  final DateTime? previousAchievedAt;
  final double startMetersInActivity;
  const PersonalRecordRow({
    required this.id,
    required this.distanceMeters,
    required this.label,
    required this.bestSeconds,
    required this.achievedAt,
    required this.activityId,
    this.previousBestSeconds,
    this.previousAchievedAt,
    required this.startMetersInActivity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['distance_meters'] = Variable<double>(distanceMeters);
    map['label'] = Variable<String>(label);
    map['best_seconds'] = Variable<int>(bestSeconds);
    map['achieved_at'] = Variable<DateTime>(achievedAt);
    map['activity_id'] = Variable<String>(activityId);
    if (!nullToAbsent || previousBestSeconds != null) {
      map['previous_best_seconds'] = Variable<int>(previousBestSeconds);
    }
    if (!nullToAbsent || previousAchievedAt != null) {
      map['previous_achieved_at'] = Variable<DateTime>(previousAchievedAt);
    }
    map['start_meters_in_activity'] = Variable<double>(startMetersInActivity);
    return map;
  }

  PersonalRecordsCompanion toCompanion(bool nullToAbsent) {
    return PersonalRecordsCompanion(
      id: Value(id),
      distanceMeters: Value(distanceMeters),
      label: Value(label),
      bestSeconds: Value(bestSeconds),
      achievedAt: Value(achievedAt),
      activityId: Value(activityId),
      previousBestSeconds: previousBestSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(previousBestSeconds),
      previousAchievedAt: previousAchievedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(previousAchievedAt),
      startMetersInActivity: Value(startMetersInActivity),
    );
  }

  factory PersonalRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalRecordRow(
      id: serializer.fromJson<int>(json['id']),
      distanceMeters: serializer.fromJson<double>(json['distanceMeters']),
      label: serializer.fromJson<String>(json['label']),
      bestSeconds: serializer.fromJson<int>(json['bestSeconds']),
      achievedAt: serializer.fromJson<DateTime>(json['achievedAt']),
      activityId: serializer.fromJson<String>(json['activityId']),
      previousBestSeconds: serializer.fromJson<int?>(
        json['previousBestSeconds'],
      ),
      previousAchievedAt: serializer.fromJson<DateTime?>(
        json['previousAchievedAt'],
      ),
      startMetersInActivity: serializer.fromJson<double>(
        json['startMetersInActivity'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'distanceMeters': serializer.toJson<double>(distanceMeters),
      'label': serializer.toJson<String>(label),
      'bestSeconds': serializer.toJson<int>(bestSeconds),
      'achievedAt': serializer.toJson<DateTime>(achievedAt),
      'activityId': serializer.toJson<String>(activityId),
      'previousBestSeconds': serializer.toJson<int?>(previousBestSeconds),
      'previousAchievedAt': serializer.toJson<DateTime?>(previousAchievedAt),
      'startMetersInActivity': serializer.toJson<double>(startMetersInActivity),
    };
  }

  PersonalRecordRow copyWith({
    int? id,
    double? distanceMeters,
    String? label,
    int? bestSeconds,
    DateTime? achievedAt,
    String? activityId,
    Value<int?> previousBestSeconds = const Value.absent(),
    Value<DateTime?> previousAchievedAt = const Value.absent(),
    double? startMetersInActivity,
  }) => PersonalRecordRow(
    id: id ?? this.id,
    distanceMeters: distanceMeters ?? this.distanceMeters,
    label: label ?? this.label,
    bestSeconds: bestSeconds ?? this.bestSeconds,
    achievedAt: achievedAt ?? this.achievedAt,
    activityId: activityId ?? this.activityId,
    previousBestSeconds: previousBestSeconds.present
        ? previousBestSeconds.value
        : this.previousBestSeconds,
    previousAchievedAt: previousAchievedAt.present
        ? previousAchievedAt.value
        : this.previousAchievedAt,
    startMetersInActivity: startMetersInActivity ?? this.startMetersInActivity,
  );
  PersonalRecordRow copyWithCompanion(PersonalRecordsCompanion data) {
    return PersonalRecordRow(
      id: data.id.present ? data.id.value : this.id,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      label: data.label.present ? data.label.value : this.label,
      bestSeconds: data.bestSeconds.present
          ? data.bestSeconds.value
          : this.bestSeconds,
      achievedAt: data.achievedAt.present
          ? data.achievedAt.value
          : this.achievedAt,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      previousBestSeconds: data.previousBestSeconds.present
          ? data.previousBestSeconds.value
          : this.previousBestSeconds,
      previousAchievedAt: data.previousAchievedAt.present
          ? data.previousAchievedAt.value
          : this.previousAchievedAt,
      startMetersInActivity: data.startMetersInActivity.present
          ? data.startMetersInActivity.value
          : this.startMetersInActivity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalRecordRow(')
          ..write('id: $id, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('label: $label, ')
          ..write('bestSeconds: $bestSeconds, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('activityId: $activityId, ')
          ..write('previousBestSeconds: $previousBestSeconds, ')
          ..write('previousAchievedAt: $previousAchievedAt, ')
          ..write('startMetersInActivity: $startMetersInActivity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    distanceMeters,
    label,
    bestSeconds,
    achievedAt,
    activityId,
    previousBestSeconds,
    previousAchievedAt,
    startMetersInActivity,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalRecordRow &&
          other.id == this.id &&
          other.distanceMeters == this.distanceMeters &&
          other.label == this.label &&
          other.bestSeconds == this.bestSeconds &&
          other.achievedAt == this.achievedAt &&
          other.activityId == this.activityId &&
          other.previousBestSeconds == this.previousBestSeconds &&
          other.previousAchievedAt == this.previousAchievedAt &&
          other.startMetersInActivity == this.startMetersInActivity);
}

class PersonalRecordsCompanion extends UpdateCompanion<PersonalRecordRow> {
  final Value<int> id;
  final Value<double> distanceMeters;
  final Value<String> label;
  final Value<int> bestSeconds;
  final Value<DateTime> achievedAt;
  final Value<String> activityId;
  final Value<int?> previousBestSeconds;
  final Value<DateTime?> previousAchievedAt;
  final Value<double> startMetersInActivity;
  const PersonalRecordsCompanion({
    this.id = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.label = const Value.absent(),
    this.bestSeconds = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.activityId = const Value.absent(),
    this.previousBestSeconds = const Value.absent(),
    this.previousAchievedAt = const Value.absent(),
    this.startMetersInActivity = const Value.absent(),
  });
  PersonalRecordsCompanion.insert({
    this.id = const Value.absent(),
    required double distanceMeters,
    required String label,
    required int bestSeconds,
    required DateTime achievedAt,
    required String activityId,
    this.previousBestSeconds = const Value.absent(),
    this.previousAchievedAt = const Value.absent(),
    this.startMetersInActivity = const Value.absent(),
  }) : distanceMeters = Value(distanceMeters),
       label = Value(label),
       bestSeconds = Value(bestSeconds),
       achievedAt = Value(achievedAt),
       activityId = Value(activityId);
  static Insertable<PersonalRecordRow> custom({
    Expression<int>? id,
    Expression<double>? distanceMeters,
    Expression<String>? label,
    Expression<int>? bestSeconds,
    Expression<DateTime>? achievedAt,
    Expression<String>? activityId,
    Expression<int>? previousBestSeconds,
    Expression<DateTime>? previousAchievedAt,
    Expression<double>? startMetersInActivity,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (label != null) 'label': label,
      if (bestSeconds != null) 'best_seconds': bestSeconds,
      if (achievedAt != null) 'achieved_at': achievedAt,
      if (activityId != null) 'activity_id': activityId,
      if (previousBestSeconds != null)
        'previous_best_seconds': previousBestSeconds,
      if (previousAchievedAt != null)
        'previous_achieved_at': previousAchievedAt,
      if (startMetersInActivity != null)
        'start_meters_in_activity': startMetersInActivity,
    });
  }

  PersonalRecordsCompanion copyWith({
    Value<int>? id,
    Value<double>? distanceMeters,
    Value<String>? label,
    Value<int>? bestSeconds,
    Value<DateTime>? achievedAt,
    Value<String>? activityId,
    Value<int?>? previousBestSeconds,
    Value<DateTime?>? previousAchievedAt,
    Value<double>? startMetersInActivity,
  }) {
    return PersonalRecordsCompanion(
      id: id ?? this.id,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      label: label ?? this.label,
      bestSeconds: bestSeconds ?? this.bestSeconds,
      achievedAt: achievedAt ?? this.achievedAt,
      activityId: activityId ?? this.activityId,
      previousBestSeconds: previousBestSeconds ?? this.previousBestSeconds,
      previousAchievedAt: previousAchievedAt ?? this.previousAchievedAt,
      startMetersInActivity:
          startMetersInActivity ?? this.startMetersInActivity,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (bestSeconds.present) {
      map['best_seconds'] = Variable<int>(bestSeconds.value);
    }
    if (achievedAt.present) {
      map['achieved_at'] = Variable<DateTime>(achievedAt.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (previousBestSeconds.present) {
      map['previous_best_seconds'] = Variable<int>(previousBestSeconds.value);
    }
    if (previousAchievedAt.present) {
      map['previous_achieved_at'] = Variable<DateTime>(
        previousAchievedAt.value,
      );
    }
    if (startMetersInActivity.present) {
      map['start_meters_in_activity'] = Variable<double>(
        startMetersInActivity.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalRecordsCompanion(')
          ..write('id: $id, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('label: $label, ')
          ..write('bestSeconds: $bestSeconds, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('activityId: $activityId, ')
          ..write('previousBestSeconds: $previousBestSeconds, ')
          ..write('previousAchievedAt: $previousAchievedAt, ')
          ..write('startMetersInActivity: $startMetersInActivity')
          ..write(')'))
        .toString();
  }
}

class $PersonalRecordHistoryTable extends PersonalRecordHistory
    with TableInfo<$PersonalRecordHistoryTable, PersonalRecordHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalRecordHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestSecondsMeta = const VerificationMeta(
    'bestSeconds',
  );
  @override
  late final GeneratedColumn<int> bestSeconds = GeneratedColumn<int>(
    'best_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousBestSecondsMeta =
      const VerificationMeta('previousBestSeconds');
  @override
  late final GeneratedColumn<int> previousBestSeconds = GeneratedColumn<int>(
    'previous_best_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _achievedAtMeta = const VerificationMeta(
    'achievedAt',
  );
  @override
  late final GeneratedColumn<DateTime> achievedAt = GeneratedColumn<DateTime>(
    'achieved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _improvementSecondsMeta =
      const VerificationMeta('improvementSeconds');
  @override
  late final GeneratedColumn<int> improvementSeconds = GeneratedColumn<int>(
    'improvement_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    distanceMeters,
    label,
    bestSeconds,
    previousBestSeconds,
    achievedAt,
    activityId,
    improvementSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_record_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalRecordHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distanceMetersMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('best_seconds')) {
      context.handle(
        _bestSecondsMeta,
        bestSeconds.isAcceptableOrUnknown(
          data['best_seconds']!,
          _bestSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bestSecondsMeta);
    }
    if (data.containsKey('previous_best_seconds')) {
      context.handle(
        _previousBestSecondsMeta,
        previousBestSeconds.isAcceptableOrUnknown(
          data['previous_best_seconds']!,
          _previousBestSecondsMeta,
        ),
      );
    }
    if (data.containsKey('achieved_at')) {
      context.handle(
        _achievedAtMeta,
        achievedAt.isAcceptableOrUnknown(data['achieved_at']!, _achievedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_achievedAtMeta);
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('improvement_seconds')) {
      context.handle(
        _improvementSecondsMeta,
        improvementSeconds.isAcceptableOrUnknown(
          data['improvement_seconds']!,
          _improvementSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonalRecordHistoryRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalRecordHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      bestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_seconds'],
      )!,
      previousBestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_best_seconds'],
      ),
      achievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}achieved_at'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      improvementSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}improvement_seconds'],
      ),
    );
  }

  @override
  $PersonalRecordHistoryTable createAlias(String alias) {
    return $PersonalRecordHistoryTable(attachedDatabase, alias);
  }
}

class PersonalRecordHistoryRow extends DataClass
    implements Insertable<PersonalRecordHistoryRow> {
  final int id;
  final double distanceMeters;
  final String label;
  final int bestSeconds;
  final int? previousBestSeconds;
  final DateTime achievedAt;
  final String activityId;
  final int? improvementSeconds;
  const PersonalRecordHistoryRow({
    required this.id,
    required this.distanceMeters,
    required this.label,
    required this.bestSeconds,
    this.previousBestSeconds,
    required this.achievedAt,
    required this.activityId,
    this.improvementSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['distance_meters'] = Variable<double>(distanceMeters);
    map['label'] = Variable<String>(label);
    map['best_seconds'] = Variable<int>(bestSeconds);
    if (!nullToAbsent || previousBestSeconds != null) {
      map['previous_best_seconds'] = Variable<int>(previousBestSeconds);
    }
    map['achieved_at'] = Variable<DateTime>(achievedAt);
    map['activity_id'] = Variable<String>(activityId);
    if (!nullToAbsent || improvementSeconds != null) {
      map['improvement_seconds'] = Variable<int>(improvementSeconds);
    }
    return map;
  }

  PersonalRecordHistoryCompanion toCompanion(bool nullToAbsent) {
    return PersonalRecordHistoryCompanion(
      id: Value(id),
      distanceMeters: Value(distanceMeters),
      label: Value(label),
      bestSeconds: Value(bestSeconds),
      previousBestSeconds: previousBestSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(previousBestSeconds),
      achievedAt: Value(achievedAt),
      activityId: Value(activityId),
      improvementSeconds: improvementSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(improvementSeconds),
    );
  }

  factory PersonalRecordHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalRecordHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      distanceMeters: serializer.fromJson<double>(json['distanceMeters']),
      label: serializer.fromJson<String>(json['label']),
      bestSeconds: serializer.fromJson<int>(json['bestSeconds']),
      previousBestSeconds: serializer.fromJson<int?>(
        json['previousBestSeconds'],
      ),
      achievedAt: serializer.fromJson<DateTime>(json['achievedAt']),
      activityId: serializer.fromJson<String>(json['activityId']),
      improvementSeconds: serializer.fromJson<int?>(json['improvementSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'distanceMeters': serializer.toJson<double>(distanceMeters),
      'label': serializer.toJson<String>(label),
      'bestSeconds': serializer.toJson<int>(bestSeconds),
      'previousBestSeconds': serializer.toJson<int?>(previousBestSeconds),
      'achievedAt': serializer.toJson<DateTime>(achievedAt),
      'activityId': serializer.toJson<String>(activityId),
      'improvementSeconds': serializer.toJson<int?>(improvementSeconds),
    };
  }

  PersonalRecordHistoryRow copyWith({
    int? id,
    double? distanceMeters,
    String? label,
    int? bestSeconds,
    Value<int?> previousBestSeconds = const Value.absent(),
    DateTime? achievedAt,
    String? activityId,
    Value<int?> improvementSeconds = const Value.absent(),
  }) => PersonalRecordHistoryRow(
    id: id ?? this.id,
    distanceMeters: distanceMeters ?? this.distanceMeters,
    label: label ?? this.label,
    bestSeconds: bestSeconds ?? this.bestSeconds,
    previousBestSeconds: previousBestSeconds.present
        ? previousBestSeconds.value
        : this.previousBestSeconds,
    achievedAt: achievedAt ?? this.achievedAt,
    activityId: activityId ?? this.activityId,
    improvementSeconds: improvementSeconds.present
        ? improvementSeconds.value
        : this.improvementSeconds,
  );
  PersonalRecordHistoryRow copyWithCompanion(
    PersonalRecordHistoryCompanion data,
  ) {
    return PersonalRecordHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      label: data.label.present ? data.label.value : this.label,
      bestSeconds: data.bestSeconds.present
          ? data.bestSeconds.value
          : this.bestSeconds,
      previousBestSeconds: data.previousBestSeconds.present
          ? data.previousBestSeconds.value
          : this.previousBestSeconds,
      achievedAt: data.achievedAt.present
          ? data.achievedAt.value
          : this.achievedAt,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      improvementSeconds: data.improvementSeconds.present
          ? data.improvementSeconds.value
          : this.improvementSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalRecordHistoryRow(')
          ..write('id: $id, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('label: $label, ')
          ..write('bestSeconds: $bestSeconds, ')
          ..write('previousBestSeconds: $previousBestSeconds, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('activityId: $activityId, ')
          ..write('improvementSeconds: $improvementSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    distanceMeters,
    label,
    bestSeconds,
    previousBestSeconds,
    achievedAt,
    activityId,
    improvementSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalRecordHistoryRow &&
          other.id == this.id &&
          other.distanceMeters == this.distanceMeters &&
          other.label == this.label &&
          other.bestSeconds == this.bestSeconds &&
          other.previousBestSeconds == this.previousBestSeconds &&
          other.achievedAt == this.achievedAt &&
          other.activityId == this.activityId &&
          other.improvementSeconds == this.improvementSeconds);
}

class PersonalRecordHistoryCompanion
    extends UpdateCompanion<PersonalRecordHistoryRow> {
  final Value<int> id;
  final Value<double> distanceMeters;
  final Value<String> label;
  final Value<int> bestSeconds;
  final Value<int?> previousBestSeconds;
  final Value<DateTime> achievedAt;
  final Value<String> activityId;
  final Value<int?> improvementSeconds;
  const PersonalRecordHistoryCompanion({
    this.id = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.label = const Value.absent(),
    this.bestSeconds = const Value.absent(),
    this.previousBestSeconds = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.activityId = const Value.absent(),
    this.improvementSeconds = const Value.absent(),
  });
  PersonalRecordHistoryCompanion.insert({
    this.id = const Value.absent(),
    required double distanceMeters,
    required String label,
    required int bestSeconds,
    this.previousBestSeconds = const Value.absent(),
    required DateTime achievedAt,
    required String activityId,
    this.improvementSeconds = const Value.absent(),
  }) : distanceMeters = Value(distanceMeters),
       label = Value(label),
       bestSeconds = Value(bestSeconds),
       achievedAt = Value(achievedAt),
       activityId = Value(activityId);
  static Insertable<PersonalRecordHistoryRow> custom({
    Expression<int>? id,
    Expression<double>? distanceMeters,
    Expression<String>? label,
    Expression<int>? bestSeconds,
    Expression<int>? previousBestSeconds,
    Expression<DateTime>? achievedAt,
    Expression<String>? activityId,
    Expression<int>? improvementSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (label != null) 'label': label,
      if (bestSeconds != null) 'best_seconds': bestSeconds,
      if (previousBestSeconds != null)
        'previous_best_seconds': previousBestSeconds,
      if (achievedAt != null) 'achieved_at': achievedAt,
      if (activityId != null) 'activity_id': activityId,
      if (improvementSeconds != null) 'improvement_seconds': improvementSeconds,
    });
  }

  PersonalRecordHistoryCompanion copyWith({
    Value<int>? id,
    Value<double>? distanceMeters,
    Value<String>? label,
    Value<int>? bestSeconds,
    Value<int?>? previousBestSeconds,
    Value<DateTime>? achievedAt,
    Value<String>? activityId,
    Value<int?>? improvementSeconds,
  }) {
    return PersonalRecordHistoryCompanion(
      id: id ?? this.id,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      label: label ?? this.label,
      bestSeconds: bestSeconds ?? this.bestSeconds,
      previousBestSeconds: previousBestSeconds ?? this.previousBestSeconds,
      achievedAt: achievedAt ?? this.achievedAt,
      activityId: activityId ?? this.activityId,
      improvementSeconds: improvementSeconds ?? this.improvementSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (bestSeconds.present) {
      map['best_seconds'] = Variable<int>(bestSeconds.value);
    }
    if (previousBestSeconds.present) {
      map['previous_best_seconds'] = Variable<int>(previousBestSeconds.value);
    }
    if (achievedAt.present) {
      map['achieved_at'] = Variable<DateTime>(achievedAt.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (improvementSeconds.present) {
      map['improvement_seconds'] = Variable<int>(improvementSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalRecordHistoryCompanion(')
          ..write('id: $id, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('label: $label, ')
          ..write('bestSeconds: $bestSeconds, ')
          ..write('previousBestSeconds: $previousBestSeconds, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('activityId: $activityId, ')
          ..write('improvementSeconds: $improvementSeconds')
          ..write(')'))
        .toString();
  }
}

class $BestEffortsTable extends BestEfforts
    with TableInfo<$BestEffortsTable, BestEffortRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BestEffortsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousBestSecondsMeta =
      const VerificationMeta('previousBestSeconds');
  @override
  late final GeneratedColumn<int> previousBestSeconds = GeneratedColumn<int>(
    'previous_best_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityId,
    distanceMeters,
    label,
    seconds,
    rank,
    previousBestSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'best_efforts';
  @override
  VerificationContext validateIntegrity(
    Insertable<BestEffortRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distanceMetersMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    }
    if (data.containsKey('previous_best_seconds')) {
      context.handle(
        _previousBestSecondsMeta,
        previousBestSeconds.isAcceptableOrUnknown(
          data['previous_best_seconds']!,
          _previousBestSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BestEffortRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BestEffortRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      ),
      previousBestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_best_seconds'],
      ),
    );
  }

  @override
  $BestEffortsTable createAlias(String alias) {
    return $BestEffortsTable(attachedDatabase, alias);
  }
}

class BestEffortRow extends DataClass implements Insertable<BestEffortRow> {
  final int id;
  final String activityId;
  final double distanceMeters;
  final String label;
  final int seconds;

  /// 1 = all-time best, 2 = second best, null = outside the top ranks.
  final int? rank;
  final int? previousBestSeconds;
  const BestEffortRow({
    required this.id,
    required this.activityId,
    required this.distanceMeters,
    required this.label,
    required this.seconds,
    this.rank,
    this.previousBestSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity_id'] = Variable<String>(activityId);
    map['distance_meters'] = Variable<double>(distanceMeters);
    map['label'] = Variable<String>(label);
    map['seconds'] = Variable<int>(seconds);
    if (!nullToAbsent || rank != null) {
      map['rank'] = Variable<int>(rank);
    }
    if (!nullToAbsent || previousBestSeconds != null) {
      map['previous_best_seconds'] = Variable<int>(previousBestSeconds);
    }
    return map;
  }

  BestEffortsCompanion toCompanion(bool nullToAbsent) {
    return BestEffortsCompanion(
      id: Value(id),
      activityId: Value(activityId),
      distanceMeters: Value(distanceMeters),
      label: Value(label),
      seconds: Value(seconds),
      rank: rank == null && nullToAbsent ? const Value.absent() : Value(rank),
      previousBestSeconds: previousBestSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(previousBestSeconds),
    );
  }

  factory BestEffortRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BestEffortRow(
      id: serializer.fromJson<int>(json['id']),
      activityId: serializer.fromJson<String>(json['activityId']),
      distanceMeters: serializer.fromJson<double>(json['distanceMeters']),
      label: serializer.fromJson<String>(json['label']),
      seconds: serializer.fromJson<int>(json['seconds']),
      rank: serializer.fromJson<int?>(json['rank']),
      previousBestSeconds: serializer.fromJson<int?>(
        json['previousBestSeconds'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activityId': serializer.toJson<String>(activityId),
      'distanceMeters': serializer.toJson<double>(distanceMeters),
      'label': serializer.toJson<String>(label),
      'seconds': serializer.toJson<int>(seconds),
      'rank': serializer.toJson<int?>(rank),
      'previousBestSeconds': serializer.toJson<int?>(previousBestSeconds),
    };
  }

  BestEffortRow copyWith({
    int? id,
    String? activityId,
    double? distanceMeters,
    String? label,
    int? seconds,
    Value<int?> rank = const Value.absent(),
    Value<int?> previousBestSeconds = const Value.absent(),
  }) => BestEffortRow(
    id: id ?? this.id,
    activityId: activityId ?? this.activityId,
    distanceMeters: distanceMeters ?? this.distanceMeters,
    label: label ?? this.label,
    seconds: seconds ?? this.seconds,
    rank: rank.present ? rank.value : this.rank,
    previousBestSeconds: previousBestSeconds.present
        ? previousBestSeconds.value
        : this.previousBestSeconds,
  );
  BestEffortRow copyWithCompanion(BestEffortsCompanion data) {
    return BestEffortRow(
      id: data.id.present ? data.id.value : this.id,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      label: data.label.present ? data.label.value : this.label,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      rank: data.rank.present ? data.rank.value : this.rank,
      previousBestSeconds: data.previousBestSeconds.present
          ? data.previousBestSeconds.value
          : this.previousBestSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BestEffortRow(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('label: $label, ')
          ..write('seconds: $seconds, ')
          ..write('rank: $rank, ')
          ..write('previousBestSeconds: $previousBestSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activityId,
    distanceMeters,
    label,
    seconds,
    rank,
    previousBestSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BestEffortRow &&
          other.id == this.id &&
          other.activityId == this.activityId &&
          other.distanceMeters == this.distanceMeters &&
          other.label == this.label &&
          other.seconds == this.seconds &&
          other.rank == this.rank &&
          other.previousBestSeconds == this.previousBestSeconds);
}

class BestEffortsCompanion extends UpdateCompanion<BestEffortRow> {
  final Value<int> id;
  final Value<String> activityId;
  final Value<double> distanceMeters;
  final Value<String> label;
  final Value<int> seconds;
  final Value<int?> rank;
  final Value<int?> previousBestSeconds;
  const BestEffortsCompanion({
    this.id = const Value.absent(),
    this.activityId = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.label = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rank = const Value.absent(),
    this.previousBestSeconds = const Value.absent(),
  });
  BestEffortsCompanion.insert({
    this.id = const Value.absent(),
    required String activityId,
    required double distanceMeters,
    required String label,
    required int seconds,
    this.rank = const Value.absent(),
    this.previousBestSeconds = const Value.absent(),
  }) : activityId = Value(activityId),
       distanceMeters = Value(distanceMeters),
       label = Value(label),
       seconds = Value(seconds);
  static Insertable<BestEffortRow> custom({
    Expression<int>? id,
    Expression<String>? activityId,
    Expression<double>? distanceMeters,
    Expression<String>? label,
    Expression<int>? seconds,
    Expression<int>? rank,
    Expression<int>? previousBestSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityId != null) 'activity_id': activityId,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (label != null) 'label': label,
      if (seconds != null) 'seconds': seconds,
      if (rank != null) 'rank': rank,
      if (previousBestSeconds != null)
        'previous_best_seconds': previousBestSeconds,
    });
  }

  BestEffortsCompanion copyWith({
    Value<int>? id,
    Value<String>? activityId,
    Value<double>? distanceMeters,
    Value<String>? label,
    Value<int>? seconds,
    Value<int?>? rank,
    Value<int?>? previousBestSeconds,
  }) {
    return BestEffortsCompanion(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      label: label ?? this.label,
      seconds: seconds ?? this.seconds,
      rank: rank ?? this.rank,
      previousBestSeconds: previousBestSeconds ?? this.previousBestSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (previousBestSeconds.present) {
      map['previous_best_seconds'] = Variable<int>(previousBestSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BestEffortsCompanion(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('label: $label, ')
          ..write('seconds: $seconds, ')
          ..write('rank: $rank, ')
          ..write('previousBestSeconds: $previousBestSeconds')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsTable extends UserSettings
    with TableInfo<$UserSettingsTable, UserSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  UserSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $UserSettingsTable createAlias(String alias) {
    return $UserSettingsTable(attachedDatabase, alias);
  }
}

class UserSettingRow extends DataClass implements Insertable<UserSettingRow> {
  final String key;
  final String value;
  const UserSettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory UserSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  UserSettingRow copyWith({String? key, String? value}) =>
      UserSettingRow(key: key ?? this.key, value: value ?? this.value);
  UserSettingRow copyWithCompanion(UserSettingsCompanion data) {
    return UserSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class UserSettingsCompanion extends UpdateCompanion<UserSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const UserSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<UserSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return UserSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GearTable extends Gear with TableInfo<$GearTable, GearRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GearTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('shoe'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startingMetersMeta = const VerificationMeta(
    'startingMeters',
  );
  @override
  late final GeneratedColumn<double> startingMeters = GeneratedColumn<double>(
    'starting_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _alertMetersMeta = const VerificationMeta(
    'alertMeters',
  );
  @override
  late final GeneratedColumn<double> alertMeters = GeneratedColumn<double>(
    'alert_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(700000),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _retiredAtMeta = const VerificationMeta(
    'retiredAt',
  );
  @override
  late final GeneratedColumn<DateTime> retiredAt = GeneratedColumn<DateTime>(
    'retired_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    name,
    brand,
    model,
    startingMeters,
    alertMeters,
    isDefault,
    retiredAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gear';
  @override
  VerificationContext validateIntegrity(
    Insertable<GearRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('starting_meters')) {
      context.handle(
        _startingMetersMeta,
        startingMeters.isAcceptableOrUnknown(
          data['starting_meters']!,
          _startingMetersMeta,
        ),
      );
    }
    if (data.containsKey('alert_meters')) {
      context.handle(
        _alertMetersMeta,
        alertMeters.isAcceptableOrUnknown(
          data['alert_meters']!,
          _alertMetersMeta,
        ),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('retired_at')) {
      context.handle(
        _retiredAtMeta,
        retiredAt.isAcceptableOrUnknown(data['retired_at']!, _retiredAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GearRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GearRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      startingMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}starting_meters'],
      )!,
      alertMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}alert_meters'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      retiredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}retired_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GearTable createAlias(String alias) {
    return $GearTable(attachedDatabase, alias);
  }
}

class GearRow extends DataClass implements Insertable<GearRow> {
  final String id;
  final String kind;
  final String name;
  final String? brand;
  final String? model;

  /// Distance already on the shoe before it was added to the app.
  final double startingMeters;

  /// Distance at which to suggest replacing it (default 700 km).
  final double alertMeters;
  final bool isDefault;
  final DateTime? retiredAt;
  final DateTime createdAt;
  const GearRow({
    required this.id,
    required this.kind,
    required this.name,
    this.brand,
    this.model,
    required this.startingMeters,
    required this.alertMeters,
    required this.isDefault,
    this.retiredAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    map['starting_meters'] = Variable<double>(startingMeters);
    map['alert_meters'] = Variable<double>(alertMeters);
    map['is_default'] = Variable<bool>(isDefault);
    if (!nullToAbsent || retiredAt != null) {
      map['retired_at'] = Variable<DateTime>(retiredAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  GearCompanion toCompanion(bool nullToAbsent) {
    return GearCompanion(
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      startingMeters: Value(startingMeters),
      alertMeters: Value(alertMeters),
      isDefault: Value(isDefault),
      retiredAt: retiredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(retiredAt),
      createdAt: Value(createdAt),
    );
  }

  factory GearRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GearRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      model: serializer.fromJson<String?>(json['model']),
      startingMeters: serializer.fromJson<double>(json['startingMeters']),
      alertMeters: serializer.fromJson<double>(json['alertMeters']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      retiredAt: serializer.fromJson<DateTime?>(json['retiredAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'model': serializer.toJson<String?>(model),
      'startingMeters': serializer.toJson<double>(startingMeters),
      'alertMeters': serializer.toJson<double>(alertMeters),
      'isDefault': serializer.toJson<bool>(isDefault),
      'retiredAt': serializer.toJson<DateTime?>(retiredAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  GearRow copyWith({
    String? id,
    String? kind,
    String? name,
    Value<String?> brand = const Value.absent(),
    Value<String?> model = const Value.absent(),
    double? startingMeters,
    double? alertMeters,
    bool? isDefault,
    Value<DateTime?> retiredAt = const Value.absent(),
    DateTime? createdAt,
  }) => GearRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    model: model.present ? model.value : this.model,
    startingMeters: startingMeters ?? this.startingMeters,
    alertMeters: alertMeters ?? this.alertMeters,
    isDefault: isDefault ?? this.isDefault,
    retiredAt: retiredAt.present ? retiredAt.value : this.retiredAt,
    createdAt: createdAt ?? this.createdAt,
  );
  GearRow copyWithCompanion(GearCompanion data) {
    return GearRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      model: data.model.present ? data.model.value : this.model,
      startingMeters: data.startingMeters.present
          ? data.startingMeters.value
          : this.startingMeters,
      alertMeters: data.alertMeters.present
          ? data.alertMeters.value
          : this.alertMeters,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      retiredAt: data.retiredAt.present ? data.retiredAt.value : this.retiredAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GearRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('startingMeters: $startingMeters, ')
          ..write('alertMeters: $alertMeters, ')
          ..write('isDefault: $isDefault, ')
          ..write('retiredAt: $retiredAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    name,
    brand,
    model,
    startingMeters,
    alertMeters,
    isDefault,
    retiredAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GearRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.model == this.model &&
          other.startingMeters == this.startingMeters &&
          other.alertMeters == this.alertMeters &&
          other.isDefault == this.isDefault &&
          other.retiredAt == this.retiredAt &&
          other.createdAt == this.createdAt);
}

class GearCompanion extends UpdateCompanion<GearRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<String?> brand;
  final Value<String?> model;
  final Value<double> startingMeters;
  final Value<double> alertMeters;
  final Value<bool> isDefault;
  final Value<DateTime?> retiredAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const GearCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.model = const Value.absent(),
    this.startingMeters = const Value.absent(),
    this.alertMeters = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.retiredAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GearCompanion.insert({
    required String id,
    this.kind = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    this.model = const Value.absent(),
    this.startingMeters = const Value.absent(),
    this.alertMeters = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.retiredAt = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<GearRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? model,
    Expression<double>? startingMeters,
    Expression<double>? alertMeters,
    Expression<bool>? isDefault,
    Expression<DateTime>? retiredAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
      if (startingMeters != null) 'starting_meters': startingMeters,
      if (alertMeters != null) 'alert_meters': alertMeters,
      if (isDefault != null) 'is_default': isDefault,
      if (retiredAt != null) 'retired_at': retiredAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GearCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<String?>? brand,
    Value<String?>? model,
    Value<double>? startingMeters,
    Value<double>? alertMeters,
    Value<bool>? isDefault,
    Value<DateTime?>? retiredAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return GearCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      startingMeters: startingMeters ?? this.startingMeters,
      alertMeters: alertMeters ?? this.alertMeters,
      isDefault: isDefault ?? this.isDefault,
      retiredAt: retiredAt ?? this.retiredAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (startingMeters.present) {
      map['starting_meters'] = Variable<double>(startingMeters.value);
    }
    if (alertMeters.present) {
      map['alert_meters'] = Variable<double>(alertMeters.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (retiredAt.present) {
      map['retired_at'] = Variable<DateTime>(retiredAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GearCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('startingMeters: $startingMeters, ')
          ..write('alertMeters: $alertMeters, ')
          ..write('isDefault: $isDefault, ')
          ..write('retiredAt: $retiredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivityPhotosTable extends ActivityPhotos
    with TableInfo<$ActivityPhotosTable, ActivityPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityId,
    path,
    addedAt,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityPhotoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ActivityPhotosTable createAlias(String alias) {
    return $ActivityPhotosTable(attachedDatabase, alias);
  }
}

class ActivityPhotoRow extends DataClass
    implements Insertable<ActivityPhotoRow> {
  final String id;
  final String activityId;
  final String path;
  final DateTime addedAt;
  final int sortOrder;
  const ActivityPhotoRow({
    required this.id,
    required this.activityId,
    required this.path,
    required this.addedAt,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['activity_id'] = Variable<String>(activityId);
    map['path'] = Variable<String>(path);
    map['added_at'] = Variable<DateTime>(addedAt);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ActivityPhotosCompanion toCompanion(bool nullToAbsent) {
    return ActivityPhotosCompanion(
      id: Value(id),
      activityId: Value(activityId),
      path: Value(path),
      addedAt: Value(addedAt),
      sortOrder: Value(sortOrder),
    );
  }

  factory ActivityPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityPhotoRow(
      id: serializer.fromJson<String>(json['id']),
      activityId: serializer.fromJson<String>(json['activityId']),
      path: serializer.fromJson<String>(json['path']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'activityId': serializer.toJson<String>(activityId),
      'path': serializer.toJson<String>(path),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ActivityPhotoRow copyWith({
    String? id,
    String? activityId,
    String? path,
    DateTime? addedAt,
    int? sortOrder,
  }) => ActivityPhotoRow(
    id: id ?? this.id,
    activityId: activityId ?? this.activityId,
    path: path ?? this.path,
    addedAt: addedAt ?? this.addedAt,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  ActivityPhotoRow copyWithCompanion(ActivityPhotosCompanion data) {
    return ActivityPhotoRow(
      id: data.id.present ? data.id.value : this.id,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      path: data.path.present ? data.path.value : this.path,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityPhotoRow(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('path: $path, ')
          ..write('addedAt: $addedAt, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, activityId, path, addedAt, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityPhotoRow &&
          other.id == this.id &&
          other.activityId == this.activityId &&
          other.path == this.path &&
          other.addedAt == this.addedAt &&
          other.sortOrder == this.sortOrder);
}

class ActivityPhotosCompanion extends UpdateCompanion<ActivityPhotoRow> {
  final Value<String> id;
  final Value<String> activityId;
  final Value<String> path;
  final Value<DateTime> addedAt;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const ActivityPhotosCompanion({
    this.id = const Value.absent(),
    this.activityId = const Value.absent(),
    this.path = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivityPhotosCompanion.insert({
    required String id,
    required String activityId,
    required String path,
    required DateTime addedAt,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       activityId = Value(activityId),
       path = Value(path),
       addedAt = Value(addedAt);
  static Insertable<ActivityPhotoRow> custom({
    Expression<String>? id,
    Expression<String>? activityId,
    Expression<String>? path,
    Expression<DateTime>? addedAt,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityId != null) 'activity_id': activityId,
      if (path != null) 'path': path,
      if (addedAt != null) 'added_at': addedAt,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivityPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? activityId,
    Value<String>? path,
    Value<DateTime>? addedAt,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return ActivityPhotosCompanion(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      path: path ?? this.path,
      addedAt: addedAt ?? this.addedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityPhotosCompanion(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('path: $path, ')
          ..write('addedAt: $addedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SegmentsTable extends Segments
    with TableInfo<$SegmentsTable, SegmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SegmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pointsJsonMeta = const VerificationMeta(
    'pointsJson',
  );
  @override
  late final GeneratedColumn<String> pointsJson = GeneratedColumn<String>(
    'points_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    distanceMeters,
    pointsJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'segments';
  @override
  VerificationContext validateIntegrity(
    Insertable<SegmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distanceMetersMeta);
    }
    if (data.containsKey('points_json')) {
      context.handle(
        _pointsJsonMeta,
        pointsJson.isAcceptableOrUnknown(data['points_json']!, _pointsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SegmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SegmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      )!,
      pointsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}points_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SegmentsTable createAlias(String alias) {
    return $SegmentsTable(attachedDatabase, alias);
  }
}

class SegmentRow extends DataClass implements Insertable<SegmentRow> {
  final String id;
  final String name;
  final double distanceMeters;

  /// `[[lat, lon], …]`, a point about every 10 m.
  final String pointsJson;
  final DateTime createdAt;
  const SegmentRow({
    required this.id,
    required this.name,
    required this.distanceMeters,
    required this.pointsJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['distance_meters'] = Variable<double>(distanceMeters);
    map['points_json'] = Variable<String>(pointsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SegmentsCompanion toCompanion(bool nullToAbsent) {
    return SegmentsCompanion(
      id: Value(id),
      name: Value(name),
      distanceMeters: Value(distanceMeters),
      pointsJson: Value(pointsJson),
      createdAt: Value(createdAt),
    );
  }

  factory SegmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SegmentRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      distanceMeters: serializer.fromJson<double>(json['distanceMeters']),
      pointsJson: serializer.fromJson<String>(json['pointsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'distanceMeters': serializer.toJson<double>(distanceMeters),
      'pointsJson': serializer.toJson<String>(pointsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SegmentRow copyWith({
    String? id,
    String? name,
    double? distanceMeters,
    String? pointsJson,
    DateTime? createdAt,
  }) => SegmentRow(
    id: id ?? this.id,
    name: name ?? this.name,
    distanceMeters: distanceMeters ?? this.distanceMeters,
    pointsJson: pointsJson ?? this.pointsJson,
    createdAt: createdAt ?? this.createdAt,
  );
  SegmentRow copyWithCompanion(SegmentsCompanion data) {
    return SegmentRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      pointsJson: data.pointsJson.present
          ? data.pointsJson.value
          : this.pointsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SegmentRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('pointsJson: $pointsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, distanceMeters, pointsJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SegmentRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.distanceMeters == this.distanceMeters &&
          other.pointsJson == this.pointsJson &&
          other.createdAt == this.createdAt);
}

class SegmentsCompanion extends UpdateCompanion<SegmentRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> distanceMeters;
  final Value<String> pointsJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SegmentsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.pointsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SegmentsCompanion.insert({
    required String id,
    required String name,
    required double distanceMeters,
    required String pointsJson,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       distanceMeters = Value(distanceMeters),
       pointsJson = Value(pointsJson),
       createdAt = Value(createdAt);
  static Insertable<SegmentRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? distanceMeters,
    Expression<String>? pointsJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (pointsJson != null) 'points_json': pointsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SegmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double>? distanceMeters,
    Value<String>? pointsJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SegmentsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      pointsJson: pointsJson ?? this.pointsJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (pointsJson.present) {
      map['points_json'] = Variable<String>(pointsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SegmentsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('pointsJson: $pointsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SegmentEffortsTable extends SegmentEfforts
    with TableInfo<$SegmentEffortsTable, SegmentEffortRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SegmentEffortsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _segmentIdMeta = const VerificationMeta(
    'segmentId',
  );
  @override
  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES segments(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMetersMeta = const VerificationMeta(
    'startMeters',
  );
  @override
  late final GeneratedColumn<double> startMeters = GeneratedColumn<double>(
    'start_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMetersMeta = const VerificationMeta(
    'endMeters',
  );
  @override
  late final GeneratedColumn<double> endMeters = GeneratedColumn<double>(
    'end_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    segmentId,
    activityId,
    startTime,
    elapsedMs,
    startMeters,
    endMeters,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'segment_efforts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SegmentEffortRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('segment_id')) {
      context.handle(
        _segmentIdMeta,
        segmentId.isAcceptableOrUnknown(data['segment_id']!, _segmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_segmentIdMeta);
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_elapsedMsMeta);
    }
    if (data.containsKey('start_meters')) {
      context.handle(
        _startMetersMeta,
        startMeters.isAcceptableOrUnknown(
          data['start_meters']!,
          _startMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMetersMeta);
    }
    if (data.containsKey('end_meters')) {
      context.handle(
        _endMetersMeta,
        endMeters.isAcceptableOrUnknown(data['end_meters']!, _endMetersMeta),
      );
    } else if (isInserting) {
      context.missing(_endMetersMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SegmentEffortRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SegmentEffortRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      )!,
      startMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_meters'],
      )!,
      endMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_meters'],
      )!,
    );
  }

  @override
  $SegmentEffortsTable createAlias(String alias) {
    return $SegmentEffortsTable(attachedDatabase, alias);
  }
}

class SegmentEffortRecord extends DataClass
    implements Insertable<SegmentEffortRecord> {
  final int id;
  final String segmentId;
  final String activityId;
  final DateTime startTime;
  final int elapsedMs;
  final double startMeters;
  final double endMeters;
  const SegmentEffortRecord({
    required this.id,
    required this.segmentId,
    required this.activityId,
    required this.startTime,
    required this.elapsedMs,
    required this.startMeters,
    required this.endMeters,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['segment_id'] = Variable<String>(segmentId);
    map['activity_id'] = Variable<String>(activityId);
    map['start_time'] = Variable<DateTime>(startTime);
    map['elapsed_ms'] = Variable<int>(elapsedMs);
    map['start_meters'] = Variable<double>(startMeters);
    map['end_meters'] = Variable<double>(endMeters);
    return map;
  }

  SegmentEffortsCompanion toCompanion(bool nullToAbsent) {
    return SegmentEffortsCompanion(
      id: Value(id),
      segmentId: Value(segmentId),
      activityId: Value(activityId),
      startTime: Value(startTime),
      elapsedMs: Value(elapsedMs),
      startMeters: Value(startMeters),
      endMeters: Value(endMeters),
    );
  }

  factory SegmentEffortRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SegmentEffortRecord(
      id: serializer.fromJson<int>(json['id']),
      segmentId: serializer.fromJson<String>(json['segmentId']),
      activityId: serializer.fromJson<String>(json['activityId']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      elapsedMs: serializer.fromJson<int>(json['elapsedMs']),
      startMeters: serializer.fromJson<double>(json['startMeters']),
      endMeters: serializer.fromJson<double>(json['endMeters']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'segmentId': serializer.toJson<String>(segmentId),
      'activityId': serializer.toJson<String>(activityId),
      'startTime': serializer.toJson<DateTime>(startTime),
      'elapsedMs': serializer.toJson<int>(elapsedMs),
      'startMeters': serializer.toJson<double>(startMeters),
      'endMeters': serializer.toJson<double>(endMeters),
    };
  }

  SegmentEffortRecord copyWith({
    int? id,
    String? segmentId,
    String? activityId,
    DateTime? startTime,
    int? elapsedMs,
    double? startMeters,
    double? endMeters,
  }) => SegmentEffortRecord(
    id: id ?? this.id,
    segmentId: segmentId ?? this.segmentId,
    activityId: activityId ?? this.activityId,
    startTime: startTime ?? this.startTime,
    elapsedMs: elapsedMs ?? this.elapsedMs,
    startMeters: startMeters ?? this.startMeters,
    endMeters: endMeters ?? this.endMeters,
  );
  SegmentEffortRecord copyWithCompanion(SegmentEffortsCompanion data) {
    return SegmentEffortRecord(
      id: data.id.present ? data.id.value : this.id,
      segmentId: data.segmentId.present ? data.segmentId.value : this.segmentId,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      startMeters: data.startMeters.present
          ? data.startMeters.value
          : this.startMeters,
      endMeters: data.endMeters.present ? data.endMeters.value : this.endMeters,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SegmentEffortRecord(')
          ..write('id: $id, ')
          ..write('segmentId: $segmentId, ')
          ..write('activityId: $activityId, ')
          ..write('startTime: $startTime, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('startMeters: $startMeters, ')
          ..write('endMeters: $endMeters')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    segmentId,
    activityId,
    startTime,
    elapsedMs,
    startMeters,
    endMeters,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SegmentEffortRecord &&
          other.id == this.id &&
          other.segmentId == this.segmentId &&
          other.activityId == this.activityId &&
          other.startTime == this.startTime &&
          other.elapsedMs == this.elapsedMs &&
          other.startMeters == this.startMeters &&
          other.endMeters == this.endMeters);
}

class SegmentEffortsCompanion extends UpdateCompanion<SegmentEffortRecord> {
  final Value<int> id;
  final Value<String> segmentId;
  final Value<String> activityId;
  final Value<DateTime> startTime;
  final Value<int> elapsedMs;
  final Value<double> startMeters;
  final Value<double> endMeters;
  const SegmentEffortsCompanion({
    this.id = const Value.absent(),
    this.segmentId = const Value.absent(),
    this.activityId = const Value.absent(),
    this.startTime = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.startMeters = const Value.absent(),
    this.endMeters = const Value.absent(),
  });
  SegmentEffortsCompanion.insert({
    this.id = const Value.absent(),
    required String segmentId,
    required String activityId,
    required DateTime startTime,
    required int elapsedMs,
    required double startMeters,
    required double endMeters,
  }) : segmentId = Value(segmentId),
       activityId = Value(activityId),
       startTime = Value(startTime),
       elapsedMs = Value(elapsedMs),
       startMeters = Value(startMeters),
       endMeters = Value(endMeters);
  static Insertable<SegmentEffortRecord> custom({
    Expression<int>? id,
    Expression<String>? segmentId,
    Expression<String>? activityId,
    Expression<DateTime>? startTime,
    Expression<int>? elapsedMs,
    Expression<double>? startMeters,
    Expression<double>? endMeters,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (segmentId != null) 'segment_id': segmentId,
      if (activityId != null) 'activity_id': activityId,
      if (startTime != null) 'start_time': startTime,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (startMeters != null) 'start_meters': startMeters,
      if (endMeters != null) 'end_meters': endMeters,
    });
  }

  SegmentEffortsCompanion copyWith({
    Value<int>? id,
    Value<String>? segmentId,
    Value<String>? activityId,
    Value<DateTime>? startTime,
    Value<int>? elapsedMs,
    Value<double>? startMeters,
    Value<double>? endMeters,
  }) {
    return SegmentEffortsCompanion(
      id: id ?? this.id,
      segmentId: segmentId ?? this.segmentId,
      activityId: activityId ?? this.activityId,
      startTime: startTime ?? this.startTime,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      startMeters: startMeters ?? this.startMeters,
      endMeters: endMeters ?? this.endMeters,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (segmentId.present) {
      map['segment_id'] = Variable<String>(segmentId.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (startMeters.present) {
      map['start_meters'] = Variable<double>(startMeters.value);
    }
    if (endMeters.present) {
      map['end_meters'] = Variable<double>(endMeters.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SegmentEffortsCompanion(')
          ..write('id: $id, ')
          ..write('segmentId: $segmentId, ')
          ..write('activityId: $activityId, ')
          ..write('startTime: $startTime, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('startMeters: $startMeters, ')
          ..write('endMeters: $endMeters')
          ..write(')'))
        .toString();
  }
}

class $RoutesTable extends Routes with TableInfo<$RoutesTable, RouteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elevationGainMeta = const VerificationMeta(
    'elevationGain',
  );
  @override
  late final GeneratedColumn<double> elevationGain = GeneratedColumn<double>(
    'elevation_gain',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pointsJsonMeta = const VerificationMeta(
    'pointsJson',
  );
  @override
  late final GeneratedColumn<String> pointsJson = GeneratedColumn<String>(
    'points_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elevationsJsonMeta = const VerificationMeta(
    'elevationsJson',
  );
  @override
  late final GeneratedColumn<String> elevationsJson = GeneratedColumn<String>(
    'elevations_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceActivityIdMeta = const VerificationMeta(
    'sourceActivityId',
  );
  @override
  late final GeneratedColumn<String> sourceActivityId = GeneratedColumn<String>(
    'source_activity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    distanceMeters,
    elevationGain,
    pointsJson,
    elevationsJson,
    sourceActivityId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RouteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distanceMetersMeta);
    }
    if (data.containsKey('elevation_gain')) {
      context.handle(
        _elevationGainMeta,
        elevationGain.isAcceptableOrUnknown(
          data['elevation_gain']!,
          _elevationGainMeta,
        ),
      );
    }
    if (data.containsKey('points_json')) {
      context.handle(
        _pointsJsonMeta,
        pointsJson.isAcceptableOrUnknown(data['points_json']!, _pointsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsJsonMeta);
    }
    if (data.containsKey('elevations_json')) {
      context.handle(
        _elevationsJsonMeta,
        elevationsJson.isAcceptableOrUnknown(
          data['elevations_json']!,
          _elevationsJsonMeta,
        ),
      );
    }
    if (data.containsKey('source_activity_id')) {
      context.handle(
        _sourceActivityIdMeta,
        sourceActivityId.isAcceptableOrUnknown(
          data['source_activity_id']!,
          _sourceActivityIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RouteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RouteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      )!,
      elevationGain: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_gain'],
      ),
      pointsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}points_json'],
      )!,
      elevationsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}elevations_json'],
      ),
      sourceActivityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_activity_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RoutesTable createAlias(String alias) {
    return $RoutesTable(attachedDatabase, alias);
  }
}

class RouteRow extends DataClass implements Insertable<RouteRow> {
  final String id;
  final String name;
  final double distanceMeters;

  /// Total climb in metres; null when unknown (drawn offline).
  final double? elevationGain;

  /// `[[lat, lon], …]`, a point about every 10 m.
  final String pointsJson;

  /// Height per point, when known (routes from activities).
  final String? elevationsJson;
  final String? sourceActivityId;
  final DateTime createdAt;
  const RouteRow({
    required this.id,
    required this.name,
    required this.distanceMeters,
    this.elevationGain,
    required this.pointsJson,
    this.elevationsJson,
    this.sourceActivityId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['distance_meters'] = Variable<double>(distanceMeters);
    if (!nullToAbsent || elevationGain != null) {
      map['elevation_gain'] = Variable<double>(elevationGain);
    }
    map['points_json'] = Variable<String>(pointsJson);
    if (!nullToAbsent || elevationsJson != null) {
      map['elevations_json'] = Variable<String>(elevationsJson);
    }
    if (!nullToAbsent || sourceActivityId != null) {
      map['source_activity_id'] = Variable<String>(sourceActivityId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RoutesCompanion toCompanion(bool nullToAbsent) {
    return RoutesCompanion(
      id: Value(id),
      name: Value(name),
      distanceMeters: Value(distanceMeters),
      elevationGain: elevationGain == null && nullToAbsent
          ? const Value.absent()
          : Value(elevationGain),
      pointsJson: Value(pointsJson),
      elevationsJson: elevationsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(elevationsJson),
      sourceActivityId: sourceActivityId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceActivityId),
      createdAt: Value(createdAt),
    );
  }

  factory RouteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RouteRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      distanceMeters: serializer.fromJson<double>(json['distanceMeters']),
      elevationGain: serializer.fromJson<double?>(json['elevationGain']),
      pointsJson: serializer.fromJson<String>(json['pointsJson']),
      elevationsJson: serializer.fromJson<String?>(json['elevationsJson']),
      sourceActivityId: serializer.fromJson<String?>(json['sourceActivityId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'distanceMeters': serializer.toJson<double>(distanceMeters),
      'elevationGain': serializer.toJson<double?>(elevationGain),
      'pointsJson': serializer.toJson<String>(pointsJson),
      'elevationsJson': serializer.toJson<String?>(elevationsJson),
      'sourceActivityId': serializer.toJson<String?>(sourceActivityId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RouteRow copyWith({
    String? id,
    String? name,
    double? distanceMeters,
    Value<double?> elevationGain = const Value.absent(),
    String? pointsJson,
    Value<String?> elevationsJson = const Value.absent(),
    Value<String?> sourceActivityId = const Value.absent(),
    DateTime? createdAt,
  }) => RouteRow(
    id: id ?? this.id,
    name: name ?? this.name,
    distanceMeters: distanceMeters ?? this.distanceMeters,
    elevationGain: elevationGain.present
        ? elevationGain.value
        : this.elevationGain,
    pointsJson: pointsJson ?? this.pointsJson,
    elevationsJson: elevationsJson.present
        ? elevationsJson.value
        : this.elevationsJson,
    sourceActivityId: sourceActivityId.present
        ? sourceActivityId.value
        : this.sourceActivityId,
    createdAt: createdAt ?? this.createdAt,
  );
  RouteRow copyWithCompanion(RoutesCompanion data) {
    return RouteRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      elevationGain: data.elevationGain.present
          ? data.elevationGain.value
          : this.elevationGain,
      pointsJson: data.pointsJson.present
          ? data.pointsJson.value
          : this.pointsJson,
      elevationsJson: data.elevationsJson.present
          ? data.elevationsJson.value
          : this.elevationsJson,
      sourceActivityId: data.sourceActivityId.present
          ? data.sourceActivityId.value
          : this.sourceActivityId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RouteRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('elevationGain: $elevationGain, ')
          ..write('pointsJson: $pointsJson, ')
          ..write('elevationsJson: $elevationsJson, ')
          ..write('sourceActivityId: $sourceActivityId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    distanceMeters,
    elevationGain,
    pointsJson,
    elevationsJson,
    sourceActivityId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RouteRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.distanceMeters == this.distanceMeters &&
          other.elevationGain == this.elevationGain &&
          other.pointsJson == this.pointsJson &&
          other.elevationsJson == this.elevationsJson &&
          other.sourceActivityId == this.sourceActivityId &&
          other.createdAt == this.createdAt);
}

class RoutesCompanion extends UpdateCompanion<RouteRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> distanceMeters;
  final Value<double?> elevationGain;
  final Value<String> pointsJson;
  final Value<String?> elevationsJson;
  final Value<String?> sourceActivityId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const RoutesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.elevationGain = const Value.absent(),
    this.pointsJson = const Value.absent(),
    this.elevationsJson = const Value.absent(),
    this.sourceActivityId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutesCompanion.insert({
    required String id,
    required String name,
    required double distanceMeters,
    this.elevationGain = const Value.absent(),
    required String pointsJson,
    this.elevationsJson = const Value.absent(),
    this.sourceActivityId = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       distanceMeters = Value(distanceMeters),
       pointsJson = Value(pointsJson),
       createdAt = Value(createdAt);
  static Insertable<RouteRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? distanceMeters,
    Expression<double>? elevationGain,
    Expression<String>? pointsJson,
    Expression<String>? elevationsJson,
    Expression<String>? sourceActivityId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (elevationGain != null) 'elevation_gain': elevationGain,
      if (pointsJson != null) 'points_json': pointsJson,
      if (elevationsJson != null) 'elevations_json': elevationsJson,
      if (sourceActivityId != null) 'source_activity_id': sourceActivityId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double>? distanceMeters,
    Value<double?>? elevationGain,
    Value<String>? pointsJson,
    Value<String?>? elevationsJson,
    Value<String?>? sourceActivityId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return RoutesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      elevationGain: elevationGain ?? this.elevationGain,
      pointsJson: pointsJson ?? this.pointsJson,
      elevationsJson: elevationsJson ?? this.elevationsJson,
      sourceActivityId: sourceActivityId ?? this.sourceActivityId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (elevationGain.present) {
      map['elevation_gain'] = Variable<double>(elevationGain.value);
    }
    if (pointsJson.present) {
      map['points_json'] = Variable<String>(pointsJson.value);
    }
    if (elevationsJson.present) {
      map['elevations_json'] = Variable<String>(elevationsJson.value);
    }
    if (sourceActivityId.present) {
      map['source_activity_id'] = Variable<String>(sourceActivityId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('elevationGain: $elevationGain, ')
          ..write('pointsJson: $pointsJson, ')
          ..write('elevationsJson: $elevationsJson, ')
          ..write('sourceActivityId: $sourceActivityId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivityWeatherTable extends ActivityWeather
    with TableInfo<$ActivityWeatherTable, WeatherRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityWeatherTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES activities(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _temperatureMeta = const VerificationMeta(
    'temperature',
  );
  @override
  late final GeneratedColumn<double> temperature = GeneratedColumn<double>(
    'temperature',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feelsLikeMeta = const VerificationMeta(
    'feelsLike',
  );
  @override
  late final GeneratedColumn<double> feelsLike = GeneratedColumn<double>(
    'feels_like',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _humidityMeta = const VerificationMeta(
    'humidity',
  );
  @override
  late final GeneratedColumn<double> humidity = GeneratedColumn<double>(
    'humidity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _windKmhMeta = const VerificationMeta(
    'windKmh',
  );
  @override
  late final GeneratedColumn<double> windKmh = GeneratedColumn<double>(
    'wind_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    activityId,
    temperature,
    feelsLike,
    humidity,
    windKmh,
    code,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_weather';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeatherRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('temperature')) {
      context.handle(
        _temperatureMeta,
        temperature.isAcceptableOrUnknown(
          data['temperature']!,
          _temperatureMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_temperatureMeta);
    }
    if (data.containsKey('feels_like')) {
      context.handle(
        _feelsLikeMeta,
        feelsLike.isAcceptableOrUnknown(data['feels_like']!, _feelsLikeMeta),
      );
    } else if (isInserting) {
      context.missing(_feelsLikeMeta);
    }
    if (data.containsKey('humidity')) {
      context.handle(
        _humidityMeta,
        humidity.isAcceptableOrUnknown(data['humidity']!, _humidityMeta),
      );
    } else if (isInserting) {
      context.missing(_humidityMeta);
    }
    if (data.containsKey('wind_kmh')) {
      context.handle(
        _windKmhMeta,
        windKmh.isAcceptableOrUnknown(data['wind_kmh']!, _windKmhMeta),
      );
    } else if (isInserting) {
      context.missing(_windKmhMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {activityId};
  @override
  WeatherRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeatherRow(
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      temperature: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature'],
      )!,
      feelsLike: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}feels_like'],
      )!,
      humidity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}humidity'],
      )!,
      windKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}wind_kmh'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $ActivityWeatherTable createAlias(String alias) {
    return $ActivityWeatherTable(attachedDatabase, alias);
  }
}

class WeatherRow extends DataClass implements Insertable<WeatherRow> {
  final String activityId;
  final double temperature;
  final double feelsLike;
  final double humidity;
  final double windKmh;
  final int code;
  final DateTime fetchedAt;
  const WeatherRow({
    required this.activityId,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windKmh,
    required this.code,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['activity_id'] = Variable<String>(activityId);
    map['temperature'] = Variable<double>(temperature);
    map['feels_like'] = Variable<double>(feelsLike);
    map['humidity'] = Variable<double>(humidity);
    map['wind_kmh'] = Variable<double>(windKmh);
    map['code'] = Variable<int>(code);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  ActivityWeatherCompanion toCompanion(bool nullToAbsent) {
    return ActivityWeatherCompanion(
      activityId: Value(activityId),
      temperature: Value(temperature),
      feelsLike: Value(feelsLike),
      humidity: Value(humidity),
      windKmh: Value(windKmh),
      code: Value(code),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory WeatherRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeatherRow(
      activityId: serializer.fromJson<String>(json['activityId']),
      temperature: serializer.fromJson<double>(json['temperature']),
      feelsLike: serializer.fromJson<double>(json['feelsLike']),
      humidity: serializer.fromJson<double>(json['humidity']),
      windKmh: serializer.fromJson<double>(json['windKmh']),
      code: serializer.fromJson<int>(json['code']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'activityId': serializer.toJson<String>(activityId),
      'temperature': serializer.toJson<double>(temperature),
      'feelsLike': serializer.toJson<double>(feelsLike),
      'humidity': serializer.toJson<double>(humidity),
      'windKmh': serializer.toJson<double>(windKmh),
      'code': serializer.toJson<int>(code),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  WeatherRow copyWith({
    String? activityId,
    double? temperature,
    double? feelsLike,
    double? humidity,
    double? windKmh,
    int? code,
    DateTime? fetchedAt,
  }) => WeatherRow(
    activityId: activityId ?? this.activityId,
    temperature: temperature ?? this.temperature,
    feelsLike: feelsLike ?? this.feelsLike,
    humidity: humidity ?? this.humidity,
    windKmh: windKmh ?? this.windKmh,
    code: code ?? this.code,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  WeatherRow copyWithCompanion(ActivityWeatherCompanion data) {
    return WeatherRow(
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      temperature: data.temperature.present
          ? data.temperature.value
          : this.temperature,
      feelsLike: data.feelsLike.present ? data.feelsLike.value : this.feelsLike,
      humidity: data.humidity.present ? data.humidity.value : this.humidity,
      windKmh: data.windKmh.present ? data.windKmh.value : this.windKmh,
      code: data.code.present ? data.code.value : this.code,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeatherRow(')
          ..write('activityId: $activityId, ')
          ..write('temperature: $temperature, ')
          ..write('feelsLike: $feelsLike, ')
          ..write('humidity: $humidity, ')
          ..write('windKmh: $windKmh, ')
          ..write('code: $code, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    activityId,
    temperature,
    feelsLike,
    humidity,
    windKmh,
    code,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeatherRow &&
          other.activityId == this.activityId &&
          other.temperature == this.temperature &&
          other.feelsLike == this.feelsLike &&
          other.humidity == this.humidity &&
          other.windKmh == this.windKmh &&
          other.code == this.code &&
          other.fetchedAt == this.fetchedAt);
}

class ActivityWeatherCompanion extends UpdateCompanion<WeatherRow> {
  final Value<String> activityId;
  final Value<double> temperature;
  final Value<double> feelsLike;
  final Value<double> humidity;
  final Value<double> windKmh;
  final Value<int> code;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const ActivityWeatherCompanion({
    this.activityId = const Value.absent(),
    this.temperature = const Value.absent(),
    this.feelsLike = const Value.absent(),
    this.humidity = const Value.absent(),
    this.windKmh = const Value.absent(),
    this.code = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivityWeatherCompanion.insert({
    required String activityId,
    required double temperature,
    required double feelsLike,
    required double humidity,
    required double windKmh,
    required int code,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : activityId = Value(activityId),
       temperature = Value(temperature),
       feelsLike = Value(feelsLike),
       humidity = Value(humidity),
       windKmh = Value(windKmh),
       code = Value(code),
       fetchedAt = Value(fetchedAt);
  static Insertable<WeatherRow> custom({
    Expression<String>? activityId,
    Expression<double>? temperature,
    Expression<double>? feelsLike,
    Expression<double>? humidity,
    Expression<double>? windKmh,
    Expression<int>? code,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (activityId != null) 'activity_id': activityId,
      if (temperature != null) 'temperature': temperature,
      if (feelsLike != null) 'feels_like': feelsLike,
      if (humidity != null) 'humidity': humidity,
      if (windKmh != null) 'wind_kmh': windKmh,
      if (code != null) 'code': code,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivityWeatherCompanion copyWith({
    Value<String>? activityId,
    Value<double>? temperature,
    Value<double>? feelsLike,
    Value<double>? humidity,
    Value<double>? windKmh,
    Value<int>? code,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return ActivityWeatherCompanion(
      activityId: activityId ?? this.activityId,
      temperature: temperature ?? this.temperature,
      feelsLike: feelsLike ?? this.feelsLike,
      humidity: humidity ?? this.humidity,
      windKmh: windKmh ?? this.windKmh,
      code: code ?? this.code,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (temperature.present) {
      map['temperature'] = Variable<double>(temperature.value);
    }
    if (feelsLike.present) {
      map['feels_like'] = Variable<double>(feelsLike.value);
    }
    if (humidity.present) {
      map['humidity'] = Variable<double>(humidity.value);
    }
    if (windKmh.present) {
      map['wind_kmh'] = Variable<double>(windKmh.value);
    }
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityWeatherCompanion(')
          ..write('activityId: $activityId, ')
          ..write('temperature: $temperature, ')
          ..write('feelsLike: $feelsLike, ')
          ..write('humidity: $humidity, ')
          ..write('windKmh: $windKmh, ')
          ..write('code: $code, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $GpsPointsTable gpsPoints = $GpsPointsTable(this);
  late final $SplitsTable splits = $SplitsTable(this);
  late final $LapsTable laps = $LapsTable(this);
  late final $LoopsTable loops = $LoopsTable(this);
  late final $MilestonesTable milestones = $MilestonesTable(this);
  late final $PersonalRecordsTable personalRecords = $PersonalRecordsTable(
    this,
  );
  late final $PersonalRecordHistoryTable personalRecordHistory =
      $PersonalRecordHistoryTable(this);
  late final $BestEffortsTable bestEfforts = $BestEffortsTable(this);
  late final $UserSettingsTable userSettings = $UserSettingsTable(this);
  late final $GearTable gear = $GearTable(this);
  late final $ActivityPhotosTable activityPhotos = $ActivityPhotosTable(this);
  late final $SegmentsTable segments = $SegmentsTable(this);
  late final $SegmentEffortsTable segmentEfforts = $SegmentEffortsTable(this);
  late final $RoutesTable routes = $RoutesTable(this);
  late final $ActivityWeatherTable activityWeather = $ActivityWeatherTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    activities,
    gpsPoints,
    splits,
    laps,
    loops,
    milestones,
    personalRecords,
    personalRecordHistory,
    bestEfforts,
    userSettings,
    gear,
    activityPhotos,
    segments,
    segmentEfforts,
    routes,
    activityWeather,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('gps_points', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('splits', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('laps', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('loops', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('milestones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('best_efforts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('activity_photos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'segments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('segment_efforts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('segment_efforts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('activity_weather', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ActivitiesTableCreateCompanionBuilder =
    ActivitiesCompanion Function({
      required String id,
      Value<String> name,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      Value<double> distanceMeters,
      Value<int> elapsedMs,
      Value<int> movingMs,
      Value<double> elevationGain,
      Value<double> avgPaceSecondsPerKm,
      Value<double> bestPaceSecondsPerKm,
      Value<double> avgSpeedKmh,
      Value<int> calories,
      Value<int> loopCount,
      Value<int> milestoneCount,
      Value<int> newPrCount,
      Value<int> pointCount,
      Value<double> avgAccuracy,
      Value<double> maxElevation,
      Value<double> minElevation,
      Value<double> maxSpeedKmh,
      Value<double> fastestSplitSecondsPerKm,
      Value<String> status,
      Value<String?> boundsJson,
      Value<String> sportType,
      Value<String?> description,
      Value<String?> privateNotes,
      Value<String?> tag,
      Value<int?> perceivedEffort,
      Value<String?> gearId,
      Value<bool> isManual,
      Value<double> hideStartMeters,
      Value<double> hideEndMeters,
      Value<String> source,
      Value<String?> externalId,
      Value<int?> avgHeartRate,
      Value<int?> maxHeartRate,
      Value<double?> totalWeightKg,
      Value<int?> totalSets,
      Value<int?> totalReps,
      Value<int> rowid,
    });
typedef $$ActivitiesTableUpdateCompanionBuilder =
    ActivitiesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<double> distanceMeters,
      Value<int> elapsedMs,
      Value<int> movingMs,
      Value<double> elevationGain,
      Value<double> avgPaceSecondsPerKm,
      Value<double> bestPaceSecondsPerKm,
      Value<double> avgSpeedKmh,
      Value<int> calories,
      Value<int> loopCount,
      Value<int> milestoneCount,
      Value<int> newPrCount,
      Value<int> pointCount,
      Value<double> avgAccuracy,
      Value<double> maxElevation,
      Value<double> minElevation,
      Value<double> maxSpeedKmh,
      Value<double> fastestSplitSecondsPerKm,
      Value<String> status,
      Value<String?> boundsJson,
      Value<String> sportType,
      Value<String?> description,
      Value<String?> privateNotes,
      Value<String?> tag,
      Value<int?> perceivedEffort,
      Value<String?> gearId,
      Value<bool> isManual,
      Value<double> hideStartMeters,
      Value<double> hideEndMeters,
      Value<String> source,
      Value<String?> externalId,
      Value<int?> avgHeartRate,
      Value<int?> maxHeartRate,
      Value<double?> totalWeightKg,
      Value<int?> totalSets,
      Value<int?> totalReps,
      Value<int> rowid,
    });

final class $$ActivitiesTableReferences
    extends BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow> {
  $$ActivitiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GpsPointsTable, List<GpsPointRow>>
  _gpsPointsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.gpsPoints,
    aliasName: $_aliasNameGenerator(db.activities.id, db.gpsPoints.activityId),
  );

  $$GpsPointsTableProcessedTableManager get gpsPointsRefs {
    final manager = $$GpsPointsTableTableManager(
      $_db,
      $_db.gpsPoints,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_gpsPointsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SplitsTable, List<SplitRow>> _splitsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.splits,
    aliasName: $_aliasNameGenerator(db.activities.id, db.splits.activityId),
  );

  $$SplitsTableProcessedTableManager get splitsRefs {
    final manager = $$SplitsTableTableManager(
      $_db,
      $_db.splits,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_splitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LapsTable, List<LapRow>> _lapsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.laps,
    aliasName: $_aliasNameGenerator(db.activities.id, db.laps.activityId),
  );

  $$LapsTableProcessedTableManager get lapsRefs {
    final manager = $$LapsTableTableManager(
      $_db,
      $_db.laps,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lapsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LoopsTable, List<LoopRow>> _loopsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.loops,
    aliasName: $_aliasNameGenerator(db.activities.id, db.loops.activityId),
  );

  $$LoopsTableProcessedTableManager get loopsRefs {
    final manager = $$LoopsTableTableManager(
      $_db,
      $_db.loops,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_loopsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MilestonesTable, List<MilestoneRow>>
  _milestonesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.milestones,
    aliasName: $_aliasNameGenerator(db.activities.id, db.milestones.activityId),
  );

  $$MilestonesTableProcessedTableManager get milestonesRefs {
    final manager = $$MilestonesTableTableManager(
      $_db,
      $_db.milestones,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_milestonesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BestEffortsTable, List<BestEffortRow>>
  _bestEffortsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bestEfforts,
    aliasName: $_aliasNameGenerator(
      db.activities.id,
      db.bestEfforts.activityId,
    ),
  );

  $$BestEffortsTableProcessedTableManager get bestEffortsRefs {
    final manager = $$BestEffortsTableTableManager(
      $_db,
      $_db.bestEfforts,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bestEffortsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ActivityPhotosTable, List<ActivityPhotoRow>>
  _activityPhotosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.activityPhotos,
    aliasName: $_aliasNameGenerator(
      db.activities.id,
      db.activityPhotos.activityId,
    ),
  );

  $$ActivityPhotosTableProcessedTableManager get activityPhotosRefs {
    final manager = $$ActivityPhotosTableTableManager(
      $_db,
      $_db.activityPhotos,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_activityPhotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SegmentEffortsTable, List<SegmentEffortRecord>>
  _segmentEffortsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.segmentEfforts,
    aliasName: $_aliasNameGenerator(
      db.activities.id,
      db.segmentEfforts.activityId,
    ),
  );

  $$SegmentEffortsTableProcessedTableManager get segmentEffortsRefs {
    final manager = $$SegmentEffortsTableTableManager(
      $_db,
      $_db.segmentEfforts,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_segmentEffortsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ActivityWeatherTable, List<WeatherRow>>
  _activityWeatherRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.activityWeather,
    aliasName: $_aliasNameGenerator(
      db.activities.id,
      db.activityWeather.activityId,
    ),
  );

  $$ActivityWeatherTableProcessedTableManager get activityWeatherRefs {
    final manager = $$ActivityWeatherTableTableManager(
      $_db,
      $_db.activityWeather,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _activityWeatherRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get movingMs => $composableBuilder(
    column: $table.movingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgPaceSecondsPerKm => $composableBuilder(
    column: $table.avgPaceSecondsPerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bestPaceSecondsPerKm => $composableBuilder(
    column: $table.bestPaceSecondsPerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgSpeedKmh => $composableBuilder(
    column: $table.avgSpeedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loopCount => $composableBuilder(
    column: $table.loopCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get milestoneCount => $composableBuilder(
    column: $table.milestoneCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newPrCount => $composableBuilder(
    column: $table.newPrCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pointCount => $composableBuilder(
    column: $table.pointCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgAccuracy => $composableBuilder(
    column: $table.avgAccuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxElevation => $composableBuilder(
    column: $table.maxElevation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minElevation => $composableBuilder(
    column: $table.minElevation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxSpeedKmh => $composableBuilder(
    column: $table.maxSpeedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fastestSplitSecondsPerKm => $composableBuilder(
    column: $table.fastestSplitSecondsPerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get boundsJson => $composableBuilder(
    column: $table.boundsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sportType => $composableBuilder(
    column: $table.sportType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get privateNotes => $composableBuilder(
    column: $table.privateNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get perceivedEffort => $composableBuilder(
    column: $table.perceivedEffort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gearId => $composableBuilder(
    column: $table.gearId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isManual => $composableBuilder(
    column: $table.isManual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hideStartMeters => $composableBuilder(
    column: $table.hideStartMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hideEndMeters => $composableBuilder(
    column: $table.hideEndMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get avgHeartRate => $composableBuilder(
    column: $table.avgHeartRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxHeartRate => $composableBuilder(
    column: $table.maxHeartRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalWeightKg => $composableBuilder(
    column: $table.totalWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSets => $composableBuilder(
    column: $table.totalSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalReps => $composableBuilder(
    column: $table.totalReps,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> gpsPointsRefs(
    Expression<bool> Function($$GpsPointsTableFilterComposer f) f,
  ) {
    final $$GpsPointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gpsPoints,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GpsPointsTableFilterComposer(
            $db: $db,
            $table: $db.gpsPoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> splitsRefs(
    Expression<bool> Function($$SplitsTableFilterComposer f) f,
  ) {
    final $$SplitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splits,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitsTableFilterComposer(
            $db: $db,
            $table: $db.splits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lapsRefs(
    Expression<bool> Function($$LapsTableFilterComposer f) f,
  ) {
    final $$LapsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.laps,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LapsTableFilterComposer(
            $db: $db,
            $table: $db.laps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> loopsRefs(
    Expression<bool> Function($$LoopsTableFilterComposer f) f,
  ) {
    final $$LoopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loops,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoopsTableFilterComposer(
            $db: $db,
            $table: $db.loops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> milestonesRefs(
    Expression<bool> Function($$MilestonesTableFilterComposer f) f,
  ) {
    final $$MilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilestonesTableFilterComposer(
            $db: $db,
            $table: $db.milestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bestEffortsRefs(
    Expression<bool> Function($$BestEffortsTableFilterComposer f) f,
  ) {
    final $$BestEffortsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bestEfforts,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BestEffortsTableFilterComposer(
            $db: $db,
            $table: $db.bestEfforts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> activityPhotosRefs(
    Expression<bool> Function($$ActivityPhotosTableFilterComposer f) f,
  ) {
    final $$ActivityPhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityPhotos,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityPhotosTableFilterComposer(
            $db: $db,
            $table: $db.activityPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> segmentEffortsRefs(
    Expression<bool> Function($$SegmentEffortsTableFilterComposer f) f,
  ) {
    final $$SegmentEffortsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segmentEfforts,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentEffortsTableFilterComposer(
            $db: $db,
            $table: $db.segmentEfforts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> activityWeatherRefs(
    Expression<bool> Function($$ActivityWeatherTableFilterComposer f) f,
  ) {
    final $$ActivityWeatherTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityWeather,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityWeatherTableFilterComposer(
            $db: $db,
            $table: $db.activityWeather,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get movingMs => $composableBuilder(
    column: $table.movingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgPaceSecondsPerKm => $composableBuilder(
    column: $table.avgPaceSecondsPerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bestPaceSecondsPerKm => $composableBuilder(
    column: $table.bestPaceSecondsPerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgSpeedKmh => $composableBuilder(
    column: $table.avgSpeedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loopCount => $composableBuilder(
    column: $table.loopCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get milestoneCount => $composableBuilder(
    column: $table.milestoneCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newPrCount => $composableBuilder(
    column: $table.newPrCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pointCount => $composableBuilder(
    column: $table.pointCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgAccuracy => $composableBuilder(
    column: $table.avgAccuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxElevation => $composableBuilder(
    column: $table.maxElevation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minElevation => $composableBuilder(
    column: $table.minElevation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxSpeedKmh => $composableBuilder(
    column: $table.maxSpeedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fastestSplitSecondsPerKm => $composableBuilder(
    column: $table.fastestSplitSecondsPerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get boundsJson => $composableBuilder(
    column: $table.boundsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sportType => $composableBuilder(
    column: $table.sportType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get privateNotes => $composableBuilder(
    column: $table.privateNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get perceivedEffort => $composableBuilder(
    column: $table.perceivedEffort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gearId => $composableBuilder(
    column: $table.gearId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isManual => $composableBuilder(
    column: $table.isManual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hideStartMeters => $composableBuilder(
    column: $table.hideStartMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hideEndMeters => $composableBuilder(
    column: $table.hideEndMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avgHeartRate => $composableBuilder(
    column: $table.avgHeartRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxHeartRate => $composableBuilder(
    column: $table.maxHeartRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalWeightKg => $composableBuilder(
    column: $table.totalWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSets => $composableBuilder(
    column: $table.totalSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalReps => $composableBuilder(
    column: $table.totalReps,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<int> get movingMs =>
      $composableBuilder(column: $table.movingMs, builder: (column) => column);

  GeneratedColumn<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgPaceSecondsPerKm => $composableBuilder(
    column: $table.avgPaceSecondsPerKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bestPaceSecondsPerKm => $composableBuilder(
    column: $table.bestPaceSecondsPerKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgSpeedKmh => $composableBuilder(
    column: $table.avgSpeedKmh,
    builder: (column) => column,
  );

  GeneratedColumn<int> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<int> get loopCount =>
      $composableBuilder(column: $table.loopCount, builder: (column) => column);

  GeneratedColumn<int> get milestoneCount => $composableBuilder(
    column: $table.milestoneCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newPrCount => $composableBuilder(
    column: $table.newPrCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pointCount => $composableBuilder(
    column: $table.pointCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgAccuracy => $composableBuilder(
    column: $table.avgAccuracy,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxElevation => $composableBuilder(
    column: $table.maxElevation,
    builder: (column) => column,
  );

  GeneratedColumn<double> get minElevation => $composableBuilder(
    column: $table.minElevation,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxSpeedKmh => $composableBuilder(
    column: $table.maxSpeedKmh,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fastestSplitSecondsPerKm => $composableBuilder(
    column: $table.fastestSplitSecondsPerKm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get boundsJson => $composableBuilder(
    column: $table.boundsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sportType =>
      $composableBuilder(column: $table.sportType, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get privateNotes => $composableBuilder(
    column: $table.privateNotes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<int> get perceivedEffort => $composableBuilder(
    column: $table.perceivedEffort,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gearId =>
      $composableBuilder(column: $table.gearId, builder: (column) => column);

  GeneratedColumn<bool> get isManual =>
      $composableBuilder(column: $table.isManual, builder: (column) => column);

  GeneratedColumn<double> get hideStartMeters => $composableBuilder(
    column: $table.hideStartMeters,
    builder: (column) => column,
  );

  GeneratedColumn<double> get hideEndMeters => $composableBuilder(
    column: $table.hideEndMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get avgHeartRate => $composableBuilder(
    column: $table.avgHeartRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxHeartRate => $composableBuilder(
    column: $table.maxHeartRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalWeightKg => $composableBuilder(
    column: $table.totalWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSets =>
      $composableBuilder(column: $table.totalSets, builder: (column) => column);

  GeneratedColumn<int> get totalReps =>
      $composableBuilder(column: $table.totalReps, builder: (column) => column);

  Expression<T> gpsPointsRefs<T extends Object>(
    Expression<T> Function($$GpsPointsTableAnnotationComposer a) f,
  ) {
    final $$GpsPointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gpsPoints,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GpsPointsTableAnnotationComposer(
            $db: $db,
            $table: $db.gpsPoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> splitsRefs<T extends Object>(
    Expression<T> Function($$SplitsTableAnnotationComposer a) f,
  ) {
    final $$SplitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splits,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitsTableAnnotationComposer(
            $db: $db,
            $table: $db.splits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lapsRefs<T extends Object>(
    Expression<T> Function($$LapsTableAnnotationComposer a) f,
  ) {
    final $$LapsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.laps,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LapsTableAnnotationComposer(
            $db: $db,
            $table: $db.laps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> loopsRefs<T extends Object>(
    Expression<T> Function($$LoopsTableAnnotationComposer a) f,
  ) {
    final $$LoopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loops,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoopsTableAnnotationComposer(
            $db: $db,
            $table: $db.loops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> milestonesRefs<T extends Object>(
    Expression<T> Function($$MilestonesTableAnnotationComposer a) f,
  ) {
    final $$MilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilestonesTableAnnotationComposer(
            $db: $db,
            $table: $db.milestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bestEffortsRefs<T extends Object>(
    Expression<T> Function($$BestEffortsTableAnnotationComposer a) f,
  ) {
    final $$BestEffortsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bestEfforts,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BestEffortsTableAnnotationComposer(
            $db: $db,
            $table: $db.bestEfforts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> activityPhotosRefs<T extends Object>(
    Expression<T> Function($$ActivityPhotosTableAnnotationComposer a) f,
  ) {
    final $$ActivityPhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityPhotos,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityPhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.activityPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> segmentEffortsRefs<T extends Object>(
    Expression<T> Function($$SegmentEffortsTableAnnotationComposer a) f,
  ) {
    final $$SegmentEffortsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segmentEfforts,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentEffortsTableAnnotationComposer(
            $db: $db,
            $table: $db.segmentEfforts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> activityWeatherRefs<T extends Object>(
    Expression<T> Function($$ActivityWeatherTableAnnotationComposer a) f,
  ) {
    final $$ActivityWeatherTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityWeather,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityWeatherTableAnnotationComposer(
            $db: $db,
            $table: $db.activityWeather,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivitiesTable,
          ActivityRow,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (ActivityRow, $$ActivitiesTableReferences),
          ActivityRow,
          PrefetchHooks Function({
            bool gpsPointsRefs,
            bool splitsRefs,
            bool lapsRefs,
            bool loopsRefs,
            bool milestonesRefs,
            bool bestEffortsRefs,
            bool activityPhotosRefs,
            bool segmentEffortsRefs,
            bool activityWeatherRefs,
          })
        > {
  $$ActivitiesTableTableManager(_$AppDatabase db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<double> distanceMeters = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<int> movingMs = const Value.absent(),
                Value<double> elevationGain = const Value.absent(),
                Value<double> avgPaceSecondsPerKm = const Value.absent(),
                Value<double> bestPaceSecondsPerKm = const Value.absent(),
                Value<double> avgSpeedKmh = const Value.absent(),
                Value<int> calories = const Value.absent(),
                Value<int> loopCount = const Value.absent(),
                Value<int> milestoneCount = const Value.absent(),
                Value<int> newPrCount = const Value.absent(),
                Value<int> pointCount = const Value.absent(),
                Value<double> avgAccuracy = const Value.absent(),
                Value<double> maxElevation = const Value.absent(),
                Value<double> minElevation = const Value.absent(),
                Value<double> maxSpeedKmh = const Value.absent(),
                Value<double> fastestSplitSecondsPerKm = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> boundsJson = const Value.absent(),
                Value<String> sportType = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> privateNotes = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<int?> perceivedEffort = const Value.absent(),
                Value<String?> gearId = const Value.absent(),
                Value<bool> isManual = const Value.absent(),
                Value<double> hideStartMeters = const Value.absent(),
                Value<double> hideEndMeters = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<int?> avgHeartRate = const Value.absent(),
                Value<int?> maxHeartRate = const Value.absent(),
                Value<double?> totalWeightKg = const Value.absent(),
                Value<int?> totalSets = const Value.absent(),
                Value<int?> totalReps = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                name: name,
                startedAt: startedAt,
                endedAt: endedAt,
                distanceMeters: distanceMeters,
                elapsedMs: elapsedMs,
                movingMs: movingMs,
                elevationGain: elevationGain,
                avgPaceSecondsPerKm: avgPaceSecondsPerKm,
                bestPaceSecondsPerKm: bestPaceSecondsPerKm,
                avgSpeedKmh: avgSpeedKmh,
                calories: calories,
                loopCount: loopCount,
                milestoneCount: milestoneCount,
                newPrCount: newPrCount,
                pointCount: pointCount,
                avgAccuracy: avgAccuracy,
                maxElevation: maxElevation,
                minElevation: minElevation,
                maxSpeedKmh: maxSpeedKmh,
                fastestSplitSecondsPerKm: fastestSplitSecondsPerKm,
                status: status,
                boundsJson: boundsJson,
                sportType: sportType,
                description: description,
                privateNotes: privateNotes,
                tag: tag,
                perceivedEffort: perceivedEffort,
                gearId: gearId,
                isManual: isManual,
                hideStartMeters: hideStartMeters,
                hideEndMeters: hideEndMeters,
                source: source,
                externalId: externalId,
                avgHeartRate: avgHeartRate,
                maxHeartRate: maxHeartRate,
                totalWeightKg: totalWeightKg,
                totalSets: totalSets,
                totalReps: totalReps,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> name = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<double> distanceMeters = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<int> movingMs = const Value.absent(),
                Value<double> elevationGain = const Value.absent(),
                Value<double> avgPaceSecondsPerKm = const Value.absent(),
                Value<double> bestPaceSecondsPerKm = const Value.absent(),
                Value<double> avgSpeedKmh = const Value.absent(),
                Value<int> calories = const Value.absent(),
                Value<int> loopCount = const Value.absent(),
                Value<int> milestoneCount = const Value.absent(),
                Value<int> newPrCount = const Value.absent(),
                Value<int> pointCount = const Value.absent(),
                Value<double> avgAccuracy = const Value.absent(),
                Value<double> maxElevation = const Value.absent(),
                Value<double> minElevation = const Value.absent(),
                Value<double> maxSpeedKmh = const Value.absent(),
                Value<double> fastestSplitSecondsPerKm = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> boundsJson = const Value.absent(),
                Value<String> sportType = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> privateNotes = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<int?> perceivedEffort = const Value.absent(),
                Value<String?> gearId = const Value.absent(),
                Value<bool> isManual = const Value.absent(),
                Value<double> hideStartMeters = const Value.absent(),
                Value<double> hideEndMeters = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<int?> avgHeartRate = const Value.absent(),
                Value<int?> maxHeartRate = const Value.absent(),
                Value<double?> totalWeightKg = const Value.absent(),
                Value<int?> totalSets = const Value.absent(),
                Value<int?> totalReps = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                name: name,
                startedAt: startedAt,
                endedAt: endedAt,
                distanceMeters: distanceMeters,
                elapsedMs: elapsedMs,
                movingMs: movingMs,
                elevationGain: elevationGain,
                avgPaceSecondsPerKm: avgPaceSecondsPerKm,
                bestPaceSecondsPerKm: bestPaceSecondsPerKm,
                avgSpeedKmh: avgSpeedKmh,
                calories: calories,
                loopCount: loopCount,
                milestoneCount: milestoneCount,
                newPrCount: newPrCount,
                pointCount: pointCount,
                avgAccuracy: avgAccuracy,
                maxElevation: maxElevation,
                minElevation: minElevation,
                maxSpeedKmh: maxSpeedKmh,
                fastestSplitSecondsPerKm: fastestSplitSecondsPerKm,
                status: status,
                boundsJson: boundsJson,
                sportType: sportType,
                description: description,
                privateNotes: privateNotes,
                tag: tag,
                perceivedEffort: perceivedEffort,
                gearId: gearId,
                isManual: isManual,
                hideStartMeters: hideStartMeters,
                hideEndMeters: hideEndMeters,
                source: source,
                externalId: externalId,
                avgHeartRate: avgHeartRate,
                maxHeartRate: maxHeartRate,
                totalWeightKg: totalWeightKg,
                totalSets: totalSets,
                totalReps: totalReps,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ActivitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                gpsPointsRefs = false,
                splitsRefs = false,
                lapsRefs = false,
                loopsRefs = false,
                milestonesRefs = false,
                bestEffortsRefs = false,
                activityPhotosRefs = false,
                segmentEffortsRefs = false,
                activityWeatherRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (gpsPointsRefs) db.gpsPoints,
                    if (splitsRefs) db.splits,
                    if (lapsRefs) db.laps,
                    if (loopsRefs) db.loops,
                    if (milestonesRefs) db.milestones,
                    if (bestEffortsRefs) db.bestEfforts,
                    if (activityPhotosRefs) db.activityPhotos,
                    if (segmentEffortsRefs) db.segmentEfforts,
                    if (activityWeatherRefs) db.activityWeather,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (gpsPointsRefs)
                        await $_getPrefetchedData<
                          ActivityRow,
                          $ActivitiesTable,
                          GpsPointRow
                        >(
                          currentTable: table,
                          referencedTable: $$ActivitiesTableReferences
                              ._gpsPointsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActivitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).gpsPointsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.activityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (splitsRefs)
                        await $_getPrefetchedData<
                          ActivityRow,
                          $ActivitiesTable,
                          SplitRow
                        >(
                          currentTable: table,
                          referencedTable: $$ActivitiesTableReferences
                              ._splitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActivitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).splitsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.activityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (lapsRefs)
                        await $_getPrefetchedData<
                          ActivityRow,
                          $ActivitiesTable,
                          LapRow
                        >(
                          currentTable: table,
                          referencedTable: $$ActivitiesTableReferences
                              ._lapsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActivitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).lapsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.activityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (loopsRefs)
                        await $_getPrefetchedData<
                          ActivityRow,
                          $ActivitiesTable,
                          LoopRow
                        >(
                          currentTable: table,
                          referencedTable: $$ActivitiesTableReferences
                              ._loopsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActivitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).loopsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.activityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (milestonesRefs)
                        await $_getPrefetchedData<
                          ActivityRow,
                          $ActivitiesTable,
                          MilestoneRow
                        >(
                          currentTable: table,
                          referencedTable: $$ActivitiesTableReferences
                              ._milestonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActivitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).milestonesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.activityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (bestEffortsRefs)
                        await $_getPrefetchedData<
                          ActivityRow,
                          $ActivitiesTable,
                          BestEffortRow
                        >(
                          currentTable: table,
                          referencedTable: $$ActivitiesTableReferences
                              ._bestEffortsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActivitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).bestEffortsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.activityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (activityPhotosRefs)
                        await $_getPrefetchedData<
                          ActivityRow,
                          $ActivitiesTable,
                          ActivityPhotoRow
                        >(
                          currentTable: table,
                          referencedTable: $$ActivitiesTableReferences
                              ._activityPhotosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActivitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).activityPhotosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.activityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (segmentEffortsRefs)
                        await $_getPrefetchedData<
                          ActivityRow,
                          $ActivitiesTable,
                          SegmentEffortRecord
                        >(
                          currentTable: table,
                          referencedTable: $$ActivitiesTableReferences
                              ._segmentEffortsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActivitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).segmentEffortsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.activityId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (activityWeatherRefs)
                        await $_getPrefetchedData<
                          ActivityRow,
                          $ActivitiesTable,
                          WeatherRow
                        >(
                          currentTable: table,
                          referencedTable: $$ActivitiesTableReferences
                              ._activityWeatherRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActivitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).activityWeatherRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.activityId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivitiesTable,
      ActivityRow,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (ActivityRow, $$ActivitiesTableReferences),
      ActivityRow,
      PrefetchHooks Function({
        bool gpsPointsRefs,
        bool splitsRefs,
        bool lapsRefs,
        bool loopsRefs,
        bool milestonesRefs,
        bool bestEffortsRefs,
        bool activityPhotosRefs,
        bool segmentEffortsRefs,
        bool activityWeatherRefs,
      })
    >;
typedef $$GpsPointsTableCreateCompanionBuilder =
    GpsPointsCompanion Function({
      Value<int> id,
      required String activityId,
      required int sequence,
      required double lat,
      required double lon,
      required DateTime timestamp,
      Value<double?> altitude,
      Value<double?> accuracy,
      Value<double?> speed,
      Value<double?> bearing,
      Value<double> cumulativeMeters,
      Value<int> movingMs,
      Value<bool> isPaused,
      Value<int?> heartRate,
    });
typedef $$GpsPointsTableUpdateCompanionBuilder =
    GpsPointsCompanion Function({
      Value<int> id,
      Value<String> activityId,
      Value<int> sequence,
      Value<double> lat,
      Value<double> lon,
      Value<DateTime> timestamp,
      Value<double?> altitude,
      Value<double?> accuracy,
      Value<double?> speed,
      Value<double?> bearing,
      Value<double> cumulativeMeters,
      Value<int> movingMs,
      Value<bool> isPaused,
      Value<int?> heartRate,
    });

final class $$GpsPointsTableReferences
    extends BaseReferences<_$AppDatabase, $GpsPointsTable, GpsPointRow> {
  $$GpsPointsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ActivitiesTable _activityIdTable(_$AppDatabase db) =>
      db.activities.createAlias(
        $_aliasNameGenerator(db.gpsPoints.activityId, db.activities.id),
      );

  $$ActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<String>('activity_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GpsPointsTableFilterComposer
    extends Composer<_$AppDatabase, $GpsPointsTable> {
  $$GpsPointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get altitude => $composableBuilder(
    column: $table.altitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bearing => $composableBuilder(
    column: $table.bearing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cumulativeMeters => $composableBuilder(
    column: $table.cumulativeMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get movingMs => $composableBuilder(
    column: $table.movingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPaused => $composableBuilder(
    column: $table.isPaused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heartRate => $composableBuilder(
    column: $table.heartRate,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivitiesTableFilterComposer get activityId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GpsPointsTableOrderingComposer
    extends Composer<_$AppDatabase, $GpsPointsTable> {
  $$GpsPointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get altitude => $composableBuilder(
    column: $table.altitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bearing => $composableBuilder(
    column: $table.bearing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cumulativeMeters => $composableBuilder(
    column: $table.cumulativeMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get movingMs => $composableBuilder(
    column: $table.movingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPaused => $composableBuilder(
    column: $table.isPaused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heartRate => $composableBuilder(
    column: $table.heartRate,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivitiesTableOrderingComposer get activityId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GpsPointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GpsPointsTable> {
  $$GpsPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<double> get altitude =>
      $composableBuilder(column: $table.altitude, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<double> get speed =>
      $composableBuilder(column: $table.speed, builder: (column) => column);

  GeneratedColumn<double> get bearing =>
      $composableBuilder(column: $table.bearing, builder: (column) => column);

  GeneratedColumn<double> get cumulativeMeters => $composableBuilder(
    column: $table.cumulativeMeters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get movingMs =>
      $composableBuilder(column: $table.movingMs, builder: (column) => column);

  GeneratedColumn<bool> get isPaused =>
      $composableBuilder(column: $table.isPaused, builder: (column) => column);

  GeneratedColumn<int> get heartRate =>
      $composableBuilder(column: $table.heartRate, builder: (column) => column);

  $$ActivitiesTableAnnotationComposer get activityId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GpsPointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GpsPointsTable,
          GpsPointRow,
          $$GpsPointsTableFilterComposer,
          $$GpsPointsTableOrderingComposer,
          $$GpsPointsTableAnnotationComposer,
          $$GpsPointsTableCreateCompanionBuilder,
          $$GpsPointsTableUpdateCompanionBuilder,
          (GpsPointRow, $$GpsPointsTableReferences),
          GpsPointRow,
          PrefetchHooks Function({bool activityId})
        > {
  $$GpsPointsTableTableManager(_$AppDatabase db, $GpsPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GpsPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GpsPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GpsPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lon = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<double?> altitude = const Value.absent(),
                Value<double?> accuracy = const Value.absent(),
                Value<double?> speed = const Value.absent(),
                Value<double?> bearing = const Value.absent(),
                Value<double> cumulativeMeters = const Value.absent(),
                Value<int> movingMs = const Value.absent(),
                Value<bool> isPaused = const Value.absent(),
                Value<int?> heartRate = const Value.absent(),
              }) => GpsPointsCompanion(
                id: id,
                activityId: activityId,
                sequence: sequence,
                lat: lat,
                lon: lon,
                timestamp: timestamp,
                altitude: altitude,
                accuracy: accuracy,
                speed: speed,
                bearing: bearing,
                cumulativeMeters: cumulativeMeters,
                movingMs: movingMs,
                isPaused: isPaused,
                heartRate: heartRate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String activityId,
                required int sequence,
                required double lat,
                required double lon,
                required DateTime timestamp,
                Value<double?> altitude = const Value.absent(),
                Value<double?> accuracy = const Value.absent(),
                Value<double?> speed = const Value.absent(),
                Value<double?> bearing = const Value.absent(),
                Value<double> cumulativeMeters = const Value.absent(),
                Value<int> movingMs = const Value.absent(),
                Value<bool> isPaused = const Value.absent(),
                Value<int?> heartRate = const Value.absent(),
              }) => GpsPointsCompanion.insert(
                id: id,
                activityId: activityId,
                sequence: sequence,
                lat: lat,
                lon: lon,
                timestamp: timestamp,
                altitude: altitude,
                accuracy: accuracy,
                speed: speed,
                bearing: bearing,
                cumulativeMeters: cumulativeMeters,
                movingMs: movingMs,
                isPaused: isPaused,
                heartRate: heartRate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$GpsPointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (activityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activityId,
                                referencedTable: $$GpsPointsTableReferences
                                    ._activityIdTable(db),
                                referencedColumn: $$GpsPointsTableReferences
                                    ._activityIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GpsPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GpsPointsTable,
      GpsPointRow,
      $$GpsPointsTableFilterComposer,
      $$GpsPointsTableOrderingComposer,
      $$GpsPointsTableAnnotationComposer,
      $$GpsPointsTableCreateCompanionBuilder,
      $$GpsPointsTableUpdateCompanionBuilder,
      (GpsPointRow, $$GpsPointsTableReferences),
      GpsPointRow,
      PrefetchHooks Function({bool activityId})
    >;
typedef $$SplitsTableCreateCompanionBuilder =
    SplitsCompanion Function({
      Value<int> id,
      required String activityId,
      required int index,
      required String unit,
      required double startMeters,
      required double endMeters,
      required DateTime startTime,
      required DateTime endTime,
      required int durationMs,
      Value<double> elevationGain,
      Value<String> quality,
      Value<bool> isPartial,
    });
typedef $$SplitsTableUpdateCompanionBuilder =
    SplitsCompanion Function({
      Value<int> id,
      Value<String> activityId,
      Value<int> index,
      Value<String> unit,
      Value<double> startMeters,
      Value<double> endMeters,
      Value<DateTime> startTime,
      Value<DateTime> endTime,
      Value<int> durationMs,
      Value<double> elevationGain,
      Value<String> quality,
      Value<bool> isPartial,
    });

final class $$SplitsTableReferences
    extends BaseReferences<_$AppDatabase, $SplitsTable, SplitRow> {
  $$SplitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ActivitiesTable _activityIdTable(_$AppDatabase db) =>
      db.activities.createAlias(
        $_aliasNameGenerator(db.splits.activityId, db.activities.id),
      );

  $$ActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<String>('activity_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SplitsTableFilterComposer
    extends Composer<_$AppDatabase, $SplitsTable> {
  $$SplitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get index => $composableBuilder(
    column: $table.index,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endMeters => $composableBuilder(
    column: $table.endMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPartial => $composableBuilder(
    column: $table.isPartial,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivitiesTableFilterComposer get activityId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitsTableOrderingComposer
    extends Composer<_$AppDatabase, $SplitsTable> {
  $$SplitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get index => $composableBuilder(
    column: $table.index,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endMeters => $composableBuilder(
    column: $table.endMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPartial => $composableBuilder(
    column: $table.isPartial,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivitiesTableOrderingComposer get activityId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SplitsTable> {
  $$SplitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get index =>
      $composableBuilder(column: $table.index, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => column,
  );

  GeneratedColumn<double> get endMeters =>
      $composableBuilder(column: $table.endMeters, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<bool> get isPartial =>
      $composableBuilder(column: $table.isPartial, builder: (column) => column);

  $$ActivitiesTableAnnotationComposer get activityId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SplitsTable,
          SplitRow,
          $$SplitsTableFilterComposer,
          $$SplitsTableOrderingComposer,
          $$SplitsTableAnnotationComposer,
          $$SplitsTableCreateCompanionBuilder,
          $$SplitsTableUpdateCompanionBuilder,
          (SplitRow, $$SplitsTableReferences),
          SplitRow,
          PrefetchHooks Function({bool activityId})
        > {
  $$SplitsTableTableManager(_$AppDatabase db, $SplitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SplitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SplitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SplitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<int> index = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<double> startMeters = const Value.absent(),
                Value<double> endMeters = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<DateTime> endTime = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<double> elevationGain = const Value.absent(),
                Value<String> quality = const Value.absent(),
                Value<bool> isPartial = const Value.absent(),
              }) => SplitsCompanion(
                id: id,
                activityId: activityId,
                index: index,
                unit: unit,
                startMeters: startMeters,
                endMeters: endMeters,
                startTime: startTime,
                endTime: endTime,
                durationMs: durationMs,
                elevationGain: elevationGain,
                quality: quality,
                isPartial: isPartial,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String activityId,
                required int index,
                required String unit,
                required double startMeters,
                required double endMeters,
                required DateTime startTime,
                required DateTime endTime,
                required int durationMs,
                Value<double> elevationGain = const Value.absent(),
                Value<String> quality = const Value.absent(),
                Value<bool> isPartial = const Value.absent(),
              }) => SplitsCompanion.insert(
                id: id,
                activityId: activityId,
                index: index,
                unit: unit,
                startMeters: startMeters,
                endMeters: endMeters,
                startTime: startTime,
                endTime: endTime,
                durationMs: durationMs,
                elevationGain: elevationGain,
                quality: quality,
                isPartial: isPartial,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$SplitsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (activityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activityId,
                                referencedTable: $$SplitsTableReferences
                                    ._activityIdTable(db),
                                referencedColumn: $$SplitsTableReferences
                                    ._activityIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SplitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SplitsTable,
      SplitRow,
      $$SplitsTableFilterComposer,
      $$SplitsTableOrderingComposer,
      $$SplitsTableAnnotationComposer,
      $$SplitsTableCreateCompanionBuilder,
      $$SplitsTableUpdateCompanionBuilder,
      (SplitRow, $$SplitsTableReferences),
      SplitRow,
      PrefetchHooks Function({bool activityId})
    >;
typedef $$LapsTableCreateCompanionBuilder =
    LapsCompanion Function({
      Value<int> id,
      required String activityId,
      required int index,
      required DateTime startTime,
      required DateTime endTime,
      required double startMeters,
      required double endMeters,
      required double startLat,
      required double startLon,
      required double endLat,
      required double endLon,
      required int durationMs,
      Value<double> elevationGain,
      Value<String?> label,
      Value<String?> kind,
      Value<double?> targetFast,
      Value<double?> targetSlow,
    });
typedef $$LapsTableUpdateCompanionBuilder =
    LapsCompanion Function({
      Value<int> id,
      Value<String> activityId,
      Value<int> index,
      Value<DateTime> startTime,
      Value<DateTime> endTime,
      Value<double> startMeters,
      Value<double> endMeters,
      Value<double> startLat,
      Value<double> startLon,
      Value<double> endLat,
      Value<double> endLon,
      Value<int> durationMs,
      Value<double> elevationGain,
      Value<String?> label,
      Value<String?> kind,
      Value<double?> targetFast,
      Value<double?> targetSlow,
    });

final class $$LapsTableReferences
    extends BaseReferences<_$AppDatabase, $LapsTable, LapRow> {
  $$LapsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ActivitiesTable _activityIdTable(_$AppDatabase db) => db.activities
      .createAlias($_aliasNameGenerator(db.laps.activityId, db.activities.id));

  $$ActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<String>('activity_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LapsTableFilterComposer extends Composer<_$AppDatabase, $LapsTable> {
  $$LapsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get index => $composableBuilder(
    column: $table.index,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endMeters => $composableBuilder(
    column: $table.endMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startLat => $composableBuilder(
    column: $table.startLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startLon => $composableBuilder(
    column: $table.startLon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endLat => $composableBuilder(
    column: $table.endLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endLon => $composableBuilder(
    column: $table.endLon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetFast => $composableBuilder(
    column: $table.targetFast,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetSlow => $composableBuilder(
    column: $table.targetSlow,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivitiesTableFilterComposer get activityId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LapsTableOrderingComposer extends Composer<_$AppDatabase, $LapsTable> {
  $$LapsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get index => $composableBuilder(
    column: $table.index,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endMeters => $composableBuilder(
    column: $table.endMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startLat => $composableBuilder(
    column: $table.startLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startLon => $composableBuilder(
    column: $table.startLon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endLat => $composableBuilder(
    column: $table.endLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endLon => $composableBuilder(
    column: $table.endLon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetFast => $composableBuilder(
    column: $table.targetFast,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetSlow => $composableBuilder(
    column: $table.targetSlow,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivitiesTableOrderingComposer get activityId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LapsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LapsTable> {
  $$LapsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get index =>
      $composableBuilder(column: $table.index, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => column,
  );

  GeneratedColumn<double> get endMeters =>
      $composableBuilder(column: $table.endMeters, builder: (column) => column);

  GeneratedColumn<double> get startLat =>
      $composableBuilder(column: $table.startLat, builder: (column) => column);

  GeneratedColumn<double> get startLon =>
      $composableBuilder(column: $table.startLon, builder: (column) => column);

  GeneratedColumn<double> get endLat =>
      $composableBuilder(column: $table.endLat, builder: (column) => column);

  GeneratedColumn<double> get endLon =>
      $composableBuilder(column: $table.endLon, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get targetFast => $composableBuilder(
    column: $table.targetFast,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetSlow => $composableBuilder(
    column: $table.targetSlow,
    builder: (column) => column,
  );

  $$ActivitiesTableAnnotationComposer get activityId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LapsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LapsTable,
          LapRow,
          $$LapsTableFilterComposer,
          $$LapsTableOrderingComposer,
          $$LapsTableAnnotationComposer,
          $$LapsTableCreateCompanionBuilder,
          $$LapsTableUpdateCompanionBuilder,
          (LapRow, $$LapsTableReferences),
          LapRow,
          PrefetchHooks Function({bool activityId})
        > {
  $$LapsTableTableManager(_$AppDatabase db, $LapsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LapsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LapsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LapsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<int> index = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<DateTime> endTime = const Value.absent(),
                Value<double> startMeters = const Value.absent(),
                Value<double> endMeters = const Value.absent(),
                Value<double> startLat = const Value.absent(),
                Value<double> startLon = const Value.absent(),
                Value<double> endLat = const Value.absent(),
                Value<double> endLon = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<double> elevationGain = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<double?> targetFast = const Value.absent(),
                Value<double?> targetSlow = const Value.absent(),
              }) => LapsCompanion(
                id: id,
                activityId: activityId,
                index: index,
                startTime: startTime,
                endTime: endTime,
                startMeters: startMeters,
                endMeters: endMeters,
                startLat: startLat,
                startLon: startLon,
                endLat: endLat,
                endLon: endLon,
                durationMs: durationMs,
                elevationGain: elevationGain,
                label: label,
                kind: kind,
                targetFast: targetFast,
                targetSlow: targetSlow,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String activityId,
                required int index,
                required DateTime startTime,
                required DateTime endTime,
                required double startMeters,
                required double endMeters,
                required double startLat,
                required double startLon,
                required double endLat,
                required double endLon,
                required int durationMs,
                Value<double> elevationGain = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<double?> targetFast = const Value.absent(),
                Value<double?> targetSlow = const Value.absent(),
              }) => LapsCompanion.insert(
                id: id,
                activityId: activityId,
                index: index,
                startTime: startTime,
                endTime: endTime,
                startMeters: startMeters,
                endMeters: endMeters,
                startLat: startLat,
                startLon: startLon,
                endLat: endLat,
                endLon: endLon,
                durationMs: durationMs,
                elevationGain: elevationGain,
                label: label,
                kind: kind,
                targetFast: targetFast,
                targetSlow: targetSlow,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$LapsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (activityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activityId,
                                referencedTable: $$LapsTableReferences
                                    ._activityIdTable(db),
                                referencedColumn: $$LapsTableReferences
                                    ._activityIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LapsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LapsTable,
      LapRow,
      $$LapsTableFilterComposer,
      $$LapsTableOrderingComposer,
      $$LapsTableAnnotationComposer,
      $$LapsTableCreateCompanionBuilder,
      $$LapsTableUpdateCompanionBuilder,
      (LapRow, $$LapsTableReferences),
      LapRow,
      PrefetchHooks Function({bool activityId})
    >;
typedef $$LoopsTableCreateCompanionBuilder =
    LoopsCompanion Function({
      Value<int> id,
      required String activityId,
      required int index,
      required DateTime startTime,
      required DateTime endTime,
      required double startMeters,
      required double endMeters,
      required double startLat,
      required double startLon,
      required int durationMs,
      Value<double> elevationGain,
      Value<bool> autoDetected,
    });
typedef $$LoopsTableUpdateCompanionBuilder =
    LoopsCompanion Function({
      Value<int> id,
      Value<String> activityId,
      Value<int> index,
      Value<DateTime> startTime,
      Value<DateTime> endTime,
      Value<double> startMeters,
      Value<double> endMeters,
      Value<double> startLat,
      Value<double> startLon,
      Value<int> durationMs,
      Value<double> elevationGain,
      Value<bool> autoDetected,
    });

final class $$LoopsTableReferences
    extends BaseReferences<_$AppDatabase, $LoopsTable, LoopRow> {
  $$LoopsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ActivitiesTable _activityIdTable(_$AppDatabase db) => db.activities
      .createAlias($_aliasNameGenerator(db.loops.activityId, db.activities.id));

  $$ActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<String>('activity_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LoopsTableFilterComposer extends Composer<_$AppDatabase, $LoopsTable> {
  $$LoopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get index => $composableBuilder(
    column: $table.index,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endMeters => $composableBuilder(
    column: $table.endMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startLat => $composableBuilder(
    column: $table.startLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startLon => $composableBuilder(
    column: $table.startLon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoDetected => $composableBuilder(
    column: $table.autoDetected,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivitiesTableFilterComposer get activityId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoopsTableOrderingComposer
    extends Composer<_$AppDatabase, $LoopsTable> {
  $$LoopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get index => $composableBuilder(
    column: $table.index,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endMeters => $composableBuilder(
    column: $table.endMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startLat => $composableBuilder(
    column: $table.startLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startLon => $composableBuilder(
    column: $table.startLon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoDetected => $composableBuilder(
    column: $table.autoDetected,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivitiesTableOrderingComposer get activityId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoopsTable> {
  $$LoopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get index =>
      $composableBuilder(column: $table.index, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => column,
  );

  GeneratedColumn<double> get endMeters =>
      $composableBuilder(column: $table.endMeters, builder: (column) => column);

  GeneratedColumn<double> get startLat =>
      $composableBuilder(column: $table.startLat, builder: (column) => column);

  GeneratedColumn<double> get startLon =>
      $composableBuilder(column: $table.startLon, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoDetected => $composableBuilder(
    column: $table.autoDetected,
    builder: (column) => column,
  );

  $$ActivitiesTableAnnotationComposer get activityId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoopsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoopsTable,
          LoopRow,
          $$LoopsTableFilterComposer,
          $$LoopsTableOrderingComposer,
          $$LoopsTableAnnotationComposer,
          $$LoopsTableCreateCompanionBuilder,
          $$LoopsTableUpdateCompanionBuilder,
          (LoopRow, $$LoopsTableReferences),
          LoopRow,
          PrefetchHooks Function({bool activityId})
        > {
  $$LoopsTableTableManager(_$AppDatabase db, $LoopsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<int> index = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<DateTime> endTime = const Value.absent(),
                Value<double> startMeters = const Value.absent(),
                Value<double> endMeters = const Value.absent(),
                Value<double> startLat = const Value.absent(),
                Value<double> startLon = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<double> elevationGain = const Value.absent(),
                Value<bool> autoDetected = const Value.absent(),
              }) => LoopsCompanion(
                id: id,
                activityId: activityId,
                index: index,
                startTime: startTime,
                endTime: endTime,
                startMeters: startMeters,
                endMeters: endMeters,
                startLat: startLat,
                startLon: startLon,
                durationMs: durationMs,
                elevationGain: elevationGain,
                autoDetected: autoDetected,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String activityId,
                required int index,
                required DateTime startTime,
                required DateTime endTime,
                required double startMeters,
                required double endMeters,
                required double startLat,
                required double startLon,
                required int durationMs,
                Value<double> elevationGain = const Value.absent(),
                Value<bool> autoDetected = const Value.absent(),
              }) => LoopsCompanion.insert(
                id: id,
                activityId: activityId,
                index: index,
                startTime: startTime,
                endTime: endTime,
                startMeters: startMeters,
                endMeters: endMeters,
                startLat: startLat,
                startLon: startLon,
                durationMs: durationMs,
                elevationGain: elevationGain,
                autoDetected: autoDetected,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$LoopsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (activityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activityId,
                                referencedTable: $$LoopsTableReferences
                                    ._activityIdTable(db),
                                referencedColumn: $$LoopsTableReferences
                                    ._activityIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LoopsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoopsTable,
      LoopRow,
      $$LoopsTableFilterComposer,
      $$LoopsTableOrderingComposer,
      $$LoopsTableAnnotationComposer,
      $$LoopsTableCreateCompanionBuilder,
      $$LoopsTableUpdateCompanionBuilder,
      (LoopRow, $$LoopsTableReferences),
      LoopRow,
      PrefetchHooks Function({bool activityId})
    >;
typedef $$MilestonesTableCreateCompanionBuilder =
    MilestonesCompanion Function({
      Value<int> id,
      required String activityId,
      required double meters,
      required String label,
      required DateTime crossedAt,
      required int movingMs,
      required double paceSecondsPerKm,
      required double speedKmh,
      Value<int?> previousBestSeconds,
      Value<bool> isPersonalRecord,
    });
typedef $$MilestonesTableUpdateCompanionBuilder =
    MilestonesCompanion Function({
      Value<int> id,
      Value<String> activityId,
      Value<double> meters,
      Value<String> label,
      Value<DateTime> crossedAt,
      Value<int> movingMs,
      Value<double> paceSecondsPerKm,
      Value<double> speedKmh,
      Value<int?> previousBestSeconds,
      Value<bool> isPersonalRecord,
    });

final class $$MilestonesTableReferences
    extends BaseReferences<_$AppDatabase, $MilestonesTable, MilestoneRow> {
  $$MilestonesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ActivitiesTable _activityIdTable(_$AppDatabase db) =>
      db.activities.createAlias(
        $_aliasNameGenerator(db.milestones.activityId, db.activities.id),
      );

  $$ActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<String>('activity_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MilestonesTableFilterComposer
    extends Composer<_$AppDatabase, $MilestonesTable> {
  $$MilestonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get meters => $composableBuilder(
    column: $table.meters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get crossedAt => $composableBuilder(
    column: $table.crossedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get movingMs => $composableBuilder(
    column: $table.movingMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get paceSecondsPerKm => $composableBuilder(
    column: $table.paceSecondsPerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPersonalRecord => $composableBuilder(
    column: $table.isPersonalRecord,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivitiesTableFilterComposer get activityId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestonesTableOrderingComposer
    extends Composer<_$AppDatabase, $MilestonesTable> {
  $$MilestonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get meters => $composableBuilder(
    column: $table.meters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get crossedAt => $composableBuilder(
    column: $table.crossedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get movingMs => $composableBuilder(
    column: $table.movingMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get paceSecondsPerKm => $composableBuilder(
    column: $table.paceSecondsPerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPersonalRecord => $composableBuilder(
    column: $table.isPersonalRecord,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivitiesTableOrderingComposer get activityId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MilestonesTable> {
  $$MilestonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get meters =>
      $composableBuilder(column: $table.meters, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<DateTime> get crossedAt =>
      $composableBuilder(column: $table.crossedAt, builder: (column) => column);

  GeneratedColumn<int> get movingMs =>
      $composableBuilder(column: $table.movingMs, builder: (column) => column);

  GeneratedColumn<double> get paceSecondsPerKm => $composableBuilder(
    column: $table.paceSecondsPerKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get speedKmh =>
      $composableBuilder(column: $table.speedKmh, builder: (column) => column);

  GeneratedColumn<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPersonalRecord => $composableBuilder(
    column: $table.isPersonalRecord,
    builder: (column) => column,
  );

  $$ActivitiesTableAnnotationComposer get activityId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MilestonesTable,
          MilestoneRow,
          $$MilestonesTableFilterComposer,
          $$MilestonesTableOrderingComposer,
          $$MilestonesTableAnnotationComposer,
          $$MilestonesTableCreateCompanionBuilder,
          $$MilestonesTableUpdateCompanionBuilder,
          (MilestoneRow, $$MilestonesTableReferences),
          MilestoneRow,
          PrefetchHooks Function({bool activityId})
        > {
  $$MilestonesTableTableManager(_$AppDatabase db, $MilestonesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MilestonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MilestonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MilestonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<double> meters = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<DateTime> crossedAt = const Value.absent(),
                Value<int> movingMs = const Value.absent(),
                Value<double> paceSecondsPerKm = const Value.absent(),
                Value<double> speedKmh = const Value.absent(),
                Value<int?> previousBestSeconds = const Value.absent(),
                Value<bool> isPersonalRecord = const Value.absent(),
              }) => MilestonesCompanion(
                id: id,
                activityId: activityId,
                meters: meters,
                label: label,
                crossedAt: crossedAt,
                movingMs: movingMs,
                paceSecondsPerKm: paceSecondsPerKm,
                speedKmh: speedKmh,
                previousBestSeconds: previousBestSeconds,
                isPersonalRecord: isPersonalRecord,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String activityId,
                required double meters,
                required String label,
                required DateTime crossedAt,
                required int movingMs,
                required double paceSecondsPerKm,
                required double speedKmh,
                Value<int?> previousBestSeconds = const Value.absent(),
                Value<bool> isPersonalRecord = const Value.absent(),
              }) => MilestonesCompanion.insert(
                id: id,
                activityId: activityId,
                meters: meters,
                label: label,
                crossedAt: crossedAt,
                movingMs: movingMs,
                paceSecondsPerKm: paceSecondsPerKm,
                speedKmh: speedKmh,
                previousBestSeconds: previousBestSeconds,
                isPersonalRecord: isPersonalRecord,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MilestonesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (activityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activityId,
                                referencedTable: $$MilestonesTableReferences
                                    ._activityIdTable(db),
                                referencedColumn: $$MilestonesTableReferences
                                    ._activityIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MilestonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MilestonesTable,
      MilestoneRow,
      $$MilestonesTableFilterComposer,
      $$MilestonesTableOrderingComposer,
      $$MilestonesTableAnnotationComposer,
      $$MilestonesTableCreateCompanionBuilder,
      $$MilestonesTableUpdateCompanionBuilder,
      (MilestoneRow, $$MilestonesTableReferences),
      MilestoneRow,
      PrefetchHooks Function({bool activityId})
    >;
typedef $$PersonalRecordsTableCreateCompanionBuilder =
    PersonalRecordsCompanion Function({
      Value<int> id,
      required double distanceMeters,
      required String label,
      required int bestSeconds,
      required DateTime achievedAt,
      required String activityId,
      Value<int?> previousBestSeconds,
      Value<DateTime?> previousAchievedAt,
      Value<double> startMetersInActivity,
    });
typedef $$PersonalRecordsTableUpdateCompanionBuilder =
    PersonalRecordsCompanion Function({
      Value<int> id,
      Value<double> distanceMeters,
      Value<String> label,
      Value<int> bestSeconds,
      Value<DateTime> achievedAt,
      Value<String> activityId,
      Value<int?> previousBestSeconds,
      Value<DateTime?> previousAchievedAt,
      Value<double> startMetersInActivity,
    });

class $$PersonalRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $PersonalRecordsTable> {
  $$PersonalRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestSeconds => $composableBuilder(
    column: $table.bestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get previousAchievedAt => $composableBuilder(
    column: $table.previousAchievedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startMetersInActivity => $composableBuilder(
    column: $table.startMetersInActivity,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonalRecordsTable> {
  $$PersonalRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestSeconds => $composableBuilder(
    column: $table.bestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get previousAchievedAt => $composableBuilder(
    column: $table.previousAchievedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startMetersInActivity => $composableBuilder(
    column: $table.startMetersInActivity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonalRecordsTable> {
  $$PersonalRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get bestSeconds => $composableBuilder(
    column: $table.bestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get previousAchievedAt => $composableBuilder(
    column: $table.previousAchievedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get startMetersInActivity => $composableBuilder(
    column: $table.startMetersInActivity,
    builder: (column) => column,
  );
}

class $$PersonalRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonalRecordsTable,
          PersonalRecordRow,
          $$PersonalRecordsTableFilterComposer,
          $$PersonalRecordsTableOrderingComposer,
          $$PersonalRecordsTableAnnotationComposer,
          $$PersonalRecordsTableCreateCompanionBuilder,
          $$PersonalRecordsTableUpdateCompanionBuilder,
          (
            PersonalRecordRow,
            BaseReferences<
              _$AppDatabase,
              $PersonalRecordsTable,
              PersonalRecordRow
            >,
          ),
          PersonalRecordRow,
          PrefetchHooks Function()
        > {
  $$PersonalRecordsTableTableManager(
    _$AppDatabase db,
    $PersonalRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonalRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonalRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> distanceMeters = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> bestSeconds = const Value.absent(),
                Value<DateTime> achievedAt = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<int?> previousBestSeconds = const Value.absent(),
                Value<DateTime?> previousAchievedAt = const Value.absent(),
                Value<double> startMetersInActivity = const Value.absent(),
              }) => PersonalRecordsCompanion(
                id: id,
                distanceMeters: distanceMeters,
                label: label,
                bestSeconds: bestSeconds,
                achievedAt: achievedAt,
                activityId: activityId,
                previousBestSeconds: previousBestSeconds,
                previousAchievedAt: previousAchievedAt,
                startMetersInActivity: startMetersInActivity,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double distanceMeters,
                required String label,
                required int bestSeconds,
                required DateTime achievedAt,
                required String activityId,
                Value<int?> previousBestSeconds = const Value.absent(),
                Value<DateTime?> previousAchievedAt = const Value.absent(),
                Value<double> startMetersInActivity = const Value.absent(),
              }) => PersonalRecordsCompanion.insert(
                id: id,
                distanceMeters: distanceMeters,
                label: label,
                bestSeconds: bestSeconds,
                achievedAt: achievedAt,
                activityId: activityId,
                previousBestSeconds: previousBestSeconds,
                previousAchievedAt: previousAchievedAt,
                startMetersInActivity: startMetersInActivity,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonalRecordsTable,
      PersonalRecordRow,
      $$PersonalRecordsTableFilterComposer,
      $$PersonalRecordsTableOrderingComposer,
      $$PersonalRecordsTableAnnotationComposer,
      $$PersonalRecordsTableCreateCompanionBuilder,
      $$PersonalRecordsTableUpdateCompanionBuilder,
      (
        PersonalRecordRow,
        BaseReferences<_$AppDatabase, $PersonalRecordsTable, PersonalRecordRow>,
      ),
      PersonalRecordRow,
      PrefetchHooks Function()
    >;
typedef $$PersonalRecordHistoryTableCreateCompanionBuilder =
    PersonalRecordHistoryCompanion Function({
      Value<int> id,
      required double distanceMeters,
      required String label,
      required int bestSeconds,
      Value<int?> previousBestSeconds,
      required DateTime achievedAt,
      required String activityId,
      Value<int?> improvementSeconds,
    });
typedef $$PersonalRecordHistoryTableUpdateCompanionBuilder =
    PersonalRecordHistoryCompanion Function({
      Value<int> id,
      Value<double> distanceMeters,
      Value<String> label,
      Value<int> bestSeconds,
      Value<int?> previousBestSeconds,
      Value<DateTime> achievedAt,
      Value<String> activityId,
      Value<int?> improvementSeconds,
    });

class $$PersonalRecordHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $PersonalRecordHistoryTable> {
  $$PersonalRecordHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestSeconds => $composableBuilder(
    column: $table.bestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get improvementSeconds => $composableBuilder(
    column: $table.improvementSeconds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalRecordHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonalRecordHistoryTable> {
  $$PersonalRecordHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestSeconds => $composableBuilder(
    column: $table.bestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get improvementSeconds => $composableBuilder(
    column: $table.improvementSeconds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalRecordHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonalRecordHistoryTable> {
  $$PersonalRecordHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get bestSeconds => $composableBuilder(
    column: $table.bestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get improvementSeconds => $composableBuilder(
    column: $table.improvementSeconds,
    builder: (column) => column,
  );
}

class $$PersonalRecordHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonalRecordHistoryTable,
          PersonalRecordHistoryRow,
          $$PersonalRecordHistoryTableFilterComposer,
          $$PersonalRecordHistoryTableOrderingComposer,
          $$PersonalRecordHistoryTableAnnotationComposer,
          $$PersonalRecordHistoryTableCreateCompanionBuilder,
          $$PersonalRecordHistoryTableUpdateCompanionBuilder,
          (
            PersonalRecordHistoryRow,
            BaseReferences<
              _$AppDatabase,
              $PersonalRecordHistoryTable,
              PersonalRecordHistoryRow
            >,
          ),
          PersonalRecordHistoryRow,
          PrefetchHooks Function()
        > {
  $$PersonalRecordHistoryTableTableManager(
    _$AppDatabase db,
    $PersonalRecordHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalRecordHistoryTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PersonalRecordHistoryTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PersonalRecordHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> distanceMeters = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> bestSeconds = const Value.absent(),
                Value<int?> previousBestSeconds = const Value.absent(),
                Value<DateTime> achievedAt = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<int?> improvementSeconds = const Value.absent(),
              }) => PersonalRecordHistoryCompanion(
                id: id,
                distanceMeters: distanceMeters,
                label: label,
                bestSeconds: bestSeconds,
                previousBestSeconds: previousBestSeconds,
                achievedAt: achievedAt,
                activityId: activityId,
                improvementSeconds: improvementSeconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double distanceMeters,
                required String label,
                required int bestSeconds,
                Value<int?> previousBestSeconds = const Value.absent(),
                required DateTime achievedAt,
                required String activityId,
                Value<int?> improvementSeconds = const Value.absent(),
              }) => PersonalRecordHistoryCompanion.insert(
                id: id,
                distanceMeters: distanceMeters,
                label: label,
                bestSeconds: bestSeconds,
                previousBestSeconds: previousBestSeconds,
                achievedAt: achievedAt,
                activityId: activityId,
                improvementSeconds: improvementSeconds,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalRecordHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonalRecordHistoryTable,
      PersonalRecordHistoryRow,
      $$PersonalRecordHistoryTableFilterComposer,
      $$PersonalRecordHistoryTableOrderingComposer,
      $$PersonalRecordHistoryTableAnnotationComposer,
      $$PersonalRecordHistoryTableCreateCompanionBuilder,
      $$PersonalRecordHistoryTableUpdateCompanionBuilder,
      (
        PersonalRecordHistoryRow,
        BaseReferences<
          _$AppDatabase,
          $PersonalRecordHistoryTable,
          PersonalRecordHistoryRow
        >,
      ),
      PersonalRecordHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$BestEffortsTableCreateCompanionBuilder =
    BestEffortsCompanion Function({
      Value<int> id,
      required String activityId,
      required double distanceMeters,
      required String label,
      required int seconds,
      Value<int?> rank,
      Value<int?> previousBestSeconds,
    });
typedef $$BestEffortsTableUpdateCompanionBuilder =
    BestEffortsCompanion Function({
      Value<int> id,
      Value<String> activityId,
      Value<double> distanceMeters,
      Value<String> label,
      Value<int> seconds,
      Value<int?> rank,
      Value<int?> previousBestSeconds,
    });

final class $$BestEffortsTableReferences
    extends BaseReferences<_$AppDatabase, $BestEffortsTable, BestEffortRow> {
  $$BestEffortsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ActivitiesTable _activityIdTable(_$AppDatabase db) =>
      db.activities.createAlias(
        $_aliasNameGenerator(db.bestEfforts.activityId, db.activities.id),
      );

  $$ActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<String>('activity_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BestEffortsTableFilterComposer
    extends Composer<_$AppDatabase, $BestEffortsTable> {
  $$BestEffortsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivitiesTableFilterComposer get activityId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BestEffortsTableOrderingComposer
    extends Composer<_$AppDatabase, $BestEffortsTable> {
  $$BestEffortsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivitiesTableOrderingComposer get activityId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BestEffortsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BestEffortsTable> {
  $$BestEffortsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<int> get previousBestSeconds => $composableBuilder(
    column: $table.previousBestSeconds,
    builder: (column) => column,
  );

  $$ActivitiesTableAnnotationComposer get activityId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BestEffortsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BestEffortsTable,
          BestEffortRow,
          $$BestEffortsTableFilterComposer,
          $$BestEffortsTableOrderingComposer,
          $$BestEffortsTableAnnotationComposer,
          $$BestEffortsTableCreateCompanionBuilder,
          $$BestEffortsTableUpdateCompanionBuilder,
          (BestEffortRow, $$BestEffortsTableReferences),
          BestEffortRow,
          PrefetchHooks Function({bool activityId})
        > {
  $$BestEffortsTableTableManager(_$AppDatabase db, $BestEffortsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BestEffortsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BestEffortsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BestEffortsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<double> distanceMeters = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<int?> rank = const Value.absent(),
                Value<int?> previousBestSeconds = const Value.absent(),
              }) => BestEffortsCompanion(
                id: id,
                activityId: activityId,
                distanceMeters: distanceMeters,
                label: label,
                seconds: seconds,
                rank: rank,
                previousBestSeconds: previousBestSeconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String activityId,
                required double distanceMeters,
                required String label,
                required int seconds,
                Value<int?> rank = const Value.absent(),
                Value<int?> previousBestSeconds = const Value.absent(),
              }) => BestEffortsCompanion.insert(
                id: id,
                activityId: activityId,
                distanceMeters: distanceMeters,
                label: label,
                seconds: seconds,
                rank: rank,
                previousBestSeconds: previousBestSeconds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BestEffortsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (activityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activityId,
                                referencedTable: $$BestEffortsTableReferences
                                    ._activityIdTable(db),
                                referencedColumn: $$BestEffortsTableReferences
                                    ._activityIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BestEffortsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BestEffortsTable,
      BestEffortRow,
      $$BestEffortsTableFilterComposer,
      $$BestEffortsTableOrderingComposer,
      $$BestEffortsTableAnnotationComposer,
      $$BestEffortsTableCreateCompanionBuilder,
      $$BestEffortsTableUpdateCompanionBuilder,
      (BestEffortRow, $$BestEffortsTableReferences),
      BestEffortRow,
      PrefetchHooks Function({bool activityId})
    >;
typedef $$UserSettingsTableCreateCompanionBuilder =
    UserSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$UserSettingsTableUpdateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$UserSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$UserSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsTable,
          UserSettingRow,
          $$UserSettingsTableFilterComposer,
          $$UserSettingsTableOrderingComposer,
          $$UserSettingsTableAnnotationComposer,
          $$UserSettingsTableCreateCompanionBuilder,
          $$UserSettingsTableUpdateCompanionBuilder,
          (
            UserSettingRow,
            BaseReferences<_$AppDatabase, $UserSettingsTable, UserSettingRow>,
          ),
          UserSettingRow,
          PrefetchHooks Function()
        > {
  $$UserSettingsTableTableManager(_$AppDatabase db, $UserSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => UserSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsTable,
      UserSettingRow,
      $$UserSettingsTableFilterComposer,
      $$UserSettingsTableOrderingComposer,
      $$UserSettingsTableAnnotationComposer,
      $$UserSettingsTableCreateCompanionBuilder,
      $$UserSettingsTableUpdateCompanionBuilder,
      (
        UserSettingRow,
        BaseReferences<_$AppDatabase, $UserSettingsTable, UserSettingRow>,
      ),
      UserSettingRow,
      PrefetchHooks Function()
    >;
typedef $$GearTableCreateCompanionBuilder =
    GearCompanion Function({
      required String id,
      Value<String> kind,
      required String name,
      Value<String?> brand,
      Value<String?> model,
      Value<double> startingMeters,
      Value<double> alertMeters,
      Value<bool> isDefault,
      Value<DateTime?> retiredAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$GearTableUpdateCompanionBuilder =
    GearCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> name,
      Value<String?> brand,
      Value<String?> model,
      Value<double> startingMeters,
      Value<double> alertMeters,
      Value<bool> isDefault,
      Value<DateTime?> retiredAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$GearTableFilterComposer extends Composer<_$AppDatabase, $GearTable> {
  $$GearTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startingMeters => $composableBuilder(
    column: $table.startingMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get alertMeters => $composableBuilder(
    column: $table.alertMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get retiredAt => $composableBuilder(
    column: $table.retiredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GearTableOrderingComposer extends Composer<_$AppDatabase, $GearTable> {
  $$GearTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startingMeters => $composableBuilder(
    column: $table.startingMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get alertMeters => $composableBuilder(
    column: $table.alertMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get retiredAt => $composableBuilder(
    column: $table.retiredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GearTableAnnotationComposer
    extends Composer<_$AppDatabase, $GearTable> {
  $$GearTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<double> get startingMeters => $composableBuilder(
    column: $table.startingMeters,
    builder: (column) => column,
  );

  GeneratedColumn<double> get alertMeters => $composableBuilder(
    column: $table.alertMeters,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<DateTime> get retiredAt =>
      $composableBuilder(column: $table.retiredAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$GearTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GearTable,
          GearRow,
          $$GearTableFilterComposer,
          $$GearTableOrderingComposer,
          $$GearTableAnnotationComposer,
          $$GearTableCreateCompanionBuilder,
          $$GearTableUpdateCompanionBuilder,
          (GearRow, BaseReferences<_$AppDatabase, $GearTable, GearRow>),
          GearRow,
          PrefetchHooks Function()
        > {
  $$GearTableTableManager(_$AppDatabase db, $GearTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GearTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GearTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GearTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<double> startingMeters = const Value.absent(),
                Value<double> alertMeters = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime?> retiredAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GearCompanion(
                id: id,
                kind: kind,
                name: name,
                brand: brand,
                model: model,
                startingMeters: startingMeters,
                alertMeters: alertMeters,
                isDefault: isDefault,
                retiredAt: retiredAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> kind = const Value.absent(),
                required String name,
                Value<String?> brand = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<double> startingMeters = const Value.absent(),
                Value<double> alertMeters = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime?> retiredAt = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => GearCompanion.insert(
                id: id,
                kind: kind,
                name: name,
                brand: brand,
                model: model,
                startingMeters: startingMeters,
                alertMeters: alertMeters,
                isDefault: isDefault,
                retiredAt: retiredAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GearTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GearTable,
      GearRow,
      $$GearTableFilterComposer,
      $$GearTableOrderingComposer,
      $$GearTableAnnotationComposer,
      $$GearTableCreateCompanionBuilder,
      $$GearTableUpdateCompanionBuilder,
      (GearRow, BaseReferences<_$AppDatabase, $GearTable, GearRow>),
      GearRow,
      PrefetchHooks Function()
    >;
typedef $$ActivityPhotosTableCreateCompanionBuilder =
    ActivityPhotosCompanion Function({
      required String id,
      required String activityId,
      required String path,
      required DateTime addedAt,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$ActivityPhotosTableUpdateCompanionBuilder =
    ActivityPhotosCompanion Function({
      Value<String> id,
      Value<String> activityId,
      Value<String> path,
      Value<DateTime> addedAt,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$ActivityPhotosTableReferences
    extends
        BaseReferences<_$AppDatabase, $ActivityPhotosTable, ActivityPhotoRow> {
  $$ActivityPhotosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ActivitiesTable _activityIdTable(_$AppDatabase db) =>
      db.activities.createAlias(
        $_aliasNameGenerator(db.activityPhotos.activityId, db.activities.id),
      );

  $$ActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<String>('activity_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActivityPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityPhotosTable> {
  $$ActivityPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivitiesTableFilterComposer get activityId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityPhotosTable> {
  $$ActivityPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivitiesTableOrderingComposer get activityId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityPhotosTable> {
  $$ActivityPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$ActivitiesTableAnnotationComposer get activityId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityPhotosTable,
          ActivityPhotoRow,
          $$ActivityPhotosTableFilterComposer,
          $$ActivityPhotosTableOrderingComposer,
          $$ActivityPhotosTableAnnotationComposer,
          $$ActivityPhotosTableCreateCompanionBuilder,
          $$ActivityPhotosTableUpdateCompanionBuilder,
          (ActivityPhotoRow, $$ActivityPhotosTableReferences),
          ActivityPhotoRow,
          PrefetchHooks Function({bool activityId})
        > {
  $$ActivityPhotosTableTableManager(
    _$AppDatabase db,
    $ActivityPhotosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivityPhotosCompanion(
                id: id,
                activityId: activityId,
                path: path,
                addedAt: addedAt,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String activityId,
                required String path,
                required DateTime addedAt,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivityPhotosCompanion.insert(
                id: id,
                activityId: activityId,
                path: path,
                addedAt: addedAt,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ActivityPhotosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (activityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activityId,
                                referencedTable: $$ActivityPhotosTableReferences
                                    ._activityIdTable(db),
                                referencedColumn:
                                    $$ActivityPhotosTableReferences
                                        ._activityIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ActivityPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityPhotosTable,
      ActivityPhotoRow,
      $$ActivityPhotosTableFilterComposer,
      $$ActivityPhotosTableOrderingComposer,
      $$ActivityPhotosTableAnnotationComposer,
      $$ActivityPhotosTableCreateCompanionBuilder,
      $$ActivityPhotosTableUpdateCompanionBuilder,
      (ActivityPhotoRow, $$ActivityPhotosTableReferences),
      ActivityPhotoRow,
      PrefetchHooks Function({bool activityId})
    >;
typedef $$SegmentsTableCreateCompanionBuilder =
    SegmentsCompanion Function({
      required String id,
      required String name,
      required double distanceMeters,
      required String pointsJson,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$SegmentsTableUpdateCompanionBuilder =
    SegmentsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<double> distanceMeters,
      Value<String> pointsJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$SegmentsTableReferences
    extends BaseReferences<_$AppDatabase, $SegmentsTable, SegmentRow> {
  $$SegmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SegmentEffortsTable, List<SegmentEffortRecord>>
  _segmentEffortsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.segmentEfforts,
    aliasName: $_aliasNameGenerator(
      db.segments.id,
      db.segmentEfforts.segmentId,
    ),
  );

  $$SegmentEffortsTableProcessedTableManager get segmentEffortsRefs {
    final manager = $$SegmentEffortsTableTableManager(
      $_db,
      $_db.segmentEfforts,
    ).filter((f) => f.segmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_segmentEffortsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SegmentsTableFilterComposer
    extends Composer<_$AppDatabase, $SegmentsTable> {
  $$SegmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pointsJson => $composableBuilder(
    column: $table.pointsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> segmentEffortsRefs(
    Expression<bool> Function($$SegmentEffortsTableFilterComposer f) f,
  ) {
    final $$SegmentEffortsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segmentEfforts,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentEffortsTableFilterComposer(
            $db: $db,
            $table: $db.segmentEfforts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SegmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $SegmentsTable> {
  $$SegmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pointsJson => $composableBuilder(
    column: $table.pointsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SegmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SegmentsTable> {
  $$SegmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pointsJson => $composableBuilder(
    column: $table.pointsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> segmentEffortsRefs<T extends Object>(
    Expression<T> Function($$SegmentEffortsTableAnnotationComposer a) f,
  ) {
    final $$SegmentEffortsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segmentEfforts,
      getReferencedColumn: (t) => t.segmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentEffortsTableAnnotationComposer(
            $db: $db,
            $table: $db.segmentEfforts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SegmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SegmentsTable,
          SegmentRow,
          $$SegmentsTableFilterComposer,
          $$SegmentsTableOrderingComposer,
          $$SegmentsTableAnnotationComposer,
          $$SegmentsTableCreateCompanionBuilder,
          $$SegmentsTableUpdateCompanionBuilder,
          (SegmentRow, $$SegmentsTableReferences),
          SegmentRow,
          PrefetchHooks Function({bool segmentEffortsRefs})
        > {
  $$SegmentsTableTableManager(_$AppDatabase db, $SegmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SegmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SegmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SegmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> distanceMeters = const Value.absent(),
                Value<String> pointsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SegmentsCompanion(
                id: id,
                name: name,
                distanceMeters: distanceMeters,
                pointsJson: pointsJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required double distanceMeters,
                required String pointsJson,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SegmentsCompanion.insert(
                id: id,
                name: name,
                distanceMeters: distanceMeters,
                pointsJson: pointsJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SegmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({segmentEffortsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (segmentEffortsRefs) db.segmentEfforts,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (segmentEffortsRefs)
                    await $_getPrefetchedData<
                      SegmentRow,
                      $SegmentsTable,
                      SegmentEffortRecord
                    >(
                      currentTable: table,
                      referencedTable: $$SegmentsTableReferences
                          ._segmentEffortsRefsTable(db),
                      managerFromTypedResult: (p0) => $$SegmentsTableReferences(
                        db,
                        table,
                        p0,
                      ).segmentEffortsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.segmentId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SegmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SegmentsTable,
      SegmentRow,
      $$SegmentsTableFilterComposer,
      $$SegmentsTableOrderingComposer,
      $$SegmentsTableAnnotationComposer,
      $$SegmentsTableCreateCompanionBuilder,
      $$SegmentsTableUpdateCompanionBuilder,
      (SegmentRow, $$SegmentsTableReferences),
      SegmentRow,
      PrefetchHooks Function({bool segmentEffortsRefs})
    >;
typedef $$SegmentEffortsTableCreateCompanionBuilder =
    SegmentEffortsCompanion Function({
      Value<int> id,
      required String segmentId,
      required String activityId,
      required DateTime startTime,
      required int elapsedMs,
      required double startMeters,
      required double endMeters,
    });
typedef $$SegmentEffortsTableUpdateCompanionBuilder =
    SegmentEffortsCompanion Function({
      Value<int> id,
      Value<String> segmentId,
      Value<String> activityId,
      Value<DateTime> startTime,
      Value<int> elapsedMs,
      Value<double> startMeters,
      Value<double> endMeters,
    });

final class $$SegmentEffortsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SegmentEffortsTable,
          SegmentEffortRecord
        > {
  $$SegmentEffortsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SegmentsTable _segmentIdTable(_$AppDatabase db) =>
      db.segments.createAlias(
        $_aliasNameGenerator(db.segmentEfforts.segmentId, db.segments.id),
      );

  $$SegmentsTableProcessedTableManager get segmentId {
    final $_column = $_itemColumn<String>('segment_id')!;

    final manager = $$SegmentsTableTableManager(
      $_db,
      $_db.segments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_segmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ActivitiesTable _activityIdTable(_$AppDatabase db) =>
      db.activities.createAlias(
        $_aliasNameGenerator(db.segmentEfforts.activityId, db.activities.id),
      );

  $$ActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<String>('activity_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SegmentEffortsTableFilterComposer
    extends Composer<_$AppDatabase, $SegmentEffortsTable> {
  $$SegmentEffortsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endMeters => $composableBuilder(
    column: $table.endMeters,
    builder: (column) => ColumnFilters(column),
  );

  $$SegmentsTableFilterComposer get segmentId {
    final $$SegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableFilterComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ActivitiesTableFilterComposer get activityId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentEffortsTableOrderingComposer
    extends Composer<_$AppDatabase, $SegmentEffortsTable> {
  $$SegmentEffortsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endMeters => $composableBuilder(
    column: $table.endMeters,
    builder: (column) => ColumnOrderings(column),
  );

  $$SegmentsTableOrderingComposer get segmentId {
    final $$SegmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableOrderingComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ActivitiesTableOrderingComposer get activityId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentEffortsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SegmentEffortsTable> {
  $$SegmentEffortsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<double> get startMeters => $composableBuilder(
    column: $table.startMeters,
    builder: (column) => column,
  );

  GeneratedColumn<double> get endMeters =>
      $composableBuilder(column: $table.endMeters, builder: (column) => column);

  $$SegmentsTableAnnotationComposer get segmentId {
    final $$SegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.segmentId,
      referencedTable: $db.segments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.segments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ActivitiesTableAnnotationComposer get activityId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentEffortsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SegmentEffortsTable,
          SegmentEffortRecord,
          $$SegmentEffortsTableFilterComposer,
          $$SegmentEffortsTableOrderingComposer,
          $$SegmentEffortsTableAnnotationComposer,
          $$SegmentEffortsTableCreateCompanionBuilder,
          $$SegmentEffortsTableUpdateCompanionBuilder,
          (SegmentEffortRecord, $$SegmentEffortsTableReferences),
          SegmentEffortRecord,
          PrefetchHooks Function({bool segmentId, bool activityId})
        > {
  $$SegmentEffortsTableTableManager(
    _$AppDatabase db,
    $SegmentEffortsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SegmentEffortsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SegmentEffortsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SegmentEffortsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> segmentId = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<double> startMeters = const Value.absent(),
                Value<double> endMeters = const Value.absent(),
              }) => SegmentEffortsCompanion(
                id: id,
                segmentId: segmentId,
                activityId: activityId,
                startTime: startTime,
                elapsedMs: elapsedMs,
                startMeters: startMeters,
                endMeters: endMeters,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String segmentId,
                required String activityId,
                required DateTime startTime,
                required int elapsedMs,
                required double startMeters,
                required double endMeters,
              }) => SegmentEffortsCompanion.insert(
                id: id,
                segmentId: segmentId,
                activityId: activityId,
                startTime: startTime,
                elapsedMs: elapsedMs,
                startMeters: startMeters,
                endMeters: endMeters,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SegmentEffortsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({segmentId = false, activityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (segmentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.segmentId,
                                referencedTable: $$SegmentEffortsTableReferences
                                    ._segmentIdTable(db),
                                referencedColumn:
                                    $$SegmentEffortsTableReferences
                                        ._segmentIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (activityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activityId,
                                referencedTable: $$SegmentEffortsTableReferences
                                    ._activityIdTable(db),
                                referencedColumn:
                                    $$SegmentEffortsTableReferences
                                        ._activityIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SegmentEffortsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SegmentEffortsTable,
      SegmentEffortRecord,
      $$SegmentEffortsTableFilterComposer,
      $$SegmentEffortsTableOrderingComposer,
      $$SegmentEffortsTableAnnotationComposer,
      $$SegmentEffortsTableCreateCompanionBuilder,
      $$SegmentEffortsTableUpdateCompanionBuilder,
      (SegmentEffortRecord, $$SegmentEffortsTableReferences),
      SegmentEffortRecord,
      PrefetchHooks Function({bool segmentId, bool activityId})
    >;
typedef $$RoutesTableCreateCompanionBuilder =
    RoutesCompanion Function({
      required String id,
      required String name,
      required double distanceMeters,
      Value<double?> elevationGain,
      required String pointsJson,
      Value<String?> elevationsJson,
      Value<String?> sourceActivityId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$RoutesTableUpdateCompanionBuilder =
    RoutesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<double> distanceMeters,
      Value<double?> elevationGain,
      Value<String> pointsJson,
      Value<String?> elevationsJson,
      Value<String?> sourceActivityId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$RoutesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutesTable> {
  $$RoutesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pointsJson => $composableBuilder(
    column: $table.pointsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get elevationsJson => $composableBuilder(
    column: $table.elevationsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceActivityId => $composableBuilder(
    column: $table.sourceActivityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoutesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutesTable> {
  $$RoutesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pointsJson => $composableBuilder(
    column: $table.pointsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get elevationsJson => $composableBuilder(
    column: $table.elevationsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceActivityId => $composableBuilder(
    column: $table.sourceActivityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutesTable> {
  $$RoutesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => column,
  );

  GeneratedColumn<double> get elevationGain => $composableBuilder(
    column: $table.elevationGain,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pointsJson => $composableBuilder(
    column: $table.pointsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get elevationsJson => $composableBuilder(
    column: $table.elevationsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceActivityId => $composableBuilder(
    column: $table.sourceActivityId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RoutesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutesTable,
          RouteRow,
          $$RoutesTableFilterComposer,
          $$RoutesTableOrderingComposer,
          $$RoutesTableAnnotationComposer,
          $$RoutesTableCreateCompanionBuilder,
          $$RoutesTableUpdateCompanionBuilder,
          (RouteRow, BaseReferences<_$AppDatabase, $RoutesTable, RouteRow>),
          RouteRow,
          PrefetchHooks Function()
        > {
  $$RoutesTableTableManager(_$AppDatabase db, $RoutesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> distanceMeters = const Value.absent(),
                Value<double?> elevationGain = const Value.absent(),
                Value<String> pointsJson = const Value.absent(),
                Value<String?> elevationsJson = const Value.absent(),
                Value<String?> sourceActivityId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutesCompanion(
                id: id,
                name: name,
                distanceMeters: distanceMeters,
                elevationGain: elevationGain,
                pointsJson: pointsJson,
                elevationsJson: elevationsJson,
                sourceActivityId: sourceActivityId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required double distanceMeters,
                Value<double?> elevationGain = const Value.absent(),
                required String pointsJson,
                Value<String?> elevationsJson = const Value.absent(),
                Value<String?> sourceActivityId = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => RoutesCompanion.insert(
                id: id,
                name: name,
                distanceMeters: distanceMeters,
                elevationGain: elevationGain,
                pointsJson: pointsJson,
                elevationsJson: elevationsJson,
                sourceActivityId: sourceActivityId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutesTable,
      RouteRow,
      $$RoutesTableFilterComposer,
      $$RoutesTableOrderingComposer,
      $$RoutesTableAnnotationComposer,
      $$RoutesTableCreateCompanionBuilder,
      $$RoutesTableUpdateCompanionBuilder,
      (RouteRow, BaseReferences<_$AppDatabase, $RoutesTable, RouteRow>),
      RouteRow,
      PrefetchHooks Function()
    >;
typedef $$ActivityWeatherTableCreateCompanionBuilder =
    ActivityWeatherCompanion Function({
      required String activityId,
      required double temperature,
      required double feelsLike,
      required double humidity,
      required double windKmh,
      required int code,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$ActivityWeatherTableUpdateCompanionBuilder =
    ActivityWeatherCompanion Function({
      Value<String> activityId,
      Value<double> temperature,
      Value<double> feelsLike,
      Value<double> humidity,
      Value<double> windKmh,
      Value<int> code,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

final class $$ActivityWeatherTableReferences
    extends BaseReferences<_$AppDatabase, $ActivityWeatherTable, WeatherRow> {
  $$ActivityWeatherTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ActivitiesTable _activityIdTable(_$AppDatabase db) =>
      db.activities.createAlias(
        $_aliasNameGenerator(db.activityWeather.activityId, db.activities.id),
      );

  $$ActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<String>('activity_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActivityWeatherTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityWeatherTable> {
  $$ActivityWeatherTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get feelsLike => $composableBuilder(
    column: $table.feelsLike,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get humidity => $composableBuilder(
    column: $table.humidity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get windKmh => $composableBuilder(
    column: $table.windKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivitiesTableFilterComposer get activityId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityWeatherTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityWeatherTable> {
  $$ActivityWeatherTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get feelsLike => $composableBuilder(
    column: $table.feelsLike,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get humidity => $composableBuilder(
    column: $table.humidity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get windKmh => $composableBuilder(
    column: $table.windKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivitiesTableOrderingComposer get activityId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityWeatherTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityWeatherTable> {
  $$ActivityWeatherTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => column,
  );

  GeneratedColumn<double> get feelsLike =>
      $composableBuilder(column: $table.feelsLike, builder: (column) => column);

  GeneratedColumn<double> get humidity =>
      $composableBuilder(column: $table.humidity, builder: (column) => column);

  GeneratedColumn<double> get windKmh =>
      $composableBuilder(column: $table.windKmh, builder: (column) => column);

  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  $$ActivitiesTableAnnotationComposer get activityId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityWeatherTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityWeatherTable,
          WeatherRow,
          $$ActivityWeatherTableFilterComposer,
          $$ActivityWeatherTableOrderingComposer,
          $$ActivityWeatherTableAnnotationComposer,
          $$ActivityWeatherTableCreateCompanionBuilder,
          $$ActivityWeatherTableUpdateCompanionBuilder,
          (WeatherRow, $$ActivityWeatherTableReferences),
          WeatherRow,
          PrefetchHooks Function({bool activityId})
        > {
  $$ActivityWeatherTableTableManager(
    _$AppDatabase db,
    $ActivityWeatherTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityWeatherTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityWeatherTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityWeatherTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> activityId = const Value.absent(),
                Value<double> temperature = const Value.absent(),
                Value<double> feelsLike = const Value.absent(),
                Value<double> humidity = const Value.absent(),
                Value<double> windKmh = const Value.absent(),
                Value<int> code = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivityWeatherCompanion(
                activityId: activityId,
                temperature: temperature,
                feelsLike: feelsLike,
                humidity: humidity,
                windKmh: windKmh,
                code: code,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String activityId,
                required double temperature,
                required double feelsLike,
                required double humidity,
                required double windKmh,
                required int code,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => ActivityWeatherCompanion.insert(
                activityId: activityId,
                temperature: temperature,
                feelsLike: feelsLike,
                humidity: humidity,
                windKmh: windKmh,
                code: code,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ActivityWeatherTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (activityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activityId,
                                referencedTable:
                                    $$ActivityWeatherTableReferences
                                        ._activityIdTable(db),
                                referencedColumn:
                                    $$ActivityWeatherTableReferences
                                        ._activityIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ActivityWeatherTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityWeatherTable,
      WeatherRow,
      $$ActivityWeatherTableFilterComposer,
      $$ActivityWeatherTableOrderingComposer,
      $$ActivityWeatherTableAnnotationComposer,
      $$ActivityWeatherTableCreateCompanionBuilder,
      $$ActivityWeatherTableUpdateCompanionBuilder,
      (WeatherRow, $$ActivityWeatherTableReferences),
      WeatherRow,
      PrefetchHooks Function({bool activityId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$GpsPointsTableTableManager get gpsPoints =>
      $$GpsPointsTableTableManager(_db, _db.gpsPoints);
  $$SplitsTableTableManager get splits =>
      $$SplitsTableTableManager(_db, _db.splits);
  $$LapsTableTableManager get laps => $$LapsTableTableManager(_db, _db.laps);
  $$LoopsTableTableManager get loops =>
      $$LoopsTableTableManager(_db, _db.loops);
  $$MilestonesTableTableManager get milestones =>
      $$MilestonesTableTableManager(_db, _db.milestones);
  $$PersonalRecordsTableTableManager get personalRecords =>
      $$PersonalRecordsTableTableManager(_db, _db.personalRecords);
  $$PersonalRecordHistoryTableTableManager get personalRecordHistory =>
      $$PersonalRecordHistoryTableTableManager(_db, _db.personalRecordHistory);
  $$BestEffortsTableTableManager get bestEfforts =>
      $$BestEffortsTableTableManager(_db, _db.bestEfforts);
  $$UserSettingsTableTableManager get userSettings =>
      $$UserSettingsTableTableManager(_db, _db.userSettings);
  $$GearTableTableManager get gear => $$GearTableTableManager(_db, _db.gear);
  $$ActivityPhotosTableTableManager get activityPhotos =>
      $$ActivityPhotosTableTableManager(_db, _db.activityPhotos);
  $$SegmentsTableTableManager get segments =>
      $$SegmentsTableTableManager(_db, _db.segments);
  $$SegmentEffortsTableTableManager get segmentEfforts =>
      $$SegmentEffortsTableTableManager(_db, _db.segmentEfforts);
  $$RoutesTableTableManager get routes =>
      $$RoutesTableTableManager(_db, _db.routes);
  $$ActivityWeatherTableTableManager get activityWeather =>
      $$ActivityWeatherTableTableManager(_db, _db.activityWeather);
}
