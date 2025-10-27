import 'package:intl/intl.dart';

/// Formatters for currency, dates, and numbers
class Formatters {
  Formatters._();

  /// Format currency with symbol and locale
  static String currency(double amount, {String symbol = '\$', int decimalPlaces = 2}) {
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimalPlaces,
    );
    return formatter.format(amount);
  }

  /// Format currency without symbol (for inputs)
  static String currencyWithoutSymbol(double amount, {int decimalPlaces = 2}) {
    return amount.toStringAsFixed(decimalPlaces);
  }

  /// Format large numbers with K, M suffixes
  static String compactCurrency(double amount, {String symbol = '\$'}) {
    final formatter = NumberFormat.compactCurrency(symbol: symbol);
    return formatter.format(amount);
  }

  /// Format percentage
  static String percentage(double value, {int decimalPlaces = 1}) {
    final formatter = NumberFormat.percentPattern();
    formatter.minimumFractionDigits = decimalPlaces;
    formatter.maximumFractionDigits = decimalPlaces;
    return formatter.format(value / 100);
  }

  /// Format date in user-friendly format
  static String date(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    final difference = today.difference(dateOnly).inDays;
    
    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference == -1) {
      return 'Tomorrow';
    } else if (difference > 0 && difference <= 7) {
      return DateFormat('EEEE').format(date); // Day of week
    } else {
      return DateFormat('MMM d, y').format(date);
    }
  }

  /// Format date for display in lists
  static String dateShort(DateTime date) {
    final now = DateTime.now();
    final isThisYear = date.year == now.year;
    
    if (isThisYear) {
      return DateFormat('MMM d').format(date);
    } else {
      return DateFormat('MMM d, y').format(date);
    }
  }

  /// Format month and year
  static String monthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  /// Format month short
  static String monthShort(DateTime date) {
    return DateFormat('MMM').format(date);
  }

  /// Format time
  static String time(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  /// Format duration in readable format
  static String duration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}d';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m';
    } else {
      return '${duration.inSeconds}s';
    }
  }

  /// Format number with thousand separators
  static String number(double value) {
    final formatter = NumberFormat('#,##0.##');
    return formatter.format(value);
  }

  /// Format phone number (basic)
  static String phone(String phone) {
    if (phone.length == 10) {
      return '(${phone.substring(0, 3)}) ${phone.substring(3, 6)}-${phone.substring(6)}';
    }
    return phone;
  }

  /// Format file size
  static String fileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  /// Parse currency string to double
  static double? parseCurrency(String value) {
    // Remove currency symbols and whitespace
    final cleaned = value.replaceAll(RegExp(r'[^\d.-]'), '');
    return double.tryParse(cleaned);
  }

  /// Format relative time (ago/from now)
  static String relativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.isNegative) {
      final futureDiff = date.difference(now);
      if (futureDiff.inDays > 0) {
        return 'in ${futureDiff.inDays} days';
      } else if (futureDiff.inHours > 0) {
        return 'in ${futureDiff.inHours} hours';
      } else if (futureDiff.inMinutes > 0) {
        return 'in ${futureDiff.inMinutes} minutes';
      } else {
        return 'in a moment';
      }
    }
    
    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'just now';
    }
  }
}