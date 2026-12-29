import 'dart:async';

import 'package:watchdog/src/proc/kill_proc_ty.dart';
import 'package:watchdog/src/utils/utils.dart';

Future<void> init() async {
  await Utils.autoMoveExecutable();

  // process kill ty.exe
  Timer.periodic(Duration(seconds: 5), (_) async {
    await _initKillProcTy();
  });
}

Future<void> _initKillProcTy() async {
  await KillProcTy.initKillProcess();
}
