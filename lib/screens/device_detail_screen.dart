import 'dart:async';

import 'package:flutter/material.dart';
import 'package:watch_demo/models/taskit_device.dart';
import 'package:watch_demo/services/ble_scanner.dart';
import 'package:watch_demo/services/proximity_detector.dart';

/// Detail view for a single taskit module.
/// Updates live as new scan results come in.
class DeviceDetailScreen extends StatefulWidget {
  final TaskitDevice device;
  final BleScanner scanner;
  final bool autoOpened;

  const DeviceDetailScreen({
    super.key,
    required this.device,
    required this.scanner,
    this.autoOpened = false,
  });

  @override
  State<DeviceDetailScreen> createState() =>
      _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  late TaskitDevice _device;
  late final StreamSubscription<List<TaskitDevice>> _devicesSub;

  final _proximityDetector = ProximityDetector();

  bool _isClosing = false;

  @override
  void initState() {
    super.initState();

    _device = widget.device;

    _devicesSub = widget.scanner.devices.listen((devices) {
      if (!mounted || _isClosing) return;

      for (final d in devices) {
        if (d.id == _device.id) {
          setState(() => _device = d);

          // Automatically close when the sensor moves away.
          if (widget.autoOpened &&
              _proximityDetector.isFar(d.rssi) &&
              ModalRoute.of(context)?.isCurrent == true) {
            _closeDetail();
          }

          break;
        }
      }
    });
  }

  // Prevents the detail screen from being closed twice.
  void _closeDetail() {
    if (!mounted || _isClosing) return;

    _isClosing = true;
    Navigator.of(context).pop();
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
            _InfoRow(
              label: 'Hersteller',
              value: BleScanner.manufacturerName,
            ),
            _InfoRow(
              label: 'MAC Adresse',
              value: frame.macAddress,
            ),
            const SizedBox(height: 20),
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
                  const SizedBox(height: 10),

                  Text(
                    _device.displayName,
                    style: const TextStyle(fontSize: 25),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '$valueText ${frame.unitLabel}',
                    style: const TextStyle(
                      fontSize: 45,
                      color: Colors.lightBlueAccent,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 15),

                  _InfoRow(
                    label: 'RSSI',
                    value: '${_device.rssi} dBm',
                    fontSize: 15,
                  ),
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
                      onPressed: _closeDetail,
                      icon: const Icon(
                        Icons.arrow_back,
                        size: 16,
                        color: Colors.white,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                    ),

                    const SizedBox(width: 36),

                    IconButton(
                      onPressed: _showInfoSheet,
                      icon: const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: Colors.white,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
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
  final double fontSize;

  const _InfoRow({
    required this.label,
    required this.value,
    this.fontSize = 11,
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
              style: TextStyle(
                fontSize: fontSize,
                color: Colors.white,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                fontSize: fontSize,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}