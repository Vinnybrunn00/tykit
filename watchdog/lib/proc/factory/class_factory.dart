class ProcTyFactory {
  final int procId;
  final String procName;
  final String? procDesc;
  final double procCpu;
  final double procMemory;

  const ProcTyFactory({
    required this.procId,
    required this.procName,
    required this.procDesc,
    required this.procCpu,
    required this.procMemory,
  });

  factory ProcTyFactory.fromMap(Map<String, dynamic> process) {
    return ProcTyFactory(
      procId: _procId(process['Pid']),
      procName: _pName(process['ProcessName']),
      procDesc: _pDesc(process['Description']),
      procCpu: _pCPU(process['CpuPercent'].toString()),
      procMemory: _pMemory(process['MemoryMB'].toString()),
    );
  }

  static int _procId(int pId) {
    return pId;
  }

  static String _pName(String pName) {
    return pName.toString().toLowerCase();
  }

  static String? _pDesc(String? desc) {
    return desc;
  }

  static double _pMemory(String memory) {
    return double.parse(memory);
  }

  static double _pCPU(String cpu) {
    return double.parse(cpu);
  }
}
