import 'package:flutter/material.dart';

/// Design tokens for Aawara Run.
///
/// The palette is a near-black canvas with a single high-voltage lime accent,
/// tuned for outdoor legibility: maximum contrast on the numbers that matter
/// during a run, everything else deliberately quiet.
class AppColors {
  const AppColors._();

  // Canvas
  static const Color bg = Color(0xFF0B0C0E);
  static const Color surface = Color(0xFF141519);
  static const Color surfaceRaised = Color(0xFF1A1B22);
  static const Color surfaceHigh = Color(0xFF22242C);
  static const Color hairline = Color(0xFF2A2C35);

  // Accent
  static const Color lime = Color(0xFFC6F51E);
  static const Color limeBright = Color(0xFFD8FF3D);
  static const Color limeDim = Color(0xFF8FAE14);
  static const Color limeWash = Color(0xFF1E2410);

  // Text
  static const Color textPrimary = Color(0xFFF5F6F4);
  static const Color textSecondary = Color(0xFF9A9DA8);
  static const Color textTertiary = Color(0xFF63666F);
  static const Color onLime = Color(0xFF0B0C0E);

  // Semantic
  static const Color danger = Color(0xFFFF5A4E);
  static const Color warning = Color(0xFFFFB020);
  static const Color info = Color(0xFF4EA8FF);
  static const Color success = Color(0xFF3DDC84);

  // Chart
  static const Color chartTrack = Color(0xFF23252D);
}

class AppRadius {
  const AppRadius._();
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;
}

class AppSpace {
  const AppSpace._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Typography.
///
/// `BarlowCondensed` carries the big athletic numerals (tall, narrow, reads
/// well at a glance while moving). `Inter` handles UI copy.
class AppText {
  const AppText._();

  static const String display = 'BarlowCondensed';
  static const String ui = 'Inter';

  /// The hero metric — e.g. distance `6.42`.
  static TextStyle hero({Color color = AppColors.textPrimary, double size = 76}) {
    return TextStyle(
      fontFamily: display,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 0.92,
      letterSpacing: -1.5,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Secondary hero — duration, pace.
  static TextStyle metric({Color color = AppColors.textPrimary, double size = 44}) {
    return TextStyle(
      fontFamily: display,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 0.95,
      letterSpacing: -0.5,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Small all-caps label above a metric.
  static const TextStyle label = TextStyle(
    fontFamily: ui,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.6,
    color: AppColors.textTertiary,
  );

  static const TextStyle labelBright = TextStyle(
    fontFamily: ui,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
    color: AppColors.textSecondary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: ui,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: ui,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontFamily: ui,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: ui,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.4,
    color: AppColors.textTertiary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: ui,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
  );

  static const TextStyle button = TextStyle(
    fontFamily: ui,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: AppColors.onLime,
  );

  /// Italic condensed display used for activity titles.
  static const TextStyle displayItalic = TextStyle(
    fontFamily: display,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    fontStyle: FontStyle.italic,
    height: 1.0,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );
}

class AppTheme {
  const AppTheme._();

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.lime,
      onPrimary: AppColors.onLime,
      secondary: AppColors.limeBright,
      onSecondary: AppColors.onLime,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      canvasColor: AppColors.bg,
      fontFamily: AppText.ui,
      splashFactory: InkSparkle.splashFactory,
      dividerColor: AppColors.hairline,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: AppText.ui,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimary, size: 20),
      ),
      textTheme: const TextTheme(
        bodyMedium: AppText.body,
        bodyLarge: AppText.bodyStrong,
        titleMedium: AppText.title,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceHigh,
        contentTextStyle: const TextStyle(
          fontFamily: AppText.ui,
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
    );
  }
}
