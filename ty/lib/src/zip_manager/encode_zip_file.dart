import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:ty/src/enviroment/enviroments.dart';
import 'package:ty/src/logger/log_manager.dart';

class EncodeZipFile {
  static String? get tempWindowsPath => Enviroments.getTempWindows;
  static String get _temp => Enviroments.createTemp;

  static Future<void> encodeZipToTemp() async {
    final Directory temp = Directory(_temp);
    try {
      if (await temp.exists() && tempWindowsPath != null) {
        final Directory tempWindowsDic = Directory(tempWindowsPath!);
        final ZipFileEncoder encoder = ZipFileEncoder();

        final String tempZip = '${tempWindowsDic.path}/temp.zip';
        await encoder.zipDirectory(temp, filename: tempZip, followLinks: false);
        await LogManager.onLog('<Zip> zip folder -> /TEMP', statusError: 'ZIP');
      }
    } catch (err) {
      await LogManager.onLog(err.toString());
    }
  }
}
