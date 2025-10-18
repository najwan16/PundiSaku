import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(PundiSakuApp());
}

class PundiSakuApp extends StatelessWidget {
  const PundiSakuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PundiSaku',
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}