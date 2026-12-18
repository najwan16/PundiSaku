// lib/widgets/auth_switch_text.dart
import 'package:flutter/material.dart';

class AuthSwitchText extends StatelessWidget {
  final bool isLogin;
  final VoidCallback onSwitchMode;

  const AuthSwitchText({
    super.key,
    required this.isLogin,
    required this.onSwitchMode,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          isLogin ? 'Belum punya akun? ' : 'Sudah punya akun? ',
          style: TextStyle(color: Colors.grey[600]),
        ),
        GestureDetector(
          onTap: onSwitchMode,
          child: Text(
            isLogin ? 'Daftar' : 'Masuk',
            style: const TextStyle(
              color: Color(0xFF011A5A),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
