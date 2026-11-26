import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/records_screen.dart';
import 'screens/run_screen.dart';
import 'screens/settings_screen.dart';

/// Index of the currently selected bottom-navigation tab.
///
/// Exposed as a provider so any screen can navigate — the home Quick Start
/// card needs to jump to the Run tab.
final selectedTabProvider = StateProvider<int>((ref) => 0);

/// Root shell with the four-tab bottom navigation.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  static const _tabs = [
    _TabSpec('Home', Icons.home_outlined, Icons.home_rounded),
    _TabSpec('Run', Icons.play_circle_outline_rounded, Icons.play_circle_rounded),
    _TabSpec('Records', Icons.emoji_events_outlined, Icons.emoji_events_rounded),
    _TabSpec('History', Icons.timeline_rounded, Icons.timeline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(selectedTabProvider, (previous, next) {
      if (next != _index) setState(() => _index = next);
    });

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          RunScreen(),
          RecordsScreen(),
          HistoryScreen(),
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
  const _TabSpec(this.label, this.icon, this.activeIcon);
  final String label;
  final IconData icon;
  final IconData activeIcon;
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
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.hairline, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: _TabButton(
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

/// Placeholder for the settings entry point from the home header.
class SettingsScreenRoute extends StatelessWidget {
  const SettingsScreenRoute({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsScreen();
  }
}
