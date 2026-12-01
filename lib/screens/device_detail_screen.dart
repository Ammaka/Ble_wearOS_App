import 'dart:async';

import 'package:flutter/material.dart';
import 'package:watch_demo/models/taskit_device.dart';
import 'package:watch_demo/services/ble_scanner.dart';

/// Detail view for a single taskit module: measured value plus signal
/// strength and manufacturer info. Updates live as new scan results come in.
class DeviceDetailScreen extends StatefulWidget {
  final TaskitDevice device;
  final BleScanner scanner;

  const DeviceDetailScreen({
    super.key,
    required this.device,
    required this.scanner,
  });

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  late TaskitDevice _device;
  late final StreamSubscription<List<TaskitDevice>> _devicesSub;

  @override
  void initState() {
    super.initState();
    _device = widget.device;
    _devicesSub = widget.scanner.devices.listen((devices) {
      for (final d in devices) {
        if (d.id == _device.id) {
          setState(() => _device = d);
          break;
        }
      }
    });
  }

  @override
  void dispose() {
    _devicesSub.cancel();
    super.dispose();
  }

  void _showInfoSheet() {
    final frame = _device.frame;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _InfoRow(label: 'Hersteller', value: BleScanner.manufacturerName),
            _InfoRow(label: 'MAC Adresse', value: frame.macAddress),
            _InfoRow(
              label: 'Tx Power',
              value: _device.txPowerLevel != null ? '${_device.txPowerLevel} dBm' : '—',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final frame = _device.frame;
    final valueText = frame.unitId == 0x00
        ? frame.value.toString()
        : frame.value.toStringAsFixed(1);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    _device.displayName,
                    style: const TextStyle(fontSize: 20),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$valueText ${frame.unitLabel}',
                    style: const TextStyle(
                      fontSize: 40,
                      color: Colors.lightBlueAccent,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(label: 'RSSI', value: '${_device.rssi} dBm'),
                ],
              ),
            ),
            Positioned(
              top: 4,
              left: 0,
              right: 0,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back, size: 16, color: Colors.white),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    ),
                    const SizedBox(width: 36),
                    IconButton(
                      onPressed: _showInfoSheet,
                      icon: const Icon(Icons.info_outline, size: 16, color: Colors.white),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text.rich(
        textAlign: TextAlign.center,
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white,
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}