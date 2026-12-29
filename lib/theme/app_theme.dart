import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AppColors {
  // Light palette — Warm Ivory + Deep Emerald + Desert Gold
  static const Color lightBackground = Color(0xFFF6F4EE);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEDE9DF);
  static const Color lightPrimary = Color(0xFF0E5A4C);
  static const Color lightPrimaryDeep = Color(0xFF083A31);
  static const Color lightGold = Color(0xFFC59642);
  static const Color lightText = Color(0xFF14211E);
  static const Color lightSubtext = Color(0xFF5A6B66);
  static const Color lightBorder = Color(0xFFE3DDD0);

  // Dark palette — Midnight Emerald Slate + Luminous Teal + Champagne Gold
  static const Color darkBackground = Color(0xFF0A1214);
  static const Color darkSurface = Color(0xFF122024);
  static const Color darkSurfaceVariant = Color(0xFF1A2D32);
  static const Color darkPrimary = Color(0xFF2EC4A6);
  static const Color darkPrimaryDeep = Color(0xFF0D3D35);
  static const Color darkGold = Color(0xFFE4BC6E);
  static const Color darkText = Color(0xFFF1F5F3);
  static const Color darkSubtext = Color(0xFF9AB0AA);
  static const Color darkBorder = Color(0xFF21363B);
}

class AppTheme {
  static String? get _arabicFontFamily => GoogleFonts.cairo().fontFamily;

  static const List<String> _fontFallback = [
    'SF Pro Arabic',
    'Geeza Pro',
    'Segoe UI',
    'Tahoma',
  ];

  static ThemeData light() {
    final fontFamily = _arabicFontFamily;
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      fontFamilyFallback: _fontFallback,
      colorScheme: const ColorScheme.light(
        primary: AppColors.lightPrimary,
        onPrimary: Colors.white,
        secondary: AppColors.lightGold,
        onSecondary: Color(0xFF1E1608),
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightText,
        surfaceContainerHighest: AppColors.lightSurfaceVariant,
        outline: AppColors.lightBorder,
      ),
      scaffoldBackgroundColor: AppColors.lightBackground,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: fontFamily,
        bodyColor: AppColors.lightText,
        displayColor: AppColors.lightText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.lightText,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: _fontFallback,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.lightText,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        indicatorColor: AppColors.lightPrimary.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontFamilyFallback: _fontFallback,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.lightPrimary : AppColors.lightSubtext,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.lightPrimary : AppColors.lightSubtext,
            size: 24,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorder,
        thickness: 1,
      ),
    );
  }

  static ThemeData dark() {
    final fontFamily = _arabicFontFamily;
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      fontFamilyFallback: _fontFallback,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkPrimary,
        onPrimary: Color(0xFF06211C),
        secondary: AppColors.darkGold,
        onSecondary: Color(0xFF1F1605),
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkText,
        surfaceContainerHighest: AppColors.darkSurfaceVariant,
        outline: AppColors.darkBorder,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: fontFamily,
        bodyColor: AppColors.darkText,
        displayColor: AppColors.darkText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.darkText,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: _fontFallback,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.darkText,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: AppColors.darkPrimary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontFamilyFallback: _fontFallback,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.darkPrimary : AppColors.darkSubtext,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.darkPrimary : AppColors.darkSubtext,
            size: 24,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
      ),
    );
  }
}
