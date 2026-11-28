import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/providers.dart';
import '../core/theme/app_theme.dart';
import 'app_tabs.dart';
import 'screens/heatmap_screen.dart';
import 'screens/home_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/run_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/you_screen.dart';
import 'widgets/import_flow.dart';
import 'widgets/rebuild_progress.dart';
import '../application/weekly_summary_service.dart';

/// Index of the currently selected bottom-navigation tab.
///
/// Exposed as a provider so any screen can navigate — the home Quick Start
/// card needs to jump to the Run tab.
final selectedTabProvider = StateProvider<int>((ref) => 0);

/// Root shell with the five-tab bottom navigation:
/// Home · Maps · Record · Progress · You. Indices live in [AppTab].
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = AppTab.home;

  StreamSubscription<String>? _incoming;
  ProviderSubscription<Object?>? _activityChanges;
  Timer? _weeklyDebounce;

  @override
  void initState() {
    super.initState();
    if (ref.read(startupRecordsCheckProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkRecords());
    }
    if (ref.read(startupSweepsProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _sweeps());
      // Saving, importing or deleting changes next Monday's summary.
      _activityChanges = ref.listenManual(activitiesProvider, (_, _) {
        _weeklyDebounce?.cancel();
        _weeklyDebounce = Timer(
          const Duration(seconds: 2),
          () => rescheduleWeeklySummary(ref.read),
        );
      });
    }
    // GPX/FIT/TCX files opened with or shared to the app.
    final files = ref.read(incomingFilesProvider);
    _incoming = files.files.listen(_importIncoming);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final path = await files.take();
      if (path != null) _importIncoming(path);
    });
  }

  @override
  void dispose() {
    _incoming?.cancel();
    _activityChanges?.close();
    _weeklyDebounce?.cancel();
    super.dispose();
  }

  void _importIncoming(String path) {
    if (!mounted) return;
    runFileImport(context, ref, path: path);
  }

  /// Fills in weather missed while offline. Never blocks start-up.
  Future<void> _sweeps() async {
    try {
      await rescheduleWeeklySummary(ref.read);
      await ref.read(weatherRepositoryProvider).sweep();
    } catch (_) {}
  }

  /// Repairs records left inconsistent by older builds; a no-op otherwise.
  Future<void> _checkRecords() async {
    try {
      final settings = await ref.read(settingsProvider.future);
      if (!mounted) return;
      await withRebuildProgress(
        context,
        (onProgress) => ref
            .read(recordsServiceProvider)
            .ensureConsistent(
              customDistances: settings.customPrDistances,
              onProgress: onProgress,
            ),
      );
    } catch (_) {
      // Never block start-up; Settings › Rebuild records is the fallback.
    }
  }

  static const _tabs = [
    _TabSpec('Home', Icons.home_outlined, Icons.home_rounded),
    _TabSpec('Maps', Icons.map_outlined, Icons.map_rounded),
    _TabSpec(
      'Record',
      Icons.fiber_manual_record,
      Icons.fiber_manual_record,
      isRecord: true,
    ),
    _TabSpec('Progress', Icons.insights_outlined, Icons.insights_rounded),
    _TabSpec('You', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  bool? _awake;

  /// Keeps the screen on while a recording is live or paused, when the
  /// setting allows; releases it otherwise.
  void _syncAwake() {
    final want =
        ref.read(runControllerProvider).isRecording &&
        (ref.read(settingsProvider).valueOrNull?.keepScreenOn ?? true);
    if (want == _awake) return;
    _awake = want;
    ref.read(screenAwakeProvider).set(want);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(selectedTabProvider, (previous, next) {
      if (next != _index) setState(() => _index = next);
    });
    ref.listen(runControllerProvider, (_, _) => _syncAwake());
    ref.listen(settingsProvider, (_, _) => _syncAwake());

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: IndexedStack(
        index: _index,
        // Order must match [AppTab].
        children: const [
          HomeScreen(),
          HeatmapScreen(),
          RunScreen(),
          ProgressScreen(),
          YouScreen(),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        index: _index,
        tabs: _tabs,
        onSelect: (i) {
          setState(() => _index = i);
          ref.read(selectedTabProvider.notifier).state = i;
        },
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec(
    this.label,
    this.icon,
    this.activeIcon, {
    this.isRecord = false,
  });
  final String label;
  final IconData icon;
  final IconData activeIcon;

  /// Drawn as the large lime circle in the centre of the bar.
  final bool isRecord;
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.index,
    required this.tabs,
    required this.onSelect,
  });

  final int index;
  final List<_TabSpec> tabs;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('bottom-bar'),
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.hairline, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: tabs[i].isRecord
                      ? _RecordButton(
                          spec: tabs[i],
                          selected: i == index,
                          onTap: () => onSelect(i),
                        )
                      : _TabButton(
                          spec: tabs[i],
                          selected: i == index,
                          onTap: () => onSelect(i),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final _TabSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.lime : AppColors.textTertiary;
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.lime.withValues(alpha: 0.10)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Icon(
              selected ? spec.activeIcon : spec.icon,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            spec.label,
            style: AppText.caption.copyWith(
              fontSize: 9.5,
              letterSpacing: 0.3,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// The centre Record button: a lime circle that stands out from the tabs.
class _RecordButton extends StatelessWidget {
  const _RecordButton({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final _TabSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            key: const Key('tab-record'),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.lime,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.lime.withValues(
                    alpha: selected ? 0.45 : 0.2,
                  ),
                  blurRadius: selected ? 14 : 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.fiber_manual_record,
              size: 18,
              color: AppColors.onLime,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            spec.label,
            style: AppText.caption.copyWith(
              fontSize: 9.5,
              letterSpacing: 0.3,
              fontWeight: FontWeight.w700,
              color: AppColors.lime,
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder for the settings entry point from the home header.
class SettingsScreenRoute extends StatelessWidget {
  const SettingsScreenRoute({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsScreen();
  }
}
