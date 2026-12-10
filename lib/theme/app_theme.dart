import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Colors taken from the Figma design (file "E-Claim", Page 1).
abstract final class AppColors {
  static const background = Color(0xFFF9F8F5);
  static const surface = Colors.white;
  static const border = Color(0xFFEAE3D9);
  static const text = Color(0xFF231E19);
  static const textMuted = Color(0xFF625C54);
  static const primary = Color(0xFFFFB817);
  static const accent = Color(0xFF934500);
  static const soft = Color(0xFFFFF0D0);
  static const softBorder = Color(0xFFF6DDA8);
  static const dark = Color(0xFF2D241C);
  static const darkTile = Color(0xFF48372A);
  static const darkAccent = Color(0xFFFFC657);
  static const darkText = Color(0xFFF1E8DB);
  static const stepIdle = Color(0xFFF0EDE7);
  static const stepLine = Color(0xFFE9E4DC);
  static const checkboxBorder = Color(0xFFBDB3A8);
  static const error = Color(0xFFAB2824);
  static const errorBorder = Color(0xFFC54F46);
  static const success = Color(0xFF2E7D4F);
  static const successSoft = Color(0xFFE3F1E8);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: AppColors.text,
      surface: AppColors.background,
      onSurface: AppColors.text,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.background,
  );
  final textTheme = GoogleFonts.interTextTheme(base.textTheme)
      .apply(bodyColor: AppColors.text, displayColor: AppColors.text);
  OutlineInputBorder outline(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color),
  );
  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
      border: outline(AppColors.border),
      enabledBorder: outline(AppColors.border),
      focusedBorder: outline(AppColors.primary),
      errorBorder: outline(AppColors.errorBorder),
      focusedErrorBorder: outline(AppColors.errorBorder),
      errorStyle: const TextStyle(
        color: AppColors.error,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
      prefixIconColor: AppColors.textMuted,
      suffixIconColor: AppColors.textMuted,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.surface,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.text),
      side: const BorderSide(color: AppColors.checkboxBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
