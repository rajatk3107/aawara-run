import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/maps/tile_sources.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TileSource URL templating', () {
    test('substitutes z/x/y regardless of template order', () {
      // Esri uses {z}/{y}/{x}; OSM uses {z}/{x}/{y}. Both must resolve.
      final esri = TileSource.esriDark.urlFor(14, 1234, 5678);
      expect(esri, contains('/14/'));
      expect(esri, contains('1234'));
      expect(esri, contains('5678'));
      expect(esri, isNot(contains('{')));

      final osm = TileSource.osm.urlFor(14, 1234, 5678);
      expect(osm, contains('/14/1234/5678'));
      expect(osm, isNot(contains('{')));
    });

    test('resolves the {s} subdomain deterministically', () {
      final a = TileSource.esriDark.urlFor(10, 5, 7);
      final b = TileSource.esriDark.urlFor(10, 5, 7);
      expect(a, b);
      expect(a, isNot(contains('{s}')));
    });

    test('subdomain cycles across tiles', () {
      final urls = <String>{
        for (var x = 0; x < 8; x++) TileSource.esriDark.urlFor(10, x, 0),
      };
      // Four subdomains configured, so we should see more than one host.
      expect(urls.length, greaterThan(1));
    });

    test('sources without subdomains leave no placeholder', () {
      const source = TileSource(
        id: 'plain',
        label: 'Plain',
        urlTemplate: 'https://tiles.example.com/{z}/{x}/{y}.png',
        attribution: 'test',
        attributionUrl: 'https://example.com',
        maxZoom: 18,
      );
      final url = source.urlFor(3, 1, 2);
      expect(url, 'https://tiles.example.com/3/1/2.png');
    });

    test('every bundled source produces a valid https URL', () {
      for (final source in TileSource.all) {
        final url = source.urlFor(12, 2048, 1361);
        expect(url.startsWith('https://'), isTrue, reason: source.id);
        expect(url.contains('{'), isFalse, reason: source.id);
      }
    });

    test('forStyle maps each style to a distinct source', () {
      final ids = MapStyle.values.map((s) => TileSource.forStyle(s).id).toSet();
      expect(ids.length, MapStyle.values.length);
    });

    test('the new styles keep the stored names of the old ones', () {
      expect(
        MapStyle.values.map((s) => s.name),
        containsAll(['dark', 'light', 'terrain', 'grey', 'satellite']),
      );
      expect(TileSource.forStyle(MapStyle.grey).label, 'Light');
      expect(TileSource.forStyle(MapStyle.satellite).label, 'Satellite');
      expect(TileSource.forStyle(MapStyle.light).label, 'Street');
    });

    test('dark, light and satellite carry a labels layer', () {
      for (final s in [
        TileSource.esriDark,
        TileSource.esriLight,
        TileSource.esriSatellite,
      ]) {
        final labels = s.labelsUrlTemplate;
        expect(labels, isNotNull, reason: s.id);
        expect(labels!.startsWith('https://'), isTrue, reason: s.id);
        expect(labels.contains('{z}'), isTrue, reason: s.id);
      }
      expect(TileSource.osm.labelsUrlTemplate, isNull);
    });

    test('byId falls back to dark for unknown ids', () {
      expect(TileSource.byId('nope').id, TileSource.esriDark.id);
      expect(TileSource.byId('opentopo').id, TileSource.openTopo.id);
    });

    test('overlay colours differ between dark and light basemaps', () {
      final dark = MapOverlayColors.forSource(TileSource.esriDark);
      final light = MapOverlayColors.forSource(TileSource.osm);
      expect(dark.route, isNot(light.route));
    });
  });

  group('Map settings persistence', () {
    late AppDatabase db;
    late SettingsRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = SettingsRepository(db);
    });

    tearDown(() async => db.close());

    test('defaults to dark style with online maps enabled', () async {
      final settings = await repo.load();
      expect(settings.mapStyle, MapStyle.dark);
      expect(settings.useOnlineMaps, isTrue);
    });

    test('map style round-trips', () async {
      await repo.save(const RunSettings(mapStyle: MapStyle.terrain));
      final reloaded = await repo.load();
      expect(reloaded.mapStyle, MapStyle.terrain);
    });

    test('disabling online maps round-trips', () async {
      await repo.save(const RunSettings(useOnlineMaps: false));
      final reloaded = await repo.load();
      expect(reloaded.useOnlineMaps, isFalse);
    });

    test('unknown stored style falls back to dark', () async {
      await db
          .into(db.userSettings)
          .insertOnConflictUpdate(
            UserSettingsCompanion.insert(
              key: 'map_style',
              value: 'not_a_style',
            ),
          );
      final settings = await repo.load();
      expect(settings.mapStyle, MapStyle.dark);
    });
  });
}
