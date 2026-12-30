import 'package:flutter/material.dart';

/// Same palette as `koinonia_web/src/styles/tokens.css`.
/// Black or white to act, green for what is active, red to remove.
abstract final class AppTheme {
  /// Something new or chosen.
  static const gold = Color(0xFFFFD25E);
  static const ink = Color(0xFF1D1602);

  /// To step forward.
  static const go = Color(0xFF00E599);
  static const onGo = Color(0xFF04140E);

  /// The ground of the welcome, the same in both themes.
  static const brand = Color(0xFF05291F);
  static const onBrand = Color(0xFFF3F8F6);
  static const onBrandQuiet = Color(0xFFB3D8CA);

  static const panelShape = BorderRadius.all(Radius.circular(10));
  static const controlShape = BorderRadius.all(Radius.circular(8));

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
      primary: Color(0xFF0C0D0D),
      onPrimary: Color(0xFFFAFAFA),
      secondary: Color(0xFF00754F),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFD3F8E8),
      onSecondaryContainer: Color(0xFF005C3E),
      tertiary: gold,
      onTertiary: ink,
      error: Color(0xFFC0162F),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFD11F3A),
      onErrorContainer: Color(0xFFFFFFFF),
      surface: Color(0xFFF5F5F5),
      onSurface: Color(0xFF0C0D0D),
      onSurfaceVariant: Color(0xFF5E6262),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainer: Color(0xFFFFFFFF),
      surfaceContainerHigh: Color(0xFFFFFFFF),
      surfaceContainerHighest: Color(0xFFE4E5E5),
      outline: Color(0xFF8C9090),
      outlineVariant: Color(0xFFE2E3E3),
    ),
  );

  static final dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFF5F6F6),
      onPrimary: Color(0xFF0C0D0D),
      secondary: Color(0xFF19E6A2),
      onSecondary: Color(0xFF04140E),
      secondaryContainer: Color(0xFF06382A),
      onSecondaryContainer: Color(0xFF7FF0C6),
      tertiary: gold,
      onTertiary: ink,
      error: Color(0xFFFF97A2),
      onError: Color(0xFF0C0D0D),
      errorContainer: Color(0xFFCF2540),
      onErrorContainer: Color(0xFFFFFFFF),
      surface: Color(0xFF070808),
      onSurface: Color(0xFFF2F3F3),
      onSurfaceVariant: Color(0xFFA3A8A8),
      surfaceContainerLowest: Color(0xFF131515),
      surfaceContainer: Color(0xFF131515),
      surfaceContainerHigh: Color(0xFF191B1B),
      surfaceContainerHighest: Color(0xFF252828),
      outline: Color(0xFF6F7575),
      outlineVariant: Color(0xFF282B2B),
    ),
  );

  /// The button that takes something away.
  static ButtonStyle removes(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton.styleFrom(
      backgroundColor: colors.errorContainer,
      foregroundColor: colors.onErrorContainer,
    );
  }

  /// The one that opens the question.
  static ButtonStyle asksToRemove(BuildContext context) =>
      OutlinedButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.error,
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
    const buttonShape = RoundedRectangleBorder(borderRadius: controlShape);
    // Fields and marks are green where the person is.
    Color? marked(Set<WidgetState> states) =>
        states.contains(WidgetState.selected) &&
            !states.contains(WidgetState.disabled)
        ? colors.secondary
        : null;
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
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.labelLarge,
          foregroundColor: colors.onSurface,
          side: BorderSide(color: colors.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.secondary,
          shape: buttonShape,
        ),
      ),
      chipTheme: ChipThemeData(
        selectedColor: colors.secondaryContainer,
        shape: buttonShape,
      ),
      dialogTheme: const DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: panelShape),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(marked),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(marked),
        checkColor: WidgetStatePropertyAll(colors.onSecondary),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.secondary,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.secondary,
        selectionHandleColor: colors.secondary,
        selectionColor: colors.secondary.withValues(alpha: 0.3),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 11),
        enabledBorder: border(colors.outline),
        focusedBorder: border(colors.secondary, 2),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error, 2),
        // Whole, also with large text.
        errorMaxLines: 10,
        helperMaxLines: 10,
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
