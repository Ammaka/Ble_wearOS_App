import 'dart:typed_data';

import '../models/taskit_ble_frame.dart';

/// Converts raw data bytes sent from the sensor
/// into a TaskitBleFrame object.
class BleParser {
  static const int frameLength = 24;
  static const int expectedFrameVersion = 0x20;
  static const Endian dataEndian = Endian.little;
  static const int hardwareRtd = 0x01;
  static const int hardwareLoop = 0x03;

  /// Returns a TaskitBleFrame or null if the bytes
  /// are not a valid frame.
  TaskitBleFrame? parse(List<int> bytes) {
    // Frame validation
    if (bytes.length != frameLength ||
        bytes[0] != expectedFrameVersion) {
      return null;
    }

    // Header extraction
    // Both specifications list the unit ID and frame type
    // the other way round compared to the actual BLE frames.
    // Tested on 30.11.2026.
    final frameVersion = bytes[0];
    final frameType = bytes[1];
    final hardwareId = bytes[2];
    final unitId = bytes[3];

    // MAC address conversion
    final macAddressBytes = bytes.sublist(4, 10);

    final hexParts = macAddressBytes
        .reversed
        .map((b) =>
        b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .toList();

    final macAddress = hexParts.join(':');

    // Name bytes conversion
    final nameBytes = bytes.sublist(10, 20);
    final nameParts = nameBytes.where((b) => b != 0).toList();
    final name = String.fromCharCodes(nameParts);

    // Decode the measured value depending on the Unit ID
    final data = ByteData.sublistView(
      Uint8List.fromList(bytes), 20, 24,
    );

    num value;
    if (unitId == 0x00) {
      value = data.getUint32(0, dataEndian);
    } else {
      value = data.getFloat32(0, dataEndian);
    }

    return TaskitBleFrame(
      frameVersion: frameVersion,
      unitId: unitId,
      hardwareId: hardwareId,
      frameType: frameType,
      macAddress: macAddress,
      name: name,
      value: value,
    );
  }
}