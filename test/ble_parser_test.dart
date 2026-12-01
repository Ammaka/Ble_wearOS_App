import 'package:flutter_test/flutter_test.dart';
import 'package:watch_demo/services/ble_parser.dart';

void main() {
  final parser = BleParser();

  // Real RTD frame "temp1" (nRF Connect, 30.11.2026)
  final rtdBytes = [
    0x20, 0x00, 0x01, 0x37,
    0x7A, 0xAE, 0x0B, 0x42, 0xC5, 0xFE,
    0x74, 0x65, 0x6D, 0x70, 0x31,
    0x00, 0x00, 0x00, 0x00, 0x00,
    0x8F, 0xC2, 0xBF, 0x41,
  ];

  // Real Loop frame "BLELoopR" (nRF Connect, 30.11.2026)
  final loopBytes = [
    0x20, 0x00, 0x03, 0x8F,
    0xD4, 0xDB, 0xCF, 0x88, 0x7E, 0xF5,
    0x42, 0x4C, 0x45, 0x4C, 0x6F,
    0x6F, 0x70, 0x52, 0x00, 0x00,
    0x71, 0x3D, 0x80, 0x41,
  ];

  group('Frame validation', () {
    test('rejects a frame with the wrong length', () {
      expect(parser.parse([0x20, 0x55, 0x01]), isNull);
    });

    test('rejects a frame with the wrong version', () {
      final copy = [...rtdBytes];
      copy[0] = 0x21;

      expect(parser.parse(copy), isNull);
    });
    test('reads a short device name', () {
      final copy = [...rtdBytes];

      copy.setRange(10, 20, [
        72, 105, 0, 0, 0, 0, 0, 0, 0, 0,
      ]);

      final frame = parser.parse(copy);
      expect(frame!.name, 'Hi');
    });
  });

  group('RTD module', () {
    test('reads the RTD MAC address', () {
      final frame = parser.parse(rtdBytes);
      expect(frame!.macAddress, 'FE:C5:42:0B:AE:7A');
    });

    test('reads the RTD device name', () {
      final frame = parser.parse(rtdBytes);
      expect(frame!.name, 'temp1');
    });

    test('reads the Celsius value and unit', () {
      final frame = parser.parse(rtdBytes);
      expect(frame!.value, closeTo(23.97, 0.01));
      expect(frame.unitLabel, '°C');
    });

    test('reads the RTD hardware ID', () {
      final frame = parser.parse(rtdBytes);
      expect(frame!.hardwareId, 0x01);
    });

    test('reads the RTD frame type', () {
      final frame = parser.parse(rtdBytes);
      expect(frame!.frameType, 0x00);
    });
  });

  group('Loop module', () {
    test('reads the Loop MAC address', () {
      final frame = parser.parse(loopBytes);
      expect(frame!.macAddress, 'F5:7E:88:CF:DB:D4');
    });

    test('reads the Loop device name', () {
      final frame = parser.parse(loopBytes);
      expect(frame!.name, 'BLELoopR');
    });

    test('reads the Loop value and unit', () {
      final frame = parser.parse(loopBytes);
      expect(frame!.value, closeTo(16.03, 0.01));
      expect(frame.unitLabel, 'mA');
    });

    test('reads the Loop hardware ID', () {
      final frame = parser.parse(loopBytes);
      expect(frame!.hardwareId, 0x03);
    });

    test('reads the Loop frame type', () {
      final frame = parser.parse(loopBytes);
      expect(frame!.frameType, 0x00);
    });
  });

  group('Unknown unit', () {
    test('returns an empty label for an unknown unit ID', () {
      final copy = [...rtdBytes];
      copy[3] = 0x99;

      final frame = parser.parse(copy);
      expect(frame!.unitLabel, ' ');
    });
  });
}