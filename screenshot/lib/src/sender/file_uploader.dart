import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/http.dart';

import 'package:screenshot/src/logger/log_manager.dart';

class Screenshot {
  static final String _ngrokUrl =
      'https://elke-irrationalistic-trang.ngrok-free.dev';

  static Future<void> upload({
    required String path,
    required String endpoint,
  }) async {
    final String baseUrl = _determineEndpoint(endpoint: endpoint);

    final File file = File(path);

    if (await file.exists()) {
      try {
        final Response response = await _resolveFile(file: file, url: baseUrl);

        if (response.statusCode < 200 || response.statusCode >= 300) {
          await LogManager.onLog(
            'Upload falhou (${response.statusCode}): ${response.body}',
          );
        } else {
          await LogManager.onLog('<screenshot> - send', statusError: 'SEND');
        }
      } catch (err) {
        await LogManager.onLog(err.toString());
      }
    }
  }

  static String _determineEndpoint({required String endpoint}) {
    return '$_ngrokUrl/$endpoint';
  }

  static Future<Response> _resolveFile({
    required File file,
    required String url,
  }) async {
    final List<int> bytes = await file.readAsBytes();

    final String filename = file.uri.pathSegments.last;

    final Uri uri = Uri.parse(url);

    final http.MultipartFile multipartFile = http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: filename,
    );

    final http.MultipartRequest request = http.MultipartRequest('POST', uri)
      ..headers['ngrok-skip-browser-warning'] = 'true'
      ..files.add(multipartFile);

    final http.StreamedResponse streamed = await request.send();
    final http.Response response = await http.Response.fromStream(streamed);

    return response;
  }
}
