// lib/screens/auth_page.dart
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pundi_saku/services/auth_service.dart';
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
  bool _isSubmitting = false;
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = AuthService.client.auth.onAuthStateChange.listen((
      data,
    ) {
      if (data.session != null && mounted) {
        _goToHome();
      }
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _authSubscription.cancel();
    super.dispose();
  }

  void _goToHome() {
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (_isLogin && (email.isEmpty || password.isEmpty)) {
      _showMessage('Email dan kata sandi wajib diisi.');
      return;
    }

    if (!_isLogin &&
        (username.isEmpty ||
            email.isEmpty ||
            password.isEmpty ||
            confirmPassword.isEmpty)) {
      _showMessage('Semua field wajib diisi.');
      return;
    }

    if (!_isLogin && password != confirmPassword) {
      _showMessage('Konfirmasi kata sandi tidak sama.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final response = _isLogin
          ? await AuthService.signIn(email: email, password: password)
          : await AuthService.signUp(
              username: username,
              email: email,
              password: password,
            );

      if (!mounted) return;

      if (!_isLogin && response.session == null) {
        _showMessage(
          'Akun berhasil dibuat. Silakan cek email untuk konfirmasi akun.',
        );
      } else {
        _goToHome();
      }
    } on AuthException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage(
        'Terjadi kesalahan. Periksa koneksi dan konfigurasi Supabase.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      await AuthService.signInWithGoogle();
    } on AuthException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Google Sign-In belum dikonfigurasi di Supabase.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
                      onSubmit: () => _submit(),
                      onGoogleSignIn: () => _signInWithGoogle(),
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
