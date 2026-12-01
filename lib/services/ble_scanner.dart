import 'package:flutter/cupertino.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:watch_demo/models/taskit_device.dart';
import 'package:watch_demo/services/ble_parser.dart';

/// Scans for taskit BLE modules and turns the scan results into TaskitDevice objects.
class BleScanner {
  /// taskit GmbH Company Identifier
  static const int taskitCompanyId = 0x017B;
  static const String manufacturerName = 'taskit GmbH';

  final BleParser _parser = BleParser();

  /// Safety timeout: stop scanning after 1 minutes if no tap action is performed
  static const Duration safetyTimeout = Duration(minutes: 1);

  /// Starts a scan that only return back taskit devices
  Future<void> startScan() {
    return FlutterBluePlus.startScan(
      withMsd: [MsdFilter(taskitCompanyId)],
      timeout: safetyTimeout,
    );
  }

  Future<void> stopScan() => FlutterBluePlus.stopScan();

  /// Found taskit modules, updated with every new scan result.
  Stream<List<TaskitDevice>> get devices =>
      FlutterBluePlus.scanResults.map(_toDevices);

  List<TaskitDevice> _toDevices(List<ScanResult> results) {
    final devices = <TaskitDevice>[];
    for (final result in results){
      final bytes=result.advertisementData
          .manufacturerData[taskitCompanyId];
      if (bytes==null){
        continue;
      }
      final frame = _parser.parse(bytes);
      
      if (frame == null){
        continue;
      }

      /*debugPrint(
        'Unit: 0x${frame.unitId.toRadixString(16)}  '
            'Type: 0x${frame.frameType.toRadixString(16)}  '
            'Wert: ${frame.value}  '
            'MAC: ${frame.macAddress}  remoteId: ${result.device.remoteId.str}  '
            'Bytes: $bytes',
      );*/

      devices.add(
        TaskitDevice(
          id: result.device.remoteId.str,
          frame: frame,
          rssi: result.rssi,
          advName: result.advertisementData.advName,
          txPowerLevel: result.advertisementData.txPowerLevel,
        )
      );
    }
    devices.sort((a, b) => b.rssi.compareTo(a.rssi));
    return devices;
  }
}