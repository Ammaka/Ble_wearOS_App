import 'package:watch_demo/models/taskit_ble_frame.dart';

///A taskit device found during the scan: the parsed frame plus data from the ScanResult (RSSI, scan response).
class TaskitDevice {
  final String id;
  final TaskitBleFrame frame;
  final int rssi;
  final String advName;
  final int? txPowerLevel;

  const TaskitDevice({
    required this.id,
    required this.frame,
    required this.rssi,
    required this.advName,
    required this.txPowerLevel,
  });

  String get displayName{
    if (advName.isEmpty) {
      return frame.name;
    }
    return advName;
  }
}