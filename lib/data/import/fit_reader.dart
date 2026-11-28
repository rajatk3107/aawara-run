import 'dart:math' as math;
import 'dart:typed_data';

import '../../domain/models/gps_point.dart';
import '../../domain/models/sport.dart';
import 'imported_activity.dart';

/// Seconds between the Unix epoch and the FIT epoch (1989-12-31 UTC).
const _fitEpoch = 631065600;

class _Field {
  const _Field(this.num, this.size, this.type);
  final int num;
  final int size;
  final int type;
}

class _Def {
  const _Def(this.global, this.fields, this.bigEndian, this.devSize);
  final int global;
  final List<_Field> fields;
  final bool bigEndian;
  final int devSize;
  int get size => fields.fold(devSize, (s, f) => s + f.size);
}

/// Reads an activity from a Garmin FIT file: track points from `record`
/// messages and the sport and totals from `session`. Everything else
/// (laps, devices, developer fields, unknown messages) is skipped. A file
/// cut short returns what was read before the cut.
ImportedActivity readFit(Uint8List b) {
  if (b.length < 12 ||
      (b[0] != 12 && b[0] != 14) ||
      String.fromCharCodes(b.sublist(8, 12)) != '.FIT') {
    throw const ImportFormatException("That file isn't a FIT file");
  }
  final headerSize = b[0];
  final dataSize = b[4] | b[5] << 8 | b[6] << 16 | b[7] << 24;
  final end = math.min(headerSize + dataSize, b.length);

  final defs = <int, _Def>{};
  final points = <GpsPoint>[];
  final heart = <int?>[];
  int? lastTs;
  SportType? sport;
  int? startTs;
  int elapsedMs = 0, timerMs = 0, distanceCm = 0, calories = 0;
  var sessions = 0;

  var pos = headerSize;
  while (pos < end) {
    final header = b[pos++];
    if (header & 0x80 == 0 && header & 0x40 != 0) {
      // Definition message.
      if (pos + 5 > end) break;
      final big = b[pos + 1] == 1;
      final global = big
          ? b[pos + 2] << 8 | b[pos + 3]
          : b[pos + 2] | b[pos + 3] << 8;
      final n = b[pos + 4];
      pos += 5;
      if (pos + n * 3 > end) break;
      final fields = [
        for (var i = 0; i < n; i++)
          _Field(b[pos + i * 3], b[pos + i * 3 + 1], b[pos + i * 3 + 2]),
      ];
      pos += n * 3;
      var devSize = 0;
      if (header & 0x20 != 0) {
        if (pos >= end) break;
        final m = b[pos++];
        if (pos + m * 3 > end) break;
        for (var i = 0; i < m; i++) {
          devSize += b[pos + i * 3 + 1];
        }
        pos += m * 3;
      }
      defs[header & 0x0F] = _Def(global, fields, big, devSize);
      continue;
    }

    // Data message, normal or with a compressed timestamp.
    final compressed = header & 0x80 != 0;
    final def = defs[compressed ? (header >> 5) & 0x03 : header & 0x0F];
    if (def == null || pos + def.size > end) break;
    int? ts;
    if (compressed && lastTs != null) {
      final offset = header & 0x1F;
      ts = (lastTs & ~0x1F) + offset + (offset < (lastTs & 0x1F) ? 0x20 : 0);
      lastTs = ts;
    }
    final values = <int, int?>{};
    for (final f in def.fields) {
      final v = _read(b, pos, f, def.bigEndian);
      pos += f.size;
      values[f.num] = v;
    }
    pos += def.devSize;
    if (values[253] != null) {
      ts = values[253];
      lastTs = ts;
    }

    switch (def.global) {
      case 20: // record
        final lat = values[0], lon = values[1];
        if (ts == null || lat == null || lon == null) break;
        final alt = values[78] ?? values[2];
        points.add(
          GpsPoint(
            lat: lat * 180 / 2147483648,
            lon: lon * 180 / 2147483648,
            timestamp: _time(ts),
            altitude: alt == null ? null : alt / 5 - 500,
          ),
        );
        heart.add(values[3]);
      case 18: // session
        sessions++;
        sport ??= _sport(values[5], values[6]);
        startTs ??= values[2];
        elapsedMs += values[7] ?? 0;
        timerMs += values[8] ?? 0;
        distanceCm += values[9] ?? 0;
        calories += values[11] ?? 0;
    }
  }

  final start = startTs;
  return ImportedActivity(
    sport: sport,
    startedAt: start != null
        ? _time(start)
        : (points.isEmpty ? null : points.first.timestamp),
    points: points,
    heartRate: heart,
    elapsed: sessions > 0 ? Duration(milliseconds: elapsedMs) : null,
    moving: sessions > 0 ? Duration(milliseconds: timerMs) : null,
    distanceMeters: sessions > 0 ? distanceCm / 100 : null,
    calories: sessions > 0 && calories > 0 ? calories : null,
  );
}

DateTime _time(int fitSeconds) => DateTime.fromMillisecondsSinceEpoch(
  (fitSeconds + _fitEpoch) * 1000,
  isUtc: true,
);

/// An integer field, or null when it holds the type's "invalid" value or
/// isn't a plain 1/2/4-byte integer.
int? _read(Uint8List b, int pos, _Field f, bool big) {
  final size = f.size;
  if (size != 1 && size != 2 && size != 4) return null;
  var v = 0;
  for (var i = 0; i < size; i++) {
    final byte = b[pos + (big ? i : size - 1 - i)];
    v = (v << 8) | byte;
  }
  final type = f.type & 0x1F;
  final invalid = switch (type) {
    0x00 || 0x02 || 0x0D => v == 0xFF && size == 1,
    0x01 => v == 0x7F,
    0x03 => v == 0x7FFF,
    0x04 => v == 0xFFFF,
    0x05 => v == 0x7FFFFFFF,
    0x06 => v == 0xFFFFFFFF,
    0x0A || 0x0B || 0x0C => v == 0,
    _ => false,
  };
  if (invalid) return null;
  // Sign-extend signed types.
  if (type == 0x01 && v >= 0x80) return v - 0x100;
  if (type == 0x03 && v >= 0x8000) return v - 0x10000;
  if (type == 0x05 && v >= 0x80000000) return v - 0x100000000;
  return v;
}

SportType? _sport(int? sport, int? sub) => switch (sport) {
  1 => sub == 3 ? SportType.trailRun : SportType.run,
  2 => switch (sub) {
    8 => SportType.mountainBikeRide,
    46 => SportType.gravelRide,
    28 => SportType.eBikeRide,
    _ => SportType.ride,
  },
  11 => SportType.walk,
  17 => SportType.hike,
  5 => SportType.swim,
  10 => sub == 20 ? SportType.weightTraining : SportType.workout,
  4 => switch (sub) {
    15 => SportType.elliptical,
    16 => SportType.stairStepper,
    _ => SportType.workout,
  },
  _ => null,
};
