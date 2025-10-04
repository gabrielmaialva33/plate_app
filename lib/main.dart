import 'package:flutter/material.dart';
import 'screens/camera_screen.dart';

void main() {
  runApp(const PlateReaderApp());
}

class PlateReaderApp extends StatelessWidget {
  const PlateReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Leitor de Placas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const CameraScreen(),
    );
  }
}
