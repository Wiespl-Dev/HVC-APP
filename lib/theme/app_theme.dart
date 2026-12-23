import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const navy900 = Color(0xFF16295E);
  static const sky = Color(0xFF0388D6);
  static const ground = Color(0xFFF3F5F8);
  static const line = Color(0xFFE1E6EE);
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.ground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy900,
        primary: AppColors.navy900,
        surface: Colors.white,
      ),
    );

    // Apply IBM Plex Sans without passing TextTheme
    // into the Google Fonts TextTheme helper.
    final fontFamily = GoogleFonts.ibmPlexSans().fontFamily;

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: fontFamily,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: AppColors.line,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: AppColors.navy900,
            width: 1.5,
          ),
        ),
        labelStyle: const TextStyle(
          color: AppColors.muted,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navy900,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Monospace style for live readings and counts.
TextStyle monoStyle({
  double size = 16,
  FontWeight weight = FontWeight.w600,
  Color color = AppColors.ink,
}) {
  return GoogleFonts.ibmPlexMono(
    fontSize: size,
    fontWeight: weight,
    color: color,
  );
}
