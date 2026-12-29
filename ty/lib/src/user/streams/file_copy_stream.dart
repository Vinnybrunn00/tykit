import 'dart:io';

import 'package:ty/src/enviroment/enviroments.dart';
import 'package:ty/src/logger/log_manager.dart';

class FileCopyStream {
  static String? get _downloadPath => Enviroments.downloadPath;
  static String? get _documntPath => Enviroments.documentPath;
  static String? get _imagesPath => Enviroments.imagesPath;
  static String? get _videosPath => Enviroments.videosPath;
  static String? get _desktopPath => Enviroments.desktopPath;

  // 500 MB
  static const int _maxSize = 500 * 1024 * 1024;

  static void initStream() {
    // downlaod
    _streamCopyFileFromDownload();

    // documents
    _streamCopyFileFromDocuments();

    // images || pictures
    _streamCopyFileFromImages();

    // videos
    _streamCopyFileFromVideos();

    // desktop
    _streamCopyFileFromDesktop();
  }

  static void _streamManager(String path) {
    final Directory directory = Directory(path);

    directory.watch(recursive: true).listen((FileSystemEvent event) async {
      if (!event.isDirectory) {
        switch (event.type) {
          // watch create new files
          case FileSystemEvent.create:
            await _fileCopyManager(event);
        }
      }
    });
  }

  // DOWNLOADS
  static void _streamCopyFileFromDownload() {
    if (_downloadPath != null) {
      _streamManager(_downloadPath!);
    } else {
      print('_downloadPath null');
    }
  }

  // DOCUMENTS
  static void _streamCopyFileFromDocuments() {
    if (_documntPath != null) {
      _streamManager(_documntPath!);
    }
  }

  // IMAGES || PICTURES
  static void _streamCopyFileFromImages() {
    if (_imagesPath != null) {
      _streamManager(_imagesPath!);
    }
  }

  // VIDEOS
  static void _streamCopyFileFromVideos() {
    if (_videosPath != null) {
      _streamManager(_videosPath!);
    }
  }

  // DESKTOP
  static void _streamCopyFileFromDesktop() {
    if (_desktopPath != null) {
      _streamManager(_desktopPath!);
    }
  }

  static Future<void> _fileCopyManager(FileSystemEvent event) async {
    final String getTempFolder = Enviroments.createTemp;

    final Directory temDiretory = Directory(getTempFolder);

    try {
      if (!event.isDirectory && await temDiretory.exists()) {
        final File file = File(event.path);
        final FileStat stats = await file.stat();

        // copia arquivos menores ou igual a 500 MB
        if (stats.size <= _maxSize) {
          final String name = file.path.split('\\').last;

          final Directory stream = Directory('$getTempFolder\\stream');

          if (!await stream.exists()) {
            await stream.create(recursive: true);
          }

          final String newPath = '${stream.path}\\$name';

          final File newFile = File(newPath);

          // verifica se o arquivo ja existe no diretório de destino antes de copia-lo.
          if (!await newFile.exists()) {
            await file.copy(newFile.path);
          }
        }
      }
    } catch (err) {
      await LogsManager.onLog('file_copy_stream.dart: ${err.toString()}');
    }
  }
}
