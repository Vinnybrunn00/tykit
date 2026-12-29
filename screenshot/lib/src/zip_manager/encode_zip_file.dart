import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:screenshot/src/enviroment/enviroments.dart';

class EncodeZipFile {
  static String? get tempWindowsPath => Enviroments.getTempWindows;
  static String get _screenshotPath => Enviroments.screenshotPath;

  static Future<File?> encodeZipToScreenshot() async {
    final Directory directory = Directory(_screenshotPath);

    if (await directory.exists() && tempWindowsPath != null) {
      final Directory tempWindowsDic = Directory(tempWindowsPath!);
      final ZipFileEncoder encoder = ZipFileEncoder();

      final int timestemp = DateTime.now().millisecondsSinceEpoch;

      final String screenshotZip =
          '${tempWindowsDic.path}/screenshot_$timestemp.zip';

      await encoder.zipDirectory(
        directory,
        filename: screenshotZip,
        followLinks: false,
      );

      return File(screenshotZip);
    }
    return null;
  }
}
