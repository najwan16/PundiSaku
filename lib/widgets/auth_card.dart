// lib/widgets/auth_card.dart
import 'package:flutter/material.dart';
import 'package:pundi_saku/widgets/auth_form.dart';
import 'package:pundi_saku/widgets/auth_switch_text.dart';

class AuthCard extends StatelessWidget {
  final bool isLogin;
  final VoidCallback onSwitchMode;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool isPasswordVisible;
  final VoidCallback onTogglePasswordVisibility;
  final bool isConfirmPasswordVisible;
  final VoidCallback onToggleConfirmPasswordVisibility;
  final VoidCallback onSubmit;
  final VoidCallback onGoogleSignIn;

  const AuthCard({
    super.key,
    required this.isLogin,
    required this.onSwitchMode,
    required this.usernameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.isPasswordVisible,
    required this.onTogglePasswordVisibility,
    required this.isConfirmPasswordVisible,
    required this.onToggleConfirmPasswordVisibility,
    required this.onSubmit,
    required this.onGoogleSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: const EdgeInsets.fromLTRB(30.0, 0.0, 30.0, 32.0),
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        elevation: 4.0,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul
              Text(
                isLogin ? 'Masuk ke\nPundiSaku' : 'Buat Akun\nPundiSaku',
                style: TextStyle(
                  color: const Color(0xFF011A5A),
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(height: screenWidth * 0.06),
              // Form (switch buttons, input fields, submit button, divider, google button)
              AuthForm(
                isLogin: isLogin,
                onSwitchMode: onSwitchMode,
                usernameController: usernameController,
                emailController: emailController,
                passwordController: passwordController,
                confirmPasswordController: confirmPasswordController,
                isPasswordVisible: isPasswordVisible,
                onTogglePasswordVisibility: onTogglePasswordVisibility,
                isConfirmPasswordVisible: isConfirmPasswordVisible,
                onToggleConfirmPasswordVisibility:
                    onToggleConfirmPasswordVisibility,
                onSubmit: onSubmit,
                onGoogleSignIn: onGoogleSignIn,
              ),
              const SizedBox(height: 16.0),
              // Teks switch mode
              AuthSwitchText(isLogin: isLogin, onSwitchMode: onSwitchMode),
            ],
          ),
        ),
      ),
    );
  }
}
