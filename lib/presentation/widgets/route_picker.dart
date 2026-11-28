import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/saved_route.dart';

/// The choice from the route sheet; [route] null means no route.
class RoutePick {
  const RoutePick(this.route);
  final SavedRoute? route;
}

/// No route, or one of your saved routes. Null when dismissed.
Future<RoutePick?> showRoutePicker(
  BuildContext context,
  WidgetRef ref, {
  SavedRoute? selected,
  bool useMiles = false,
}) async {
  final routes = await ref.read(routesProvider.future);
  if (!context.mounted) return null;
  final picked = await showModalBottomSheet<Object>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    builder: (context) {
      Widget tile(String key, String title, String subtitle, Object value) {
        final on = value is SavedRoute
            ? value.id == selected?.id
            : selected == null;
        return ListTile(
          key: Key(key),
          leading: Icon(
            value is SavedRoute ? Icons.route_rounded : Icons.block_rounded,
            color: on ? AppColors.lime : AppColors.textSecondary,
          ),
          title: Text(title),
          subtitle: Text(subtitle),
          onTap: () => Navigator.of(context).pop(value),
        );
      }

      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (context, scroll) => ListView(
          controller: scroll,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Text('Follow a route', style: AppText.bodyStrong),
            ),
            tile('route-pick-none', 'No route', 'Just record', 'none'),
            for (final r in routes)
              tile(
                'route-pick-${r.id}',
                r.name,
                '${Fmt.distance(r.meters, useMiles: useMiles)} '
                    '${Fmt.unitLabelLower(useMiles: useMiles)}',
                r,
              ),
            if (routes.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Text(
                  'No routes yet. Draw one in Maps › Routes, or save any '
                  'activity as a route from its page.',
                  style: AppText.caption,
                ),
              ),
          ],
        ),
      );
    },
  );
  return switch (picked) {
    SavedRoute r => RoutePick(r),
    'none' => const RoutePick(null),
    _ => null,
  };
}
