import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:watch_demo/models/taskit_device.dart';
import 'package:watch_demo/screens/device_detail_screen.dart';
import 'package:watch_demo/services/ble_scanner.dart';
import 'package:watch_demo/widgets/device_tile.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  final _scanner = BleScanner();

  List<TaskitDevice> _devices = [];
  bool _isScanning = false;
  String? _error;

  late final StreamSubscription<List<TaskitDevice>> _devicesSub;
  late final StreamSubscription<bool> _scanningSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Already filtered, parsed and sorted by BleScanner
    _devicesSub = _scanner.devices.listen((devices) {
      setState(() => _devices = devices);
    });

    _scanningSub = FlutterBluePlus.isScanning.listen((scanning) {
      setState(() => _isScanning = scanning);
    });

    _startScan();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startScan();
    } else if (state == AppLifecycleState.paused) {
      _scanner.stopScan();
    }
  }

  Future<void> _startScan() async {
    setState(() => _error = null);
    try {
      final state = await FlutterBluePlus.adapterState
          .where((s) => s != BluetoothAdapterState.unknown)
          .first
          .timeout(const Duration(seconds: 3));

      if (state != BluetoothAdapterState.on) {
        setState(() => _error = 'Bluetooth ist aus ($state)');
        return;
      }

      await _scanner.startScan();
    } on TimeoutException {
      setState(() => _error = 'Bluetooth-Status unbekannt');
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Future<void> _toggleScan() {
    return _isScanning ? _scanner.stopScan() : _startScan();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scanner.stopScan();
    _devicesSub.cancel();
    _scanningSub.cancel();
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
            Text(
              '${_devices.length} Module',
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(fontSize: 10, color: Colors.red),
                textAlign: TextAlign.center,
              ),
            Expanded(
              child: ListView.builder(
                itemCount: _devices.length,
                itemBuilder: (context, i) => DeviceTile(
                  device: _devices[i],
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DeviceDetailScreen(device: _devices[i], scanner: _scanner),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            ElevatedButton.icon(
              onPressed: _toggleScan,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade700,
                foregroundColor: Colors.lightBlue.shade700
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
            Text(
              _isScanning ? 'Scanning...' : 'Scanning stopped',
              style: const TextStyle(fontSize: 9, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}