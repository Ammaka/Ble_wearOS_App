import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:watch_demo/models/taskit_device.dart';
import 'package:watch_demo/screens/device_detail_screen.dart';
import 'package:watch_demo/services/ble_scanner.dart';
import 'package:watch_demo/widgets/device_tile.dart';
import 'package:watch_demo/services/proximity_detector.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _scanner = BleScanner();
  final _proximityDetector = ProximityDetector();

  bool _isAutoMode = false;
  bool _isDetailOpen = false;

  final Set<String> _blockedDeviceIds = {};

  List<TaskitDevice> _devices = [];
  bool _isScanning = false;
  String? _error;

  late final StreamSubscription<List<TaskitDevice>> _devicesSub;
  late final StreamSubscription<bool> _scanningSub;

  @override
  void initState() {
    super.initState();

    // Receive filtered, parsed and sorted devices.
    _devicesSub = _scanner.devices.listen((devices) {
      if (!mounted) return;

      setState(() => _devices = devices);

      _checkProximity(devices);
    });

    _scanningSub = FlutterBluePlus.isScanning.listen((scanning) {
      if (!mounted) return;

      setState(() => _isScanning = scanning);
    });

    _startScan();
  }

  Future<void> _startScan() async {
    setState(() => _error = null);

    try {
      final state = await FlutterBluePlus.adapterState
          .where((s) => s != BluetoothAdapterState.unknown)
          .first
          .timeout(const Duration(seconds: 3));

      if (!mounted) return;

      if (state != BluetoothAdapterState.on) {
        setState(() => _error = 'Bluetooth ist aus');
        return;
      }

      _blockedDeviceIds.clear();

      await _scanner.startScan();
    } on TimeoutException {
      if (!mounted) return;

      setState(() => _error = 'Bluetooth-Status unbekannt');
    } catch (e) {
      if (!mounted) return;

      setState(() => _error = e.toString());
    }
  }

  Future<void> _toggleScan() {
    return _isScanning ? _scanner.stopScan() : _startScan();
  }

  // Opens the detail screen manually or automatically.
  Future<void> _openDetail(
      TaskitDevice device, {
        bool autoOpened = false,
      }) async {
    if (_isDetailOpen || !mounted) {
      return;
    }

    _isDetailOpen = true;

    if (autoOpened) {
      _blockedDeviceIds.add(device.id);
    }

    try {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DeviceDetailScreen(
            device: device,
            scanner: _scanner,
            autoOpened: autoOpened,
          ),
        ),
      );
    } finally {
      _isDetailOpen = false;
    }
  }

  // Checks the RSSI values in automatic mode.
  void _checkProximity(List<TaskitDevice> devices) {
    if (!_isAutoMode || !_isScanning || !mounted) {
      return;
    }

    // Allow previously opened devices to open again
    // once they have moved outside the near range.
    for (final device in devices) {
      if (_proximityDetector.isFar(device.rssi)) {
        _blockedDeviceIds.remove(device.id);
      }
    }

    // Prevent multiple detail screens from opening.
    if (_isDetailOpen) {
      return;
    }

    // Open the first eligible nearby module.
    for (final device in devices) {
      if (_proximityDetector.isNear(device.rssi) &&
          !_blockedDeviceIds.contains(device.id)) {
        _openDetail(device, autoOpened: true);
        break;
      }
    }
  }

  @override
  void dispose() {
    _devicesSub.cancel();
    _scanningSub.cancel();
    _scanner.stopScan();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
        child: Column(
          children: [
            // Auto / Manual mode switch
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isAutoMode ? 'Auto' : 'Manuell',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
                SizedBox(
                  height: 30,
                  width: 45,
                  child: Transform.scale(
                    scale: 0.7,
                    child: Switch(
                      value: _isAutoMode,
                      activeColor: Colors.lightBlueAccent,
                      inactiveThumbColor: Colors.lightBlueAccent,
                      onChanged: (value) {
                        setState(() {
                          _isAutoMode = value;
                          _blockedDeviceIds.clear();
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),

            // Number of discovered modules
            Text(
              '${_devices.length} Module',
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),

            // Bluetooth error message
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.red,
                ),
                textAlign: TextAlign.center,
              ),

            // List of discovered modules
            Expanded(
              child: ListView.builder(
                itemCount: _devices.length,
                itemBuilder: (context, i) => DeviceTile(
                  device: _devices[i],
                  onTap: _isAutoMode
                      ? null
                      : () => _openDetail(_devices[i]),
                ),
              ),
            ),

            const SizedBox(height: 4),

            // Start / Stop scan button
            ElevatedButton.icon(
              onPressed: _toggleScan,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade700,
                foregroundColor: Colors.lightBlue.shade700,
              ),
              icon: Icon(
                _isScanning ? Icons.stop : Icons.search,
                size: 16,
              ),
              label: Text(
                _isScanning ? 'Stop' : 'Scan',
                style: const TextStyle(fontSize: 12),
              ),
            ),

            const SizedBox(height: 2),

            // Current scan status
            Text(
              _isScanning ? 'Scanning...' : 'Scanning stopped',
              style: const TextStyle(
                fontSize: 9,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}