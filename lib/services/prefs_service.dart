import 'package:shared_preferences/shared_preferences.dart';

// TODO[Waleed]: Implement user preferences, settings, and budget alert threshold management
class PrefsService {
  static SharedPreferences? _prefs;
  
  // Keys for preferences
  static const String _currencyKey = 'currency';
  static const String _startOfMonthDayKey = 'start_of_month_day';
  static const String _overallBudgetThresholdKey = 'overall_budget_threshold';
  static const String _budgetAlertsEnabledKey = 'budget_alerts_enabled';
  static const String _categoryBudgetPrefix = 'category_budget_';
  static const String _firstLaunchKey = 'first_launch';
  static const String _themeKey = 'theme_mode';
  static const String _notificationTimeKey = 'notification_time';

  /// Initialize preferences
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Get SharedPreferences instance
  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('PrefsService not initialized. Call PrefsService.init() first.');
    }
    return _prefs!;
  }

  // CURRENCY SETTINGS

  /// Gets the user's preferred currency symbol
  static String getCurrency() {
    return prefs.getString(_currencyKey) ?? '\$';
  }

  /// Sets the user's preferred currency symbol
  static Future<bool> setCurrency(String currency) {
    return prefs.setString(_currencyKey, currency);
  }

  // START OF MONTH SETTINGS

  /// Gets the start of month day (1-31)
  static int getStartOfMonthDay() {
    return prefs.getInt(_startOfMonthDayKey) ?? 1;
  }

  /// Sets the start of month day (1-31)
  static Future<bool> setStartOfMonthDay(int day) {
    if (day < 1 || day > 31) {
      throw ArgumentError('Start of month day must be between 1 and 31');
    }
    return prefs.setInt(_startOfMonthDayKey, day);
  }

  // BUDGET ALERT SETTINGS

  /// Gets whether budget alerts are enabled
  static bool getBudgetAlertsEnabled() {
    return prefs.getBool(_budgetAlertsEnabledKey) ?? true;
  }

  /// Sets whether budget alerts are enabled
  static Future<bool> setBudgetAlertsEnabled(bool enabled) {
    return prefs.setBool(_budgetAlertsEnabledKey, enabled);
  }

  /// Gets the overall monthly budget threshold
  static double getOverallBudgetThreshold() {
    return prefs.getDouble(_overallBudgetThresholdKey) ?? 0.0;
  }

  /// Sets the overall monthly budget threshold
  static Future<bool> setOverallBudgetThreshold(double threshold) {
    if (threshold < 0) {
      throw ArgumentError('Budget threshold cannot be negative');
    }
    return prefs.setDouble(_overallBudgetThresholdKey, threshold);
  }

  /// Gets budget threshold for a specific category
  static double getCategoryBudgetThreshold(int categoryId) {
    return prefs.getDouble('$_categoryBudgetPrefix$categoryId') ?? 0.0;
  }

  /// Sets budget threshold for a specific category
  static Future<bool> setCategoryBudgetThreshold(int categoryId, double threshold) {
    if (threshold < 0) {
      throw ArgumentError('Category budget threshold cannot be negative');
    }
    return prefs.setDouble('$_categoryBudgetPrefix$categoryId', threshold);
  }

  /// Gets all category budget thresholds
  static Map<int, double> getAllCategoryBudgetThresholds() {
    final Map<int, double> categoryBudgets = {};
    final keys = prefs.getKeys();
    
    for (final key in keys) {
      if (key.startsWith(_categoryBudgetPrefix)) {
        final categoryIdString = key.substring(_categoryBudgetPrefix.length);
        final categoryId = int.tryParse(categoryIdString);
        if (categoryId != null) {
          categoryBudgets[categoryId] = prefs.getDouble(key) ?? 0.0;
        }
      }
    }
    
    return categoryBudgets;
  }

  /// Removes budget threshold for a specific category
  static Future<bool> removeCategoryBudgetThreshold(int categoryId) {
    return prefs.remove('$_categoryBudgetPrefix$categoryId');
  }

  // APP SETTINGS

  /// Checks if this is the first app launch
  static bool isFirstLaunch() {
    return prefs.getBool(_firstLaunchKey) ?? true;
  }

  /// Sets first launch flag to false
  static Future<bool> setFirstLaunchComplete() {
    return prefs.setBool(_firstLaunchKey, false);
  }

  /// Gets theme mode preference
  static String getThemeMode() {
    return prefs.getString(_themeKey) ?? 'system';
  }

  /// Sets theme mode preference
  static Future<bool> setThemeMode(String mode) {
    if (!['light', 'dark', 'system'].contains(mode)) {
      throw ArgumentError('Theme mode must be light, dark, or system');
    }
    return prefs.setString(_themeKey, mode);
  }

  /// Gets notification time preference (in minutes from midnight)
  static int getNotificationTime() {
    return prefs.getInt(_notificationTimeKey) ?? 540; // Default: 9:00 AM
  }

  /// Sets notification time preference (in minutes from midnight)
  static Future<bool> setNotificationTime(int minutesFromMidnight) {
    if (minutesFromMidnight < 0 || minutesFromMidnight >= 1440) {
      throw ArgumentError('Notification time must be between 0 and 1439 minutes');
    }
    return prefs.setInt(_notificationTimeKey, minutesFromMidnight);
  }

  // UTILITY METHODS

  /// Clears all preferences (for testing or reset functionality)
  static Future<bool> clearAll() {
    return prefs.clear();
  }

  /// Gets all preference keys
  static Set<String> getAllKeys() {
    return prefs.getKeys();
  }

  /// Exports all preferences as a map
  static Map<String, dynamic> exportPreferences() {
    final Map<String, dynamic> exportMap = {};
    final keys = prefs.getKeys();
    
    for (final key in keys) {
      final value = prefs.get(key);
      exportMap[key] = value;
    }
    
    return exportMap;
  }

  /// Imports preferences from a map
  static Future<void> importPreferences(Map<String, dynamic> importMap) async {
    for (final entry in importMap.entries) {
      final key = entry.key;
      final value = entry.value;
      
      if (value is String) {
        await prefs.setString(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is List<String>) {
        await prefs.setStringList(key, value);
      }
    }
  }

  /// Calculates budget alert level based on current spending
  static BudgetAlertLevel calculateBudgetAlertLevel({
    required double currentSpending,
    required double budgetThreshold,
  }) {
    if (budgetThreshold <= 0) return BudgetAlertLevel.none;
    
    final percentage = currentSpending / budgetThreshold;
    
    if (percentage >= 1.0) {
      return BudgetAlertLevel.exceeded;
    } else if (percentage >= 0.9) {
      return BudgetAlertLevel.critical;
    } else if (percentage >= 0.75) {
      return BudgetAlertLevel.warning;
    } else if (percentage >= 0.5) {
      return BudgetAlertLevel.info;
    }
    
    return BudgetAlertLevel.none;
  }
}

enum BudgetAlertLevel {
  none,
  info,
  warning,
  critical,
  exceeded,
}

extension BudgetAlertLevelExtension on BudgetAlertLevel {
  String get displayName {
    switch (this) {
      case BudgetAlertLevel.none:
        return 'None';
      case BudgetAlertLevel.info:
        return 'Info';
      case BudgetAlertLevel.warning:
        return 'Warning';
      case BudgetAlertLevel.critical:
        return 'Critical';
      case BudgetAlertLevel.exceeded:
        return 'Exceeded';
    }
  }

  String get description {
    switch (this) {
      case BudgetAlertLevel.none:
        return 'Spending is well within budget';
      case BudgetAlertLevel.info:
        return 'You\'ve spent 50% of your budget';
      case BudgetAlertLevel.warning:
        return 'You\'ve spent 75% of your budget';
      case BudgetAlertLevel.critical:
        return 'You\'ve spent 90% of your budget';
      case BudgetAlertLevel.exceeded:
        return 'You have exceeded your budget';
    }
  }
}