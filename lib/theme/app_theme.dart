import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// PawCare design tokens: soft pastel palette with a warm, friendly feel.
class AppColors {
  static const lavender = Color(0xFF8E7CC3);
  static const lavenderDark = Color(0xFF6A5AA8);
  static const lavenderLight = Color(0xFFEDE8FA);
  static const peach = Color(0xFFFFB38A);
  static const peachLight = Color(0xFFFFEDE3);
  static const mint = Color(0xFF7DD3B0);
  static const mintLight = Color(0xFFE3F7EF);
  static const sky = Color(0xFF8CC8F2);
  static const skyLight = Color(0xFFE5F3FD);
  static const rose = Color(0xFFF49AB4);
  static const roseLight = Color(0xFFFDE8EF);
  static const butter = Color(0xFFF7CF6B);
  static const butterLight = Color(0xFFFDF5DD);

  static const background = Color(0xFFFBF8FF);
  static const ink = Color(0xFF2E2A3B);
  static const inkSoft = Color(0xFF6E6880);
  static const error = Color(0xFFE5677F);
  static const success = Color(0xFF3FAF86);
}

class AppTheme {
  static const radius = 20.0;

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.lavender,
        primary: AppColors.lavender,
        secondary: AppColors.peach,
        tertiary: AppColors.mint,
        error: AppColors.error,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    final body = GoogleFonts.nunitoTextTheme(base.textTheme).apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    );
    final textTheme = body.copyWith(
      displaySmall: GoogleFonts.fredoka(
          fontSize: 36, fontWeight: FontWeight.w600, color: AppColors.ink),
      headlineMedium: GoogleFonts.fredoka(
          fontSize: 28, fontWeight: FontWeight.w600, color: AppColors.ink),
      headlineSmall: GoogleFonts.fredoka(
          fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.ink),
      titleLarge: GoogleFonts.fredoka(
          fontSize: 20, fontWeight: FontWeight.w500, color: AppColors.ink),
      titleMedium: GoogleFonts.fredoka(
          fontSize: 17, fontWeight: FontWeight.w500, color: AppColors.ink),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.ink,
        titleTextStyle: textTheme.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        prefixIconColor: AppColors.lavender,
        labelStyle: const TextStyle(color: AppColors.inkSoft),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lavenderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide:
              const BorderSide(color: AppColors.lavenderLight, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lavender, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.lavender,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius)),
          textStyle: GoogleFonts.fredoka(
              fontSize: 17, fontWeight: FontWeight.w500),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.lavenderDark,
          minimumSize: const Size.fromHeight(56),
          side: const BorderSide(color: AppColors.lavender, width: 2),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius)),
          textStyle: GoogleFonts.fredoka(
              fontSize: 17, fontWeight: FontWeight.w500),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.lavenderDark,
          textStyle: GoogleFonts.nunito(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide.none,
        labelStyle: GoogleFonts.nunito(
            fontWeight: FontWeight.w700, color: AppColors.ink),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentTextStyle: GoogleFonts.nunito(
            fontWeight: FontWeight.w600, color: Colors.white),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
