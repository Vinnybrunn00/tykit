import 'dart:io';

import 'package:screenshot/src/enviroment/enviroments.dart';

class LogManager {
  static Future<void> onLog(
    String message, {
    String? statusError = 'ERROR',
  }) async {
    final String? tempWindows = Enviroments.getTempWindows;

    if (tempWindows != null) {
      final File logFile = File('$tempWindows\\ty_23.log');

      if (!await logFile.exists()) {
        final String initialMsg = _createInitialMsgErrorLog();
        await logFile.writeAsString(initialMsg);
      }

      final String formatLog = _formatLog(
        statusError: statusError,
        messageError: message,
      );

      await logFile.writeAsString(formatLog, mode: .append);
    }
  }

  static String _createInitialMsgErrorLog() {
    final DateTime now = DateTime.now();
    String log = '${Enviroments.getTempWindows}\\ty_23.log';

    return '''
Logging started at $now
file \t\t\t : $log
system \t\t\t : ${Platform.operatingSystemVersion}
product \t\t : ${Platform.version}
computer \t\t : ${Platform.localHostname}
${Enviroments.username != null ? 'User \t\t\t : ${Enviroments.username}' : ''}
------------------------------------------------------------------------------------
''';
  }

  static String _formatLog({
    String? statusError = 'ERROR',
    required String messageError,
  }) {
    final DateTime now = DateTime.now();
    return '[$now] [$statusError] - $messageError\n';
  }
}
