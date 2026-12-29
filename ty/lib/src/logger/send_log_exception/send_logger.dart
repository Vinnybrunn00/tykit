import 'dart:async';
import 'dart:io';

import 'package:ty/src/enviroment/enviroments.dart';
import 'package:ty/src/sender/file_uploader.dart';

class SendLogger {
  static Future<void> send() async {
    final String? tempWindows = Enviroments.getTempWindows;

    if (tempWindows != null) {
      final File logFile = File('$tempWindows\\ty_23.log');

      if (await logFile.exists()) {
        await FileUpload.upload(path: logFile.path, endpoint: 'upload-log');
      }
    }
  }
}
