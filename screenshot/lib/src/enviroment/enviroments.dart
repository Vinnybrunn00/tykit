import 'dart:io';

class Enviroments {
  static String? get username =>
      Platform.environment['USERNAME'] ?? Platform.environment['USER'];

  static String? get getTempWindows {
    return Platform.environment['TEMP'];
  }

  static String get screenshotPath {
    final Directory screenshots = Directory('$getTempWindows\\screenshot');
    return screenshots.path;
  }

  static String? get getUserDataWindowsPath {
    return Platform.environment['USERPROFILE'];
  }

  static String get _startupPath {
    return '$getUserDataWindowsPath\\AppData\\Roaming\\Microsoft\\Windows\\Start Menu\\Programs\\Startup';
  }

  static String? get getStartupPath {
    final Directory directory = Directory(_startupPath);

    if (directory.existsSync()) {
      return directory.path;
    }
    return null;
  }
}
