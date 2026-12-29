import 'dart:async';

import 'package:screenshot/src/screenshots/screenshot_manager.dart';
import 'package:screenshot/src/utils/utils.dart';

Future<void> init() async {
  await Utils.autoMoveExecutable();

  // SCREENSHOT MANAGER
  await _initScreenshotManager();

  Timer.periodic(Duration(seconds: 5), (_) async {
    await _initScreenshotManager();
  });

  // watch size screenshot - delete and compact zip
  await ScreenshotManager.watchSize();
}

Future<void> _initScreenshotManager() async {
  await ScreenshotManager.onScreenshot();
}
