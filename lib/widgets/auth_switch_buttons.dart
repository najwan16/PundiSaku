// lib/widgets/auth_switch_buttons.dart
import 'package:flutter/material.dart';

class AuthSwitchButtons extends StatelessWidget {
  final bool isLogin;
  final VoidCallback onSwitchToLogin;
  final VoidCallback onSwitchToRegister;

  const AuthSwitchButtons({
    super.key,
    required this.isLogin,
    required this.onSwitchToLogin,
    required this.onSwitchToRegister,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: onSwitchToLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: isLogin ? Colors.white : Colors.grey[200],
                foregroundColor: isLogin
                    ? const Color(0xFF011A5A)
                    : Colors.grey[600],
                elevation: 0.0,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    bottomLeft: Radius.circular(30),
                  ),
                ),
              ),
              child: const Text('Masuk'),
            ),
          ),
          Expanded(
            child: ElevatedButton(
              onPressed: onSwitchToRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: !isLogin ? Colors.white : Colors.grey[200],
                foregroundColor: !isLogin
                    ? const Color(0xFF011A5A)
                    : Colors.grey[600],
                elevation: 0.0,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
              ),
              child: const Text('Daftar'),
            ),
          ),
        ],
      ),
    );
  }
}
