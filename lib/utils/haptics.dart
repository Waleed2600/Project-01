import 'package:flutter/services.dart';

/// Utility class for haptic feedback
class Haptics {
  Haptics._();

  /// Light haptic feedback for selections and minor interactions
  static void light() {
    HapticFeedback.lightImpact();
  }

  /// Medium haptic feedback for moderate interactions
  static void medium() {
    HapticFeedback.mediumImpact();
  }

  /// Heavy haptic feedback for major interactions like deletions
  static void heavy() {
    HapticFeedback.heavyImpact();
  }

  /// Selection haptic for item selections
  static void selection() {
    HapticFeedback.selectionClick();
  }

  /// Success haptic pattern
  static void success() {
    light();
    Future.delayed(const Duration(milliseconds: 100), () => light());
  }

  /// Error haptic pattern
  static void error() {
    heavy();
  }

  /// Double tap haptic pattern
  static void doubleTap() {
    light();
    Future.delayed(const Duration(milliseconds: 50), () => light());
  }
}