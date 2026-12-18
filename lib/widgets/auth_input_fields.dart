// lib/widgets/auth_input_fields.dart
import 'package:flutter/material.dart';
import 'package:pundi_saku/widgets/auth_text_field.dart';

class AuthInputFields extends StatelessWidget {
  final bool isLogin;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool isPasswordVisible;
  final VoidCallback onTogglePasswordVisibility;
  final bool isConfirmPasswordVisible;
  final VoidCallback onToggleConfirmPasswordVisibility;

  const AuthInputFields({
    super.key,
    required this.isLogin,
    required this.usernameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.isPasswordVisible,
    required this.onTogglePasswordVisibility,
    required this.isConfirmPasswordVisible,
    required this.onToggleConfirmPasswordVisibility,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: isLogin
          ? [
              AuthTextField(
                controller: usernameController,
                prefixIcon: Icons.person,
                hintText: 'Email',
              ),
              const SizedBox(height: 16.0),
              AuthTextField(
                controller: passwordController,
                prefixIcon: Icons.lock,
                hintText: 'Kata Sandi',
                obscureText: !isPasswordVisible,
                suffixIcon: IconButton(
                  icon: Icon(
                    isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    color: const Color(0xFF011A5A),
                  ),
                  onPressed: onTogglePasswordVisibility,
                ),
              ),
            ]
          : [
              AuthTextField(
                controller: usernameController,
                prefixIcon: Icons.person,
                hintText: 'Nama Pengguna',
              ),
              const SizedBox(height: 16.0),
              AuthTextField(
                controller: emailController,
                prefixIcon: Icons.email,
                hintText: 'Masukkan Email',
              ),
              const SizedBox(height: 16.0),
              AuthTextField(
                controller: passwordController,
                prefixIcon: Icons.lock,
                hintText: 'Kata Sandi',
                obscureText: !isPasswordVisible,
                suffixIcon: IconButton(
                  icon: Icon(
                    isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    color: const Color(0xFF011A5A),
                  ),
                  onPressed: onTogglePasswordVisibility,
                ),
              ),
              const SizedBox(height: 16.0),
              AuthTextField(
                controller: confirmPasswordController,
                prefixIcon: Icons.lock,
                hintText: 'Konfirmasi Kata Sandi',
                obscureText: !isConfirmPasswordVisible,
                suffixIcon: IconButton(
                  icon: Icon(
                    isConfirmPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: const Color(0xFF011A5A),
                  ),
                  onPressed: onToggleConfirmPasswordVisibility,
                ),
              ),
            ],
    );
  }
}
