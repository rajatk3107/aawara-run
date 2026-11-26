import 'package:flutter/material.dart';

/// A raster tile source for the route map.
///
/// All sources are standard XYZ templates, so they work with any
/// `flutter_map` `TileLayer` and can be swapped without touching the map
/// widget.
enum MapStyle {
  /// Dark basemap that matches the app's near-black canvas.
  dark,

  /// Light basemap for daylight readability.
  light,

  /// Terrain shading, useful for hilly routes.
  terrain,
}

class TileSource {
  const TileSource({
    required this.id,
    required this.label,
    required this.urlTemplate,
    required this.attribution,
    required this.attributionUrl,
    required this.maxZoom,
    this.subdomains = const [],
    this.dark = true,
  });

  final String id;
  final String label;
  final String urlTemplate;
  final String attribution;
  final String attributionUrl;
  final int maxZoom;
  final List<String> subdomains;
  final bool dark;

  /// Resolves the template for a specific tile, honouring `{s}` subdomains.
  String urlFor(int z, int x, int y) {
    var url = urlTemplate
        .replaceAll('{z}', '$z')
        .replaceAll('{x}', '$x')
        .replaceAll('{y}', '$y');
    if (subdomains.isNotEmpty) {
      final index = (x + y) % subdomains.length;
      url = url.replaceAll('{s}', subdomains[index]);
    }
    return url;
  }

  /// Esri's dark grey canvas — keyless, and the closest match to the app's
  /// near-black palette.
  static const esriDark = TileSource(
    id: 'esri_dark',
    label: 'Dark',
    urlTemplate:
        'https://server.arcgisonline.com/ArcGIS/rest/services/'
        'Canvas/World_Dark_Gray_Base/MapServer/tile/{z}/{y}/{x}',
    attribution: 'Tiles © Esri — Esri, DeLorme, NAVTEQ',
    attributionUrl: 'https://www.esri.com/en-us/arcgis/products/'
        'arcgis-living-atlas/mapping-basemaps',
    maxZoom: 16,
    dark: true,
  );

  /// Standard OpenStreetMap cartography — keyless, most detailed street data.
  static const osm = TileSource(
    id: 'osm',
    label: 'Street',
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    attribution: '© OpenStreetMap contributors',
    attributionUrl: 'https://www.openstreetmap.org/copyright',
    maxZoom: 19,
    dark: false,
  );

  /// Topographic shading — keyless, useful for hilly routes.
  static const openTopo = TileSource(
    id: 'opentopo',
    label: 'Terrain',
    urlTemplate: 'https://tile.opentopomap.org/{z}/{x}/{y}.png',
    attribution: '© OpenStreetMap contributors © OpenTopoMap (CC-BY-SA)',
    attributionUrl: 'https://opentopomap.org/about',
    maxZoom: 17,
    dark: false,
  );

  static const all = [esriDark, osm, openTopo];

  static TileSource forStyle(MapStyle style) => switch (style) {
        MapStyle.dark => esriDark,
        MapStyle.light => osm,
        MapStyle.terrain => openTopo,
      };

  static TileSource byId(String id) =>
      all.firstWhere((s) => s.id == id, orElse: () => esriDark);
}

/// Colour tokens for the route overlay, tuned per basemap so the line stays
/// legible on both dark and light tiles.
class MapOverlayColors {
  const MapOverlayColors({
    required this.route,
    required this.routeGlow,
    required this.start,
    required this.finish,
    required this.scrim,
  });

  final Color route;
  final Color routeGlow;
  final Color start;
  final Color finish;
  final Color scrim;

  static const onDark = MapOverlayColors(
    route: Color(0xFFC6F51E),
    routeGlow: Color(0x66C6F51E),
    start: Color(0xFFC6F51E),
    finish: Color(0xFFFFFFFF),
    scrim: Color(0xCC0B0C0E),
  );

  static const onLight = MapOverlayColors(
    route: Color(0xFF1B5E20),
    routeGlow: Color(0x551B5E20),
    start: Color(0xFF1B5E20),
    finish: Color(0xFF0B0C0E),
    scrim: Color(0xCC0B0C0E),
  );

  static MapOverlayColors forSource(TileSource source) =>
      source.dark ? onDark : onLight;
}
