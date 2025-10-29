// lib/screens/auth_page.dart
import 'package:flutter/material.dart';
import 'package:pundi_saku/screens/home_page.dart'; // Placeholder ke Home setelah auth
import 'package:pundi_saku/widgets/auth_card.dart';
import 'package:pundi_saku/widgets/logo_header.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  _AuthPageState createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isLogin = true;
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          color: const Color(0xFF011A5A), // Latar biru tua penuh
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top,
              ),
              child: Column(
                children: [
                  // Teks PundiSaku di atas
                  const LogoHeader(),
                  // Card diposisikan di tengah
                  Center(
                    child: AuthCard(
                      isLogin: _isLogin,
                      onSwitchMode: () => setState(() => _isLogin = !_isLogin),
                      usernameController: _usernameController,
                      emailController: _emailController,
                      passwordController: _passwordController,
                      confirmPasswordController: _confirmPasswordController,
                      isPasswordVisible: _isPasswordVisible,
                      onTogglePasswordVisibility: () => setState(
                        () => _isPasswordVisible = !_isPasswordVisible,
                      ),
                      isConfirmPasswordVisible: _isConfirmPasswordVisible,
                      onToggleConfirmPasswordVisibility: () => setState(
                        () => _isConfirmPasswordVisible =
                            !_isConfirmPasswordVisible,
                      ),
                      onSubmit: () {
                        if (_isLogin) {
                          if (_usernameController.text.isNotEmpty &&
                              _passwordController.text.isNotEmpty) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HomeScreen(),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Silakan isi semua field!'),
                              ),
                            );
                          }
                        } else {
                          if (_usernameController.text.isNotEmpty &&
                              _emailController.text.isNotEmpty &&
                              _passwordController.text.isNotEmpty &&
                              _confirmPasswordController.text.isNotEmpty &&
                              _passwordController.text ==
                                  _confirmPasswordController.text) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HomeScreen(),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Silakan isi semua field dengan benar!',
                                ),
                              ),
                            );
                          }
                        }
                      },
                      onGoogleSignIn: () {
                        // Logika sign in dengan Google
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => HomeScreen()),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
