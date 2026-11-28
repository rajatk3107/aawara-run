import 'dart:convert';

import 'package:aawara_run/data/export/gpx_exporter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

void main() {
  const pts = [(12.9716, 77.5946), (12.9720, 77.5950), (12.9730, 77.5960)];

  test('a route exports as a track with heights and no times', () {
    final gpx = const GpxExporter().exportRoute(
      name: 'Lake loop',
      points: pts,
      elevations: const [900, 905.5, 910],
    );
    final doc = XmlDocument.parse(gpx);
    final trkpts = doc.findAllElements('trkpt').toList();
    expect(trkpts, hasLength(3));
    expect(trkpts[1].getAttribute('lat'), '12.9720000');
    expect(trkpts[1].getElement('ele')!.innerText, '905.5');
    expect(doc.findAllElements('time'), isEmpty);
    expect(doc.findAllElements('name').first.innerText, 'Lake loop');
  });

  test('without heights there is no ele', () {
    final gpx = const GpxExporter().exportRoute(name: 'Flat', points: pts);
    expect(XmlDocument.parse(gpx).findAllElements('ele'), isEmpty);
  });

  test('names outside ASCII survive as UTF-8', () {
    const name = 'झील loop ☀';
    final bytes = GpxExporter.encode(
      const GpxExporter().exportRoute(name: name, points: pts),
    );
    final back = XmlDocument.parse(utf8.decode(bytes));
    expect(back.findAllElements('name').first.innerText, name);
  });
}
