import 'package:flutter/material.dart';

/// An icon for a WMO weather code.
IconData weatherIcon(int code) => switch (code) {
  0 => Icons.wb_sunny_outlined,
  1 || 2 => Icons.wb_cloudy_outlined,
  3 => Icons.cloud_outlined,
  45 || 48 => Icons.foggy,
  >= 51 && <= 67 || >= 80 && <= 82 => Icons.water_drop_outlined,
  >= 71 && <= 77 || 85 || 86 => Icons.ac_unit_rounded,
  >= 95 && <= 99 => Icons.thunderstorm_outlined,
  _ => Icons.thermostat_outlined,
};
