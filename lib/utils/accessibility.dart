import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// Accessibility helpers for semantic labels and reduced motion
class AccessibilityHelper {
  AccessibilityHelper._();

  /// Check if reduced motion is enabled
  static bool isReducedMotionEnabled(BuildContext context) {
    return MediaQuery.of(context).accessibleNavigation;
  }

  /// Check if high contrast is enabled
  static bool isHighContrastEnabled(BuildContext context) {
    return MediaQuery.of(context).highContrast;
  }

  /// Get appropriate animation duration based on reduced motion setting
  static Duration getAnimationDuration(BuildContext context, Duration normalDuration) {
    return isReducedMotionEnabled(context) ? Duration.zero : normalDuration;
  }

  /// Create semantic label for currency amounts
  static String currencySemanticLabel(double amount, String currency) {
    final isPositive = amount >= 0;
    final formattedAmount = amount.abs().toStringAsFixed(2);
    final sign = isPositive ? '' : 'negative ';
    return '$sign$currency$formattedAmount';
  }

  /// Create semantic label for progress indicators
  static String progressSemanticLabel(double current, double target, String unit) {
    final percentage = ((current / target) * 100).round();
    return 'Progress: ${current.toStringAsFixed(0)} of ${target.toStringAsFixed(0)} $unit, $percentage percent complete';
  }

  /// Create semantic label for charts
  static String chartSemanticLabel(String title, List<String> dataPoints) {
    return '$title chart with ${dataPoints.length} data points: ${dataPoints.join(', ')}';
  }

  /// Wrapper for Semantics with common properties
  static Widget semanticsWrapper({
    required Widget child,
    required String label,
    String? hint,
    bool button = false,
    bool header = false,
    bool liveRegion = false,
    VoidCallback? onTap,
  }) {
    return Semantics(
      label: label,
      hint: hint,
      button: button,
      header: header,
      liveRegion: liveRegion,
      onTap: onTap,
      child: child,
    );
  }

  /// Create merge semantics for grouped content
  static Widget mergeSemantics({
    required Widget child,
    String? label,
  }) {
    return MergeSemantics(
      child: Semantics(
        label: label,
        child: child,
      ),
    );
  }

  /// Exclude from semantics tree
  static Widget excludeSemantics({required Widget child}) {
    return ExcludeSemantics(child: child);
  }

  /// Announce message to screen reader
  static void announce(BuildContext context, String message) {
    SemanticsService.announce(message, TextDirection.ltr);
  }

  /// Check if text scaling is above threshold
  static bool isLargeTextScale(BuildContext context, {double threshold = 1.5}) {
    return MediaQuery.textScaleFactorOf(context) > threshold;
  }

  /// Get appropriate padding for large text
  static EdgeInsets getLargeTextPadding(BuildContext context, EdgeInsets normalPadding) {
    if (isLargeTextScale(context)) {
      return normalPadding * 1.2;
    }
    return normalPadding;
  }
}