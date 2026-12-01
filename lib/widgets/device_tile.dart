import 'package:flutter/material.dart';
import 'package:watch_demo/models/taskit_device.dart';


class DeviceTile extends StatelessWidget {
  final TaskitDevice device;


  final VoidCallback? onTap;

  const DeviceTile({super.key, required this.device, this.onTap});

  @override
  Widget build(BuildContext context) {
    final frame = device.frame;

    // Whole numbers for unitless values, one decimal place for floats
    final valueText = frame.unitId == 0x00
        ? frame.value.toString()
        : frame.value.toStringAsFixed(1);

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      onTap: onTap,
      title: Text(
        device.displayName,
        style: const TextStyle(fontSize: 12),
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '$valueText ${frame.unitLabel}',
        style: const TextStyle(fontSize: 11, color: Colors.lightBlueAccent),
      ),
      trailing: Text(
        '${device.rssi} dBm',
        style: const TextStyle(fontSize: 10),
      ),
    );
  }
}