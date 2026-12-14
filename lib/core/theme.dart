import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Duolingo-inspired color tokens for Sprout.
abstract final class AppColors {
  // Brand greens
  static const Color primary = Color(0xFF58CC02);
  static const Color primaryShadow = Color(0xFF46A302);
  static const Color primarySoft = Color(0xFFE9FBD8);
  static const Color leafAccent = Color(0xFFA3E635);

  // Surfaces & neutrals (Light)
  static const Color cream = Color(0xFFFFF8E7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E5E5);
  static const Color borderDark = Color(0xFFD0D0D0);
  static const Color textPrimary = Color(0xFF3C3C3C);
  static const Color textSecondary = Color(0xFF777777);
  static const Color locked = Color(0xFFE5E5E5);
  static const Color lockedShadow = Color(0xFFC4C4C4);

  // Surfaces & neutrals (Dark)
  static const Color darkBackground = Color(0xFF131F24);
  static const Color darkSurface = Color(0xFF1B2B33);
  static const Color darkBorder = Color(0xFF314652);
  static const Color darkTextPrimary = Color(0xFFF3F6F8);
  static const Color darkTextSecondary = Color(0xFFA6B7C2);

  // Gamification accents
  static const Color amber = Color(0xFFFFC800);
  static const Color amberShadow = Color(0xFFE5A900);
  static const Color amberSoft = Color(0xFFFFF5CC);

  static const Color orange = Color(0xFFFF9600);
  static const Color orangeShadow = Color(0xFFCC7700);

  static const Color error = Color(0xFFFF4B4B);
  static const Color errorShadow = Color(0xFFD93636);
  static const Color errorSoft = Color(0xFFFFE5E5);

  static const Color sky = Color(0xFF1CB0F6);
  static const Color skyShadow = Color(0xFF1899D6);
  static const Color skySoft = Color(0xFFE1F5FE);

  static const Color purple = Color(0xFFCE82FF);
  static const Color purpleShadow = Color(0xFFA560E8);
  static const Color purpleSoft = Color(0xFFF5E8FF);
}

/// Light and dark Material 3 themes styled with Nunito and chunky geometry.
abstract final class AppTheme {
  static final ThemeData lightTheme = _buildLightTheme();
  static final ThemeData darkTheme = _buildDarkTheme();

  static ThemeData _buildLightTheme() {
    final baseText = GoogleFonts.nunitoTextTheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.amber,
        onSecondary: AppColors.textPrimary,
        tertiary: AppColors.sky,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
        onError: Colors.white,
        outline: AppColors.border,
      ),
      textTheme: _buildTextTheme(
        baseText,
        AppColors.textPrimary,
        AppColors.textSecondary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.nunito(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
      inputDecorationTheme: _buildInputTheme(
        fillColor: AppColors.surface,
        borderColor: AppColors.border,
        textColor: AppColors.textPrimary,
        hintColor: AppColors.textSecondary,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 2,
      ),
    );
  }

  static ThemeData _buildDarkTheme() {
    final baseText = GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.amber,
        onSecondary: AppColors.textPrimary,
        tertiary: AppColors.sky,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkTextPrimary,
        error: AppColors.error,
        onError: Colors.white,
        outline: AppColors.darkBorder,
      ),
      textTheme: _buildTextTheme(
        baseText,
        AppColors.darkTextPrimary,
        AppColors.darkTextSecondary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.nunito(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.darkTextPrimary,
        ),
      ),
      inputDecorationTheme: _buildInputTheme(
        fillColor: AppColors.darkSurface,
        borderColor: AppColors.darkBorder,
        textColor: AppColors.darkTextPrimary,
        hintColor: AppColors.darkTextSecondary,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 2,
      ),
    );
  }

  static TextTheme _buildTextTheme(
    TextTheme base,
    Color primary,
    Color secondary,
  ) {
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontWeight: FontWeight.w900,
        color: primary,
        letterSpacing: -0.5,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: primary,
        letterSpacing: -0.3,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: primary,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: primary,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: secondary,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: secondary,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
      ),
    );
  }

  static InputDecorationTheme _buildInputTheme({
    required Color fillColor,
    required Color borderColor,
    required Color textColor,
    required Color hintColor,
  }) {
    final radius = BorderRadius.circular(16);
    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: GoogleFonts.nunito(
        color: hintColor,
        fontWeight: FontWeight.w600,
      ),
      labelStyle: GoogleFonts.nunito(
        color: hintColor,
        fontWeight: FontWeight.w700,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: borderColor, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.primary, width: 2.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.error, width: 2.5),
      ),
    );
  }
}

/// Convenience extension for accessing theme-aware border/surface colors.
extension SproutThemeExt on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get cardSurface => isDark ? AppColors.darkSurface : AppColors.surface;
  Color get cardBorder => isDark ? AppColors.darkBorder : AppColors.border;
  Color get mutedText =>
      isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
}
