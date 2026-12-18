// lib/widgets/logo_header.dart
import 'package:flutter/material.dart';

class LogoHeader extends StatelessWidget {
  const LogoHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 80.0, bottom: 50.0),
      child: Text(
        'PundiSaku',
        style: TextStyle(
          color: const Color(0xFF827BFF),
          fontSize: 36.0,
          fontWeight: FontWeight.bold,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }
}
