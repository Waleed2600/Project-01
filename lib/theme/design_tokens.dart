import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Design system tokens for consistent spacing, radius, and elevation
class DesignTokens {
  DesignTokens._();

  /// Spacing scale based on 4px grid
  static const double space0 = 0;
  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 20;
  static const double space6 = 24;
  static const double space8 = 32;
  static const double space10 = 40;
  static const double space12 = 48;
  static const double space16 = 64;
  static const double space20 = 80;

  /// Radius scale for consistent rounded corners
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;
  static const double radiusFull = 1000;

  /// Elevation tokens for consistent shadows
  static const double elevation0 = 0;
  static const double elevation1 = 1;
  static const double elevation2 = 2;
  static const double elevation3 = 3;
  static const double elevation4 = 6;
  static const double elevation5 = 8;

  /// Minimum touch target size for accessibility
  static const double minTouchTarget = 48;

  /// Animation durations
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationMedium = Duration(milliseconds: 250);
  static const Duration durationSlow = Duration(milliseconds: 350);

  /// Typography weights
  static const FontWeight weightRegular = FontWeight.w400;
  static const FontWeight weightMedium = FontWeight.w500;
  static const FontWeight weightSemiBold = FontWeight.w600;
  static const FontWeight weightBold = FontWeight.w700;

  /// Get dynamic colors on Android 12+ or fallback palette
  static ColorScheme getDynamicColorScheme(Brightness brightness) {
    // Try to get dynamic colors on Android 12+
    try {
      final dynamicColors = ColorScheme.fromSeed(
        seedColor: const Color(0xFF0066CC),
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
      );
      return dynamicColors;
    } catch (e) {
      // Fallback to standard Material 3 colors
      return ColorScheme.fromSeed(
        seedColor: const Color(0xFF0066CC),
        brightness: brightness,
      );
    }
  }

  /// Standard border radius
  static BorderRadius get borderRadiusMd => BorderRadius.circular(radiusMd);
  static BorderRadius get borderRadiusLg => BorderRadius.circular(radiusLg);
  static BorderRadius get borderRadiusXl => BorderRadius.circular(radiusXl);

  /// Common edge insets
  static EdgeInsets get paddingAll4 => const EdgeInsets.all(space4);
  static EdgeInsets get paddingAll6 => const EdgeInsets.all(space6);
  static EdgeInsets get paddingAll8 => const EdgeInsets.all(space8);
  static EdgeInsets get paddingHorizontal4 => const EdgeInsets.symmetric(horizontal: space4);
  static EdgeInsets get paddingHorizontal6 => const EdgeInsets.symmetric(horizontal: space6);
  static EdgeInsets get paddingVertical3 => const EdgeInsets.symmetric(vertical: space3);
  static EdgeInsets get paddingVertical4 => const EdgeInsets.symmetric(vertical: space4);
}

/// Extension for haptic feedback
extension HapticFeedbackExtension on BuildContext {
  void lightHaptic() => HapticFeedback.lightImpact();
  void mediumHaptic() => HapticFeedback.mediumImpact();
  void heavyHaptic() => HapticFeedback.heavyImpact();
  void selectionHaptic() => HapticFeedback.selectionClick();
}