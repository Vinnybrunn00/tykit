import 'dart:io';

import 'package:watchdog/src/enviroment/enviroments.dart';
import 'package:watchdog/src/logger/log_manager.dart';

class Utils {
  static String? get _tempWindows => Enviroments.getTempWindows;
  static String? get _startup => Enviroments.getStartupPath;

  static Future<void> autoMoveExecutable() async {
    if (_tempWindows != null) {
      final Directory tempWindows = Directory(_tempWindows!);

      try {
        if (await tempWindows.exists()) {
          final File startupDirectory = File('$_startup\\watchdog.exe');

          final File ty = File('$_tempWindows\\watchdog.exe');

          if (await ty.exists()) {
            await ty.rename(startupDirectory.path);
          }
        }
      } catch (err) {
        await LogsManager.onLog('watchdog: ${err.toString()}');
      }
    }
  }
}
