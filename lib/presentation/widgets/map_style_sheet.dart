import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/maps/tile_sources.dart';

/// Lets the user pick the basemap; null when dismissed.
Future<MapStyle?> showMapStyleSheet(BuildContext context, MapStyle selected) {
  return showModalBottomSheet<MapStyle>(
    context: context,
    backgroundColor: AppColors.surface,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Text('Map style', style: AppText.bodyStrong),
          ),
          for (final style in MapStyle.values)
            ListTile(
              key: Key('map-style-${style.name}'),
              leading: Icon(
                _icon(style),
                color: style == selected
                    ? AppColors.lime
                    : AppColors.textSecondary,
              ),
              title: Text(TileSource.forStyle(style).label),
              trailing: style == selected
                  ? const Icon(Icons.check_rounded, color: AppColors.lime)
                  : null,
              onTap: () => Navigator.of(context).pop(style),
            ),
        ],
      ),
    ),
  );
}

IconData _icon(MapStyle s) => switch (s) {
  MapStyle.dark => Icons.dark_mode_outlined,
  MapStyle.light => Icons.signpost_outlined,
  MapStyle.terrain => Icons.terrain_outlined,
  MapStyle.grey => Icons.light_mode_outlined,
  MapStyle.satellite => Icons.satellite_alt_outlined,
};
