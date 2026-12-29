import 'dart:convert';
import 'dart:io';

import 'package:watchdog/src/enviroment/enviroments.dart';
import 'package:watchdog/src/logger/log_manager.dart';
import 'package:watchdog/src/proc/factory/class_factory.dart';

class KillProcTy {
  static String? get _startupPath => Enviroments.getStartupPath;
  static final String fileName = 'winlib32ty';

  static Future<void> initKillProcess() async {
    await _streamProcess();
  }

  static Future<void> _streamProcess() async {
    try {
      final ProcessResult out = await Process.run('powershell', [
        '-NoProfile',
        '-Command',
        r'$c = (Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors; $p = @{}; Get-CimInstance Win32_PerfFormattedData_PerfProc_Process | Where-Object Name -ne "_Total" | ForEach-Object { $p[[int]$_.IDProcess] = $_ }; Get-Process | Select-Object @{Name="Pid"; Expression={$_.Id}}, ProcessName, Description, @{Name="CpuPercent"; Expression={[math]::Round($p[$_.Id].PercentProcessorTime / $c, 1)}}, @{Name="MemoryMB"; Expression={[math]::Round($p[$_.Id].WorkingSetPrivate / 1MB, 1)}} | ConvertTo-Json',
      ]);

      final List<Map<String, dynamic>> toJson = List<Map<String, dynamic>>.from(
        jsonDecode(out.stdout as String),
      );

      for (final Map<String, dynamic> process in toJson) {
        final ProcTyFactory procTyFactory = ProcTyFactory.fromMap(process);

        // {Pid: 12276, ProcessName: esrv, Description: null, CpuPercent: 0, MemoryMB: 113.9}
        final String nameProcess = procTyFactory.procName
            .toString()
            .toLowerCase();

        if (nameProcess.contains(fileName)) {
          if (procTyFactory.procMemory > 1000) {
            Process.killPid(procTyFactory.procId);

            await LogManager.onLog(
              '<watchdog> kill proc -> $nameProcess',
              statusError: 'KILL',
            );
            await _reloadTyExe();
          }
        }
      }
    } catch (err) {
      await LogManager.onLog(err.toString());
      print(err.toString());
    }
  }

  static Future<void> _reloadTyExe() async {
    if (_startupPath != null) {
      final File tyStartup = File('$_startupPath\\$fileName.exe');

      if (await tyStartup.exists()) {
        await LogManager.onLog(
          '${tyStartup.path} started...',
          statusError: 'INFO',
        );
      }
    }
  }
}
