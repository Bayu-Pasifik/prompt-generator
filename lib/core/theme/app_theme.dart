import 'package:material_ui/material_ui.dart';

class AppColors {
  static const primaryLight = Color(0xFFC2410C);
  static const primaryDark = Color(0xFFFDBA74);
  static const surfaceLight = Color(0xFFFFFBF7);
  static const surfaceDark = Color(0xFF17130F);
  static const cardLight = Color(0xFFFFFFFF);
  static const cardDark = Color(0xFF211B16);
  static const lineLight = Color(0xFFEADFD3);
  static const lineDark = Color(0xFF3A3027);
  static const onSurfaceLight = Color(0xFF1F1A15);
  static const onSurfaceDark = Color(0xFFEFE8DF);
  static const successLight = Color(0xFF16A34A);
  static const successDark = Color(0xFF4ADE80);
}

const monoFontFamily = 'Consolas';
const monoFallback = ['Cascadia Mono', 'Roboto Mono', 'monospace'];

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final primary = dark ? AppColors.primaryDark : AppColors.primaryLight;
  final surface = dark ? AppColors.surfaceDark : AppColors.surfaceLight;
  final card = dark ? AppColors.cardDark : AppColors.cardLight;
  final line = dark ? AppColors.lineDark : AppColors.lineLight;
  final onSurface = dark ? AppColors.onSurfaceDark : AppColors.onSurfaceLight;

  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.primaryLight,
        brightness: brightness,
      ).copyWith(
        primary: primary,
        onPrimary: dark ? const Color(0xFF2B1200) : Colors.white,
        surface: surface,
        onSurface: onSurface,
        outlineVariant: line,
        surfaceContainerLowest: card,
        surfaceContainerLow: card,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: surface,
    dividerColor: line,
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: line),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: onSurface,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size(48, 48),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size(48, 48),
        side: BorderSide(color: line),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: line),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    focusColor: primary.withValues(alpha: 0.2),
  );
}

TextStyle monoStyle(BuildContext context, {double size = 13}) => TextStyle(
  fontFamily: monoFontFamily,
  fontFamilyFallback: monoFallback,
  fontSize: size,
  height: 1.5,
  color: Theme.of(context).colorScheme.onSurface,
);
