import 'dart:io';

class Enviroments {
  static String? get username =>
      Platform.environment['USERNAME'] ?? Platform.environment['USER'];

  static String? get getTempWindows {
    return Platform.environment['TEMP'];
  }

  static String? get getUserDataWindowsPath {
    return Platform.environment['USERPROFILE'];
  }

  static String get screenshotPath {
    final Directory screenshots = Directory('$getTempWindows\\screenshot');
    return screenshots.path;
  }

  static String get _startupPath {
    return '$getUserDataWindowsPath\\AppData\\Roaming\\Microsoft\\Windows\\Start Menu\\Programs\\Startup';
  }

  static String? get downloadPath {
    if (getUserDataWindowsPath != null) {
      return _foldersDefaultUser('$getUserDataWindowsPath\\Downloads');
    }
    return null;
  }

  static String? get documentPath {
    if (getUserDataWindowsPath != null) {
      return _foldersDefaultUser('$getUserDataWindowsPath\\Documents');
    }
    return null;
  }

  static String? get imagesPath {
    if (getUserDataWindowsPath != null) {
      return _foldersDefaultUser('$getUserDataWindowsPath\\Pictures');
    }
    return null;
  }

  static String? get videosPath {
    if (getUserDataWindowsPath != null) {
      return _foldersDefaultUser('$getUserDataWindowsPath\\Videos');
    }
    return null;
  }

  static String? get desktopPath {
    if (getUserDataWindowsPath != null) {
      return _foldersDefaultUser('$getUserDataWindowsPath\\Desktop');
    }
    return null;
  }

  static String? _foldersDefaultUser(String path) {
    final Directory directory = Directory(path);

    if (!directory.existsSync()) {
      return null;
    }
    return directory.path;
  }

  static String get zipFileTemp {
    return '$getTempWindows\\temp.zip';
  }

  static String get _chromeFolder {
    return '$getUserDataWindowsPath\\AppData\\Local\\Google\\Chrome';
  }

  static String get userDataDic {
    return '$_chromeFolder\\User Data';
  }

  static String get historyEdgePath {
    return '$getUserDataWindowsPath\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\History';
  }

  static String get historyOperaPath {
    return '$getUserDataWindowsPath\\AppData\\Roaming\\Opera Software\\Opera Stable\\Default\\History';
  }

  static String get historyOperaGXPath {
    return '$getUserDataWindowsPath\\AppData\\Roaming\\Opera Software\\Opera GX Stable\\History';
  }

  static String get createTemp {
    return '$getTempWindows\\temp';
  }

  static String? get getStartupPath {
    final Directory directory = Directory(_startupPath);

    if (directory.existsSync()) {
      return directory.path;
    }
    return null;
  }
}
