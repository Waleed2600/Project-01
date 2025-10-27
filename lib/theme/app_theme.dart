import 'package:flutter/material.dart';
import 'design_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final colorScheme = DesignTokens.getDynamicColorScheme(Brightness.light);

    return _buildTheme(colorScheme, Brightness.light);
  }

  static ThemeData dark() {
    final colorScheme = DesignTokens.getDynamicColorScheme(Brightness.dark);

    return _buildTheme(colorScheme, Brightness.dark);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme, Brightness brightness) {
    final isLight = brightness == Brightness.light;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: brightness,
      scaffoldBackgroundColor: isLight ? Colors.grey[50] : Colors.grey[900],
      
      // App Bar Theme with design tokens
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: DesignTokens.elevation2,
        centerTitle: true,
        surfaceTintColor: colorScheme.surfaceTint,
      ),

      // Card Theme with design tokens
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
        elevation: DesignTokens.elevation2,
        shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderRadiusMd),
        margin: const EdgeInsets.symmetric(vertical: DesignTokens.space1),
      ),

      // Input Decoration with design tokens
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.space3,
          vertical: DesignTokens.space3,
        ),
        border: OutlineInputBorder(
          borderRadius: DesignTokens.borderRadiusMd,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: DesignTokens.borderRadiusMd,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: DesignTokens.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: DesignTokens.borderRadiusMd,
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),

      // Button Themes with design tokens
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: DesignTokens.elevation2,
          shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderRadiusMd),
          padding: DesignTokens.paddingHorizontal6.copyWith(top: DesignTokens.space3, bottom: DesignTokens.space3),
          minimumSize: const Size(DesignTokens.minTouchTarget, DesignTokens.minTouchTarget),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderRadiusMd),
          padding: DesignTokens.paddingHorizontal4.copyWith(top: DesignTokens.space2, bottom: DesignTokens.space2),
          minimumSize: const Size(DesignTokens.minTouchTarget, DesignTokens.minTouchTarget),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderRadiusMd),
          padding: DesignTokens.paddingHorizontal6.copyWith(top: DesignTokens.space3, bottom: DesignTokens.space3),
          minimumSize: const Size(DesignTokens.minTouchTarget, DesignTokens.minTouchTarget),
        ),
      ),

      // FAB Theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: DesignTokens.elevation4,
        shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderRadiusXl),
      ),

      // Bottom Sheet Theme
      bottomSheetTheme: BottomSheetThemeData(
        elevation: DesignTokens.elevation5,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(DesignTokens.radiusXl),
            topRight: Radius.circular(DesignTokens.radiusXl),
          ),
        ),
        backgroundColor: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
      ),

      // Dialog Theme
      dialogTheme: DialogThemeData(
        elevation: DesignTokens.elevation5,
        shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderRadiusXl),
        backgroundColor: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
      ),

      // Chip Theme with design tokens
      chipTheme: ChipThemeData(
        selectedColor: colorScheme.primaryContainer,
        backgroundColor: colorScheme.surfaceContainerHighest,
        labelStyle: TextStyle(
          fontSize: 13,
          color: colorScheme.onSurfaceVariant,
        ),
        shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderRadiusMd),
        elevation: DesignTokens.elevation1,
        pressElevation: DesignTokens.elevation2,
      ),

      // List Tile Theme
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderRadiusMd),
        contentPadding: DesignTokens.paddingHorizontal4,
        minVerticalPadding: DesignTokens.space2,
      ),

      // Typography with design tokens
      textTheme: _buildTextTheme(colorScheme),
    );
  }

  static TextTheme _buildTextTheme(ColorScheme colorScheme) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 57,
        fontWeight: DesignTokens.weightBold,
        color: colorScheme.onSurface,
        letterSpacing: -0.25,
      ),
      displayMedium: TextStyle(
        fontSize: 45,
        fontWeight: DesignTokens.weightBold,
        color: colorScheme.onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: 36,
        fontWeight: DesignTokens.weightSemiBold,
        color: colorScheme.onSurface,
      ),
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: DesignTokens.weightSemiBold,
        color: colorScheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: DesignTokens.weightSemiBold,
        color: colorScheme.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: DesignTokens.weightSemiBold,
        color: colorScheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: DesignTokens.weightMedium,
        color: colorScheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: DesignTokens.weightMedium,
        color: colorScheme.onSurface,
        letterSpacing: 0.15,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: DesignTokens.weightMedium,
        color: colorScheme.onSurface,
        letterSpacing: 0.1,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: DesignTokens.weightRegular,
        color: colorScheme.onSurface,
        letterSpacing: 0.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: DesignTokens.weightRegular,
        color: colorScheme.onSurface,
        letterSpacing: 0.25,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: DesignTokens.weightRegular,
        color: colorScheme.onSurfaceVariant,
        letterSpacing: 0.4,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: DesignTokens.weightMedium,
        color: colorScheme.onSurface,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: DesignTokens.weightMedium,
        color: colorScheme.onSurface,
        letterSpacing: 0.5,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: DesignTokens.weightMedium,
        color: colorScheme.onSurface,
        letterSpacing: 0.5,
      ),
    );
  }
}
