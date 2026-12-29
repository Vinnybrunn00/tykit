import 'dart:io';

String? _getUserDataWindowsPath() {
  return Platform.environment['USERPROFILE'];
}

const String _notifierAppId =
    r'{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe';

const String _toastScript = r'''
$ErrorActionPreference = 'Stop'
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType = WindowsRuntime] | Out-Null

$doc = New-Object System.Xml.XmlDocument
$doc.LoadXml('<toast><visual><binding template="ToastGeneric"><text/><text/></binding></visual></toast>')
$texts = $doc.GetElementsByTagName('text')
$texts[0].AppendChild($doc.CreateTextNode($env:RUTTY_TOAST_TITLE)) | Out-Null
$texts[1].AppendChild($doc.CreateTextNode($env:RUTTY_TOAST_MESSAGE)) | Out-Null

$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
$xml.LoadXml($doc.OuterXml)
$toast = [Windows.UI.Notifications.ToastNotification]::new($xml)
$toast.ExpirationTime = [DateTimeOffset]::Now.AddMinutes(5)
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($env:RUTTY_TOAST_APPID).Show($toast)
''';

Future<void> showNotificationWindow({
  required String title,
  required String message,
}) async {
  // NÃO usar ProcessStartMode.detached: nesse modo o powershell.exe é
  // iniciado mas morre antes de executar o script, então o toast nunca
  // aparece. Process.run (modo normal) aguarda o término e captura a saída.
  final ProcessResult result = await Process.run(
    'powershell.exe',
    [
      '-NoProfile',
      '-NonInteractive',
      '-WindowStyle',
      'Hidden',
      '-ExecutionPolicy',
      'Bypass',
      '-Command',
      _toastScript,
    ],
    environment: {
      'RUTTY_TOAST_TITLE': title,
      'RUTTY_TOAST_MESSAGE': message,
      'RUTTY_TOAST_APPID': _notifierAppId,
    },
  );

  if (result.exitCode != 0) {
    if (_getUserDataWindowsPath() != null) {
      await File('${_getUserDataWindowsPath()}\\ty_notif_error.log')
          .writeAsString(
            '[${DateTime.now()}] exit=${result.exitCode} ${result.stderr}\n',
            mode: FileMode.append,
          );
    }
  }
}
