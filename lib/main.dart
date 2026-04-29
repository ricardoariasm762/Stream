import 'package:flutter/material.dart';
import 'screens/clima_screen.dart';

void main() {
  runApp(const WeatherMonitorApp());
}

class WeatherMonitorApp extends StatelessWidget {
  const WeatherMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WeatherMonitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ClimaScreen(),
    );
  }
}
