import 'dart:io' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class PlatformUtils {
  /// Get the appropriate database path for the current platform
  static Future<String> getDatabasePath() async {
    if (kIsWeb) {
      // Web platform uses IndexedDB, return a web-compatible name
      return 'personal_finance_web.db';
    } else if (io.Platform.isWindows || io.Platform.isLinux || io.Platform.isMacOS) {
      // Desktop platforms
      final documentsDir = await getApplicationDocumentsDirectory();
      return p.join(documentsDir.path, 'personal_finance.db');
    } else {
      // Mobile platforms (iOS/Android)
      final documentsDir = await getApplicationDocumentsDirectory();
      return p.join(documentsDir.path, 'personal_finance.db');
    }
  }

  /// Check if we're running on a web platform
  static bool get isWeb => kIsWeb;

  /// Check if we're running on a desktop platform
  static bool get isDesktop => !kIsWeb && (io.Platform.isWindows || io.Platform.isLinux || io.Platform.isMacOS);

  /// Check if we're running on a mobile platform
  static bool get isMobile => !kIsWeb && (io.Platform.isAndroid || io.Platform.isIOS);

  /// Get platform name for debugging
  static String get platformName {
    if (kIsWeb) return 'Web';
    if (io.Platform.isWindows) return 'Windows';
    if (io.Platform.isLinux) return 'Linux';
    if (io.Platform.isMacOS) return 'macOS';
    if (io.Platform.isAndroid) return 'Android';
    if (io.Platform.isIOS) return 'iOS';
    return 'Unknown';
  }
}