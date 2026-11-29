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

  /// Clean light-grey basemap with street names (label "Light").
  grey,

  /// Aerial imagery with place names.
  satellite,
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
    this.labelsUrlTemplate,
    this.baseFilter,
  });

  final String id;
  final String label;
  final String urlTemplate;
  final String attribution;
  final String attributionUrl;
  final int maxZoom;
  final List<String> subdomains;
  final bool dark;

  /// Street and place names drawn over the base tiles, when the base has
  /// none of its own.
  final String? labelsUrlTemplate;

  /// A 4×5 colour matrix applied to the base tiles (not the labels), for
  /// styles made by recolouring a light map.
  final List<double>? baseFilter;

  /// Resolves the labels template for a tile; throws if there is none.
  String labelsUrlFor(int z, int x, int y) =>
      _fill(labelsUrlTemplate!, z, x, y);

  /// Resolves the template for a specific tile, honouring `{s}` subdomains.
  String urlFor(int z, int x, int y) => _fill(urlTemplate, z, x, y);

  String _fill(String template, int z, int x, int y) {
    var url = template
        .replaceAll('{z}', '$z')
        .replaceAll('{x}', '$x')
        .replaceAll('{y}', '$y');
    if (subdomains.isNotEmpty) {
      final index = (x + y) % subdomains.length;
      url = url.replaceAll('{s}', subdomains[index]);
    }
    return url;
  }

  /// Esri's dark grey canvas, tinted slate blue — keyless, and close to the
  /// night maps of other running apps.
  static const esriDark = TileSource(
    id: 'esri_dark',
    label: 'Dark',
    urlTemplate:
        'https://server.arcgisonline.com/ArcGIS/rest/services/'
        'Canvas/World_Dark_Gray_Base/MapServer/tile/{z}/{y}/{x}',
    labelsUrlTemplate:
        'https://server.arcgisonline.com/ArcGIS/rest/services/'
        'Canvas/World_Dark_Gray_Reference/MapServer/tile/{z}/{y}/{x}',
    attribution: 'Tiles © Esri — Esri, DeLorme, NAVTEQ',
    attributionUrl:
        'https://www.esri.com/en-us/arcgis/products/'
        'arcgis-living-atlas/mapping-basemaps',
    maxZoom: 16,
    dark: true,
    baseFilter: slateTint,
  );

  /// Turns Esri's neutral dark grey into the slate blue of a night map:
  /// land around #2B3A4B, roads a lighter blue-grey.
  static const slateTint = <double>[
    0.72, 0, 0, 0, 6, //
    0, 0.85, 0, 0, 14, //
    0, 0, 0.98, 0, 24, //
    0, 0, 0, 1, 0, //
  ];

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

  /// Esri's light grey canvas with labels — calm, readable, keyless.
  static const esriLight = TileSource(
    id: 'esri_light',
    label: 'Light',
    urlTemplate:
        'https://server.arcgisonline.com/ArcGIS/rest/services/'
        'Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}',
    labelsUrlTemplate:
        'https://server.arcgisonline.com/ArcGIS/rest/services/'
        'Canvas/World_Light_Gray_Reference/MapServer/tile/{z}/{y}/{x}',
    attribution: 'Tiles © Esri — Esri, HERE, Garmin, OpenStreetMap',
    attributionUrl:
        'https://www.esri.com/en-us/arcgis/products/'
        'arcgis-living-atlas/mapping-basemaps',
    maxZoom: 16,
    dark: false,
  );

  /// Esri World Imagery with place names — keyless.
  static const esriSatellite = TileSource(
    id: 'esri_satellite',
    label: 'Satellite',
    urlTemplate:
        'https://server.arcgisonline.com/ArcGIS/rest/services/'
        'World_Imagery/MapServer/tile/{z}/{y}/{x}',
    labelsUrlTemplate:
        'https://server.arcgisonline.com/ArcGIS/rest/services/'
        'Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
    attribution: 'Tiles © Esri — Esri, Maxar, Earthstar Geographics',
    attributionUrl:
        'https://www.esri.com/en-us/arcgis/products/'
        'arcgis-living-atlas/mapping-basemaps',
    maxZoom: 18,
    dark: true,
  );

  static const all = [esriDark, osm, openTopo, esriLight, esriSatellite];

  static TileSource forStyle(MapStyle style) => switch (style) {
    MapStyle.dark => esriDark,
    MapStyle.light => osm,
    MapStyle.terrain => openTopo,
    MapStyle.grey => esriLight,
    MapStyle.satellite => esriSatellite,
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
