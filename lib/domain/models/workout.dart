import '../engines/daniels.dart';

enum StepKind { warmup, work, recover, cooldown }

/// Which training pace a step aims for.
enum PaceKind { none, easy, marathon, threshold, interval, repetition }

/// One step: a distance or a time, at a pace.
class WorkoutStep {
  const WorkoutStep(
    this.kind, {
    this.meters,
    this.time,
    this.pace = PaceKind.none,
  });

  final StepKind kind;
  final double? meters;
  final Duration? time;
  final PaceKind pace;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    if (meters != null) 'meters': meters,
    if (time != null) 'seconds': time!.inSeconds,
    'pace': pace.name,
  };

  static WorkoutStep fromJson(Map<String, Object?> j) => WorkoutStep(
    StepKind.values.byName(j['kind'] as String),
    meters: (j['meters'] as num?)?.toDouble(),
    time: j['seconds'] == null
        ? null
        : Duration(seconds: (j['seconds'] as num).toInt()),
    pace: PaceKind.values.byName(j['pace'] as String? ?? 'none'),
  );

  /// "400 m", "1 mile", "10 min", "90 s".
  String get amount {
    final m = meters;
    if (m != null) {
      if ((m - 1609.344).abs() < 1) return '1 mile';
      return m >= 1000 && m % 100 == 0
          ? '${(m / 1000).toStringAsFixed(m % 1000 == 0 ? 0 : 1)} km'
          : '${m.round()} m';
    }
    final t = time ?? Duration.zero;
    if (t.inSeconds % 60 == 0) return '${t.inMinutes} min';
    return t.inSeconds < 60
        ? '${t.inSeconds} s'
        : '${t.inMinutes} min ${t.inSeconds % 60} s';
  }
}

/// A step with its place in the workout and its pace target.
class ResolvedStep {
  const ResolvedStep(this.step, {this.rep, this.reps = 1, this.target});

  final WorkoutStep step;

  /// 1-based repeat number for steps in the repeat block.
  final int? rep;
  final int reps;

  /// (fastest, slowest) seconds per km; null when there's no target.
  final (double, double)? target;
}

/// A structured workout: warm-up, a block repeated [reps] times, cool-down.
class Workout {
  const Workout({
    required this.id,
    required this.name,
    this.warmup = const [],
    this.reps = 1,
    this.repeat = const [],
    this.cooldown = const [],
  });

  final String id;
  final String name;
  final List<WorkoutStep> warmup;
  final int reps;
  final List<WorkoutStep> repeat;
  final List<WorkoutStep> cooldown;

  List<WorkoutStep> get steps => [
    ...warmup,
    for (var r = 0; r < reps; r++) ...repeat,
    ...cooldown,
  ];

  /// "10 min warm-up · 6 × 400 m · 10 min cool-down".
  String get summary {
    final work = repeat.where((s) => s.kind == StepKind.work).toList();
    return [
      for (final s in warmup) '${s.amount} warm-up',
      if (work.isNotEmpty)
        reps > 1
            ? '$reps × ${work.map((s) => s.amount).join(' + ')}'
            : work.map((s) => s.amount).join(' + '),
      for (final s in cooldown) '${s.amount} cool-down',
    ].join(' · ');
  }

  List<ResolvedStep> resolve(TrainingPaces? paces) {
    (double, double)? target(PaceKind p) {
      if (paces == null) return null;
      return switch (p) {
        PaceKind.none => null,
        PaceKind.easy => paces.easy,
        PaceKind.marathon => (paces.marathon - 5, paces.marathon + 5),
        PaceKind.threshold => (paces.threshold - 5, paces.threshold + 5),
        PaceKind.interval => (paces.interval - 5, paces.interval + 5),
        PaceKind.repetition => (paces.repetition - 5, paces.repetition + 5),
      };
    }

    ResolvedStep make(WorkoutStep s, int? rep) =>
        ResolvedStep(s, rep: rep, reps: reps, target: target(s.pace));
    return [
      for (final s in warmup) make(s, null),
      for (var r = 1; r <= reps; r++)
        for (final s in repeat) make(s, r),
      for (final s in cooldown) make(s, null),
    ];
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'warmup': [for (final s in warmup) s.toJson()],
    'reps': reps,
    'repeat': [for (final s in repeat) s.toJson()],
    'cooldown': [for (final s in cooldown) s.toJson()],
  };

  static Workout fromJson(Map<String, Object?> j) {
    List<WorkoutStep> steps(String key) => [
      for (final s in (j[key] as List? ?? const []))
        WorkoutStep.fromJson((s as Map).cast<String, Object?>()),
    ];
    return Workout(
      id: j['id'] as String,
      name: j['name'] as String,
      warmup: steps('warmup'),
      reps: (j['reps'] as num?)?.toInt() ?? 1,
      repeat: steps('repeat'),
      cooldown: steps('cooldown'),
    );
  }

  static const _warm = [
    WorkoutStep(
      StepKind.warmup,
      time: Duration(minutes: 10),
      pace: PaceKind.easy,
    ),
  ];
  static const _cool = [
    WorkoutStep(
      StepKind.cooldown,
      time: Duration(minutes: 10),
      pace: PaceKind.easy,
    ),
  ];

  static const templates = [
    Workout(
      id: 'intervals-6x400',
      name: 'Intervals 6 × 400 m',
      warmup: _warm,
      reps: 6,
      repeat: [
        WorkoutStep(StepKind.work, meters: 400, pace: PaceKind.interval),
        WorkoutStep(StepKind.recover, time: Duration(seconds: 90)),
      ],
      cooldown: _cool,
    ),
    Workout(
      id: 'cruise-3x1mi',
      name: 'Cruise 3 × 1 mile',
      warmup: _warm,
      reps: 3,
      repeat: [
        WorkoutStep(StepKind.work, meters: 1609.344, pace: PaceKind.threshold),
        WorkoutStep(StepKind.recover, time: Duration(seconds: 60)),
      ],
      cooldown: _cool,
    ),
    Workout(
      id: 'tempo-20',
      name: 'Tempo 20 min',
      warmup: _warm,
      repeat: [
        WorkoutStep(
          StepKind.work,
          time: Duration(minutes: 20),
          pace: PaceKind.threshold,
        ),
      ],
      cooldown: _cool,
    ),
    Workout(
      id: 'easy-30',
      name: 'Easy 30 min',
      repeat: [
        WorkoutStep(
          StepKind.work,
          time: Duration(minutes: 30),
          pace: PaceKind.easy,
        ),
      ],
    ),
    Workout(
      id: 'long-12k',
      name: 'Long run 12 km',
      repeat: [WorkoutStep(StepKind.work, meters: 12000, pace: PaceKind.easy)],
    ),
  ];
}
