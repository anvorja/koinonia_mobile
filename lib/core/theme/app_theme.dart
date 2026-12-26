import 'package:flutter/material.dart';

/// Same palette as `koinonia_web/src/styles/tokens.css`.
abstract final class AppTheme {
  static const gold = Color(0xFFE9BE62);
  static const olive = Color(0xFF1F5A48);
  static const ink = Color(0xFF17251F);

  /// Around the text of a row, in line with the dividers of the panels.
  static const rowPadding = EdgeInsets.symmetric(horizontal: 16);

  /// Around what is not a row but goes inside a panel.
  static const blockPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 14,
  );

  static final light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: olive,
      onPrimary: Color(0xFFFDFEFD),
      secondary: olive,
      onSecondary: Color(0xFFFDFEFD),
      secondaryContainer: Color(0xFFDFEBE5),
      onSecondaryContainer: olive,
      tertiary: gold,
      onTertiary: ink,
      error: Color(0xFFB3261E),
      onError: Color(0xFFFDFEFD),
      surface: Color(0xFFF4F7F5),
      onSurface: ink,
      onSurfaceVariant: Color(0xFF4C5F56),
      surfaceContainerLowest: Color(0xFFFDFEFD),
      surfaceContainer: Color(0xFFFDFEFD),
      surfaceContainerHighest: Color(0xFFE8EEEB),
      outline: Color(0xFF7D8F86),
      outlineVariant: Color(0xFFD3DDD8),
    ),
  );

  static final dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF8FD3B6),
      onPrimary: Color(0xFF0E1F18),
      secondary: Color(0xFF8FD3B6),
      onSecondary: Color(0xFF0E1F18),
      secondaryContainer: Color(0xFF26382F),
      onSecondaryContainer: Color(0xFFB5E3CF),
      tertiary: gold,
      onTertiary: ink,
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF0E1F18),
      surface: Color(0xFF101A16),
      onSurface: Color(0xFFE8EFEB),
      onSurfaceVariant: Color(0xFFAFC0B7),
      surfaceContainerLowest: Color(0xFF1A2721),
      surfaceContainer: Color(0xFF1A2721),
      surfaceContainerHighest: Color(0xFF22312A),
      outline: Color(0xFF7B8F85),
      outlineVariant: Color(0xFF2F4138),
    ),
  );

  static ThemeData _build(ColorScheme colors) {
    TextStyle style(double size, FontWeight weight, double height) => TextStyle(
      // Explicit: buttons and labels use these styles without inheriting.
      fontFamily: 'DM Sans',
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: size >= 24 ? -0.4 : 0,
      color: colors.onSurface,
    );
    final text = TextTheme(
      headlineLarge: style(24, FontWeight.w700, 1.25),
      headlineSmall: style(18, FontWeight.w600, 1.35),
      titleLarge: style(18, FontWeight.w600, 1.35),
      titleMedium: style(16, FontWeight.w600, 1.4),
      bodyLarge: style(15, FontWeight.w400, 1.5),
      bodyMedium: style(14, FontWeight.w400, 1.5),
      bodySmall: style(13, FontWeight.w400, 1.45),
      labelLarge: style(15, FontWeight.w600, 1.3),
      labelMedium: style(13, FontWeight.w500, 1.2),
    );
    // Flutter keeps 48 for the finger around what is seen.
    const buttonSize = Size(64, 40);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 8);
    // Only a line below the text, without a box.
    UnderlineInputBorder border(Color color, [double width = 1]) =>
        UnderlineInputBorder(
          borderSide: BorderSide(color: color, width: width),
        );
    return ThemeData(
      colorScheme: colors,
      fontFamily: 'DM Sans',
      textTheme: text,
      scaffoldBackgroundColor: colors.surface,
      // 48 is what a finger needs. Rows add no height of their own on top.
      listTileTheme: const ListTileThemeData(
        minTileHeight: 48,
        minVerticalPadding: 10,
        contentPadding: rowPadding,
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: buttonPadding,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: buttonPadding,
          textStyle: text.labelLarge,
          foregroundColor: colors.onSurface,
          side: BorderSide(color: colors.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 11),
        enabledBorder: border(colors.outline),
        focusedBorder: border(colors.primary, 2),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error, 2),
        errorMaxLines: 3,
        helperMaxLines: 3,
        helperStyle: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        errorStyle: text.bodySmall?.copyWith(color: colors.error),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainer,
        indicatorColor: colors.secondaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelMedium?.copyWith(
            letterSpacing: -0.2,
            // One weight for both states: bold would wrap and move the icon.
            fontWeight: FontWeight.w500,
            color: selected
                ? colors.onSecondaryContainer
                : colors.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.onSecondaryContainer
                : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
