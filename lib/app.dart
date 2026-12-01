import 'package:flutter/material.dart';
import 'package:watch_demo/screens/scan_screen.dart';

class WatchApp extends StatelessWidget {
  const WatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const ScanScreen(),
    );
  }
}