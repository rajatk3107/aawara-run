import 'dart:typed_data';

/// Builds FIT files for tests: definitions, data messages and compressed
/// timestamp headers, little- or big-endian.
class FitWriter {
  final _out = BytesBuilder();
  final _defs = <int, (List<(int, int, int)>, bool, int)>{};

  /// Seconds since the FIT epoch (1989-12-31) for a UTC time.
  static int ts(DateTime utc) => utc.millisecondsSinceEpoch ~/ 1000 - 631065600;

  /// Semicircles for degrees.
  static int semi(double deg) => (deg * 2147483648 / 180).round();

  void define(
    int local,
    int global,
    List<(int, int, int)> fields, {
    bool bigEndian = false,
    List<int> devSizes = const [],
  }) {
    _out.addByte(0x40 | (devSizes.isEmpty ? 0 : 0x20) | local);
    _out.addByte(0);
    _out.addByte(bigEndian ? 1 : 0);
    _out.add(_int(global, 2, bigEndian));
    _out.addByte(fields.length);
    for (final (num, size, type) in fields) {
      _out.add([num, size, type]);
    }
    if (devSizes.isNotEmpty) {
      _out.addByte(devSizes.length);
      for (var i = 0; i < devSizes.length; i++) {
        _out.add([i, devSizes[i], 0]);
      }
    }
    _defs[local] = (fields, bigEndian, devSizes.fold(0, (a, b) => a + b));
  }

  /// A data message; [values] in field order. [compressedOffset] writes a
  /// compressed-timestamp header instead (local types 0–3 only).
  void data(int local, List<int> values, {int? compressedOffset}) {
    final (fields, big, devSize) = _defs[local]!;
    _out.addByte(
      compressedOffset == null
          ? local
          : 0x80 | (local << 5) | (compressedOffset & 0x1F),
    );
    for (var i = 0; i < fields.length; i++) {
      _out.add(_int(values[i], fields[i].$2, big));
    }
    _out.add(List.filled(devSize, 7));
  }

  void raw(List<int> bytes) => _out.add(bytes);

  Uint8List build({int? declaredSize}) {
    final body = _out.toBytes();
    final header = BytesBuilder()
      ..addByte(14)
      ..addByte(0x20)
      ..add(_int(2134, 2, false))
      ..add(_int(declaredSize ?? body.length, 4, false))
      ..add('.FIT'.codeUnits)
      ..add([0, 0]);
    return Uint8List.fromList([...header.toBytes(), ...body, 0, 0]);
  }

  static List<int> _int(int v, int size, bool big) {
    final b = [for (var i = 0; i < size; i++) (v >> (8 * i)) & 0xFF];
    return big ? b.reversed.toList() : b;
  }
}
