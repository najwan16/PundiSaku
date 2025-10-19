// lib/widgets/auth_form.dart
import 'package:flutter/material.dart';
import 'package:pundi_saku/widgets/auth_divider.dart';
import 'package:pundi_saku/widgets/auth_input_fields.dart';
import 'package:pundi_saku/widgets/auth_switch_buttons.dart';

class AuthForm extends StatelessWidget {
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

  const AuthForm({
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

    return Column(
      children: [
        // Tombol Switch
        AuthSwitchButtons(
          isLogin: isLogin,
          onSwitchToLogin: () {
            if (!isLogin) onSwitchMode();
          },
          onSwitchToRegister: () {
            if (isLogin) onSwitchMode();
          },
        ),
        SizedBox(height: screenWidth * 0.06),
        // Input fields
        AuthInputFields(
          isLogin: isLogin,
          usernameController: usernameController,
          emailController: emailController,
          passwordController: passwordController,
          confirmPasswordController: confirmPasswordController,
          isPasswordVisible: isPasswordVisible,
          onTogglePasswordVisibility: onTogglePasswordVisibility,
          isConfirmPasswordVisible: isConfirmPasswordVisible,
          onToggleConfirmPasswordVisibility: onToggleConfirmPasswordVisibility,
        ),
        SizedBox(height: screenWidth * 0.06),
        // Tombol Submit
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF011A5A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              isLogin ? 'Masuk' : 'Daftar',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16.0,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16.0),
        // Divider Atau
        const AuthDivider(),
        const SizedBox(height: 16.0),
        // Tombol Google
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onGoogleSignIn,
            icon: Image.asset(
              'assets/images/google.png', // Pastikan logo Google ada di assets
              height: 24.0,
            ),
            label: const Text(
              'Lanjut dengan akun Google',
              style: TextStyle(
                fontSize: 16.0,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: Color(0xFF011A5A),
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF011A5A)),
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
