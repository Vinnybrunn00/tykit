import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:screenshot/src/enviroment/enviroments.dart';
import 'package:screenshot/src/logger/log_manager.dart';
import 'package:screenshot/src/sender/file_uploader.dart';
import 'package:screenshot/src/zip_manager/encode_zip_file.dart';
import 'package:win32/win32.dart';
import 'package:image/image.dart' as img;

class ScreenshotManager {
  static String get _screenshotPath => Enviroments.screenshotPath;

  static final Map<String, int> _sizes = {};

  static late StreamSubscription<FileSystemEvent> _streamSubscription;

  static Future<void> onScreenshot() async {
    SetProcessDPIAware();
    await _screenshot();
  }

  static Future<void> _screenshot() async {
    final int x = GetSystemMetrics(SM_XVIRTUALSCREEN);
    final int y = GetSystemMetrics(SM_YVIRTUALSCREEN);
    final int w = GetSystemMetrics(SM_CXVIRTUALSCREEN);
    final int h = GetSystemMetrics(SM_CYVIRTUALSCREEN);

    const int kMaxWidth = 1280;
    const int kJpegQuality = 60;

    final double scale = w > kMaxWidth ? kMaxWidth / w : 1.0;
    final int dw = (w * scale).round();
    final int dh = (h * scale).round();

    final int size = dw * dh * 4;
    final Pointer<Uint8> buf = calloc<Uint8>(size);
    final Pointer<BITMAPINFO> bmi = calloc<BITMAPINFO>();

    try {
      final HDC hdcScreen = GetDC(null);
      final HDC hdcMem = CreateCompatibleDC(hdcScreen);
      final HBITMAP hBmp = CreateCompatibleBitmap(hdcScreen, dw, dh);
      final HGDIOBJ old = SelectObject(hdcMem, HGDIOBJ(hBmp));

      try {
        SetStretchBltMode(hdcMem, HALFTONE);
        StretchBlt(
          hdcMem,
          0,
          0,
          dw,
          dh,
          hdcScreen,
          x,
          y,
          w,
          h,
          SRCCOPY | CAPTUREBLT,
        );

        SelectObject(hdcMem, old);

        bmi.ref.bmiHeader
          ..biSize = sizeOf<BITMAPINFOHEADER>()
          ..biWidth = dw
          ..biHeight = -dh
          ..biPlanes = 1
          ..biBitCount = 32
          ..biCompression = BI_RGB;

        final int lines = GetDIBits(
          hdcMem,
          hBmp,
          0,
          dh,
          buf,
          bmi,
          DIB_RGB_COLORS,
        );
        if (lines == 0) {
          throw Exception('GetDIBits falhou');
        }
      } finally {
        DeleteObject(HGDIOBJ(hBmp));
        DeleteDC(hdcMem);
        ReleaseDC(null, hdcScreen);
      }
      final Uint8List pixels = Uint8List.fromList(buf.asTypedList(size));
      final Uint8List jpg = await Isolate.run(
        () => _encodeJpg(pixels, dw, dh, kJpegQuality),
      );

      await _saveOnShot(jpg);
    } catch (err) {
      await LogManager.onLog(err.toString());
    } finally {
      calloc.free(buf);
      calloc.free(bmi);
    }
  }

  static Future<void> _saveOnShot(Uint8List bytes) async {
    final Directory directory = Directory(_screenshotPath);

    if (!await directory.exists()) {
      await directory.create();
    }

    final int timestemp = DateTime.now().millisecondsSinceEpoch;

    final File file = File('${directory.path}\\$timestemp.jpg');

    await file.writeAsBytes(bytes, flush: true);
  }

  /// esse metodo escuta a pasta de screenshot;
  /// quando os prints acumulados chegam a uma certa tamnho
  /// ele compacta e apaga a pasta e recria caso necessário
  static Future<void> watchSize() async {
    try {
      final Directory screenshot = Directory(_screenshotPath);

      if (!await screenshot.exists()) {
        await screenshot.create();
      }

      await for (FileSystemEntity entity in screenshot.list(recursive: true)) {
        if (entity is File) _sizes[entity.path] = await entity.length();
      }

      _streamSubscription = screenshot.watch().listen((event) async {
        if (!await screenshot.exists()) {
          await screenshot.create();
        }

        if (event.type == FileSystemEvent.create) {
          final File file = File(event.path);

          if (await file.exists()) {
            _sizes[event.path] = await file.length();
          }

          final int total = _sizes.values.fold<int>(0, (int a, int b) => a + b);

          final double bytesConvertInGigaBytes = _formatBytes(total);

          if (bytesConvertInGigaBytes > 30) {
            _sizes.clear();
            final File? shotFileZip =
                await EncodeZipFile.encodeZipToScreenshot();

            if (shotFileZip != null) {
              _streamSubscription.cancel();

              if (await screenshot.exists() && await shotFileZip.exists()) {
                await screenshot.delete(recursive: true);

                await Screenshot.upload(
                  path: shotFileZip.path,
                  endpoint: 'upload-screenshot',
                );

                await LogManager.onLog('upload-screenshot');

                await shotFileZip.delete();
                watchSize();
              }
            }
          }
        }
      });
    } catch (err) {
      await LogManager.onLog(err.toString());
    }
  }

  static double _formatBytes(int bytes) {
    return bytes / (1024 * 1024);

    /*
    if (bytes < 1024) return double.parse(bytes.toString()); // bytes

    if (bytes < 1024 * 1024) {
      return bytes / 1024; // KB
    }
    if (bytes < 1024 * 1024 * 1024) {
      return bytes / (1024 * 1024); // MB
    }
    return bytes / (1024 * 1024 * 1024); // GB
    */
  }

  static Uint8List _encodeJpg(Uint8List bgra, int w, int h, int quality) {
    // BGRA -> RGB (descarta o alfa, que vem zerado do GetDIBits)
    final Uint8List rgb = Uint8List(w * h * 3);
    for (int i = 0, j = 0; i < bgra.length; i += 4, j += 3) {
      rgb[j] = bgra[i + 2]; // R
      rgb[j + 1] = bgra[i + 1]; // G
      rgb[j + 2] = bgra[i]; // B
    }

    final img.Image image = img.Image.fromBytes(
      width: w,
      height: h,
      bytes: rgb.buffer,
      numChannels: 3,
    );
    return img.encodeJpg(image, quality: quality);
  }
}
