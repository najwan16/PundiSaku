import 'package:flutter/material.dart';
import 'package:pundi_saku/screens/home_page.dart'; // Placeholder ke Home setelah auth

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  _AuthPageState createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  // Konstanta untuk warna dan gaya
  static const _primaryColor = Color(0xFF011A5A);
  static const _accentColor = Color(0xFF827BFF);
  static const _cardPadding = EdgeInsets.all(16.0);
  static const _cardMargin = EdgeInsets.fromLTRB(30.0, 0.0, 30.0, 32.0);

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
          color: _primaryColor, // Latar biru tua penuh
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
                  Padding(
                    padding: const EdgeInsets.only(top: 80.0, bottom: 50.0),
                    child: Text(
                      'PundiSaku',
                      style: TextStyle(
                        color: Color(0xFF827BFF),
                        fontSize: 36.0,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  // Card diposisikan di tengah
                  Center(
                    child: Padding(
                      padding: _cardMargin,
                      child: Card(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        elevation: 4.0,
                        child: Padding(
                          padding: _cardPadding,
                          child: _buildCardContent(context),
                        ),
                      ),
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

  Widget _buildCardContent(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      mainAxisSize: MainAxisSize.min, // Mengatur ukuran berdasarkan konten
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Tombol Switch full width di atas
        Text(
          _isLogin ? 'Masuk ke PundiSaku' : 'Buat Akun PundiSaku',
          style: TextStyle(
            color: _primaryColor,
            fontSize: screenWidth * 0.08,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
          ),
          textAlign: TextAlign.left,
        ),
        SizedBox(height: screenWidth * 0.06),
        SizedBox(
          width: double.infinity,
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => setState(() => _isLogin = true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isLogin
                        ? _accentColor
                        : Colors.transparent,
                    foregroundColor: _isLogin ? Colors.white : _accentColor,
                    elevation: _isLogin ? 2.0 : 0.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                      ),
                    ),
                  ),
                  child: Text('Masuk'),
                ),
              ),
              SizedBox(width: 1.0), // Pemisah tipis
              Expanded(
                child: ElevatedButton(
                  onPressed: () => setState(() => _isLogin = false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !_isLogin
                        ? _accentColor
                        : Colors.transparent,
                    foregroundColor: !_isLogin ? Colors.white : _accentColor,
                    elevation: !_isLogin ? 2.0 : 0.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(10),
                        bottomRight: Radius.circular(10),
                      ),
                    ),
                  ),
                  child: Text('Daftar'),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: screenWidth * 0.06),
        // Input fields
        if (!_isLogin) ...[
          TextField(
            controller: _usernameController,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.person, color: _primaryColor),
              filled: true,
              fillColor: Colors.grey[200],
              hintText: 'Nama Pengguna',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 16.0),
          TextField(
            controller: _emailController,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.email, color: _primaryColor),
              filled: true,
              fillColor: Colors.grey[200],
              hintText: 'Email',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 16.0),
          TextField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.lock, color: _primaryColor),
              suffixIcon: IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  color: _primaryColor,
                ),
                onPressed: () =>
                    setState(() => _isPasswordVisible = !_isPasswordVisible),
              ),
              filled: true,
              fillColor: Colors.grey[200],
              hintText: 'Kata Sandi',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 16.0),
          TextField(
            controller: _confirmPasswordController,
            obscureText: !_isConfirmPasswordVisible,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.lock_outline, color: _primaryColor),
              suffixIcon: IconButton(
                icon: Icon(
                  _isConfirmPasswordVisible
                      ? Icons.visibility
                      : Icons.visibility_off,
                  color: _primaryColor,
                ),
                onPressed: () => setState(
                  () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible,
                ),
              ),
              filled: true,
              fillColor: Colors.grey[200],
              hintText: 'Konfirmasi Kata Sandi',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: screenWidth * 0.06),
        ] else ...[
          TextField(
            controller: _usernameController,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.person, color: _primaryColor),
              filled: true,
              fillColor: Colors.grey[200],
              hintText: 'Nama Pengguna',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 16.0),
          TextField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.lock, color: _primaryColor),
              suffixIcon: IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  color: _primaryColor,
                ),
                onPressed: () =>
                    setState(() => _isPasswordVisible = !_isPasswordVisible),
              ),
              filled: true,
              fillColor: Colors.grey[200],
              hintText: 'Kata Sandi',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: screenWidth * 0.06),
        ],
        // Tombol Masuk/Daftar di bawah
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (_isLogin) {
                if (_usernameController.text.isNotEmpty &&
                    _passwordController.text.isNotEmpty) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => HomePage()),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Silakan isi semua field!')),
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
                    MaterialPageRoute(builder: (context) => HomePage()),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Silakan isi semua field dengan benar!'),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _accentColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 12.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              _isLogin ? 'Masuk' : 'Daftar',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.0,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SizedBox(height: 16.0),
        // Tombol Lanjut dengan Google
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              if (_usernameController.text.isNotEmpty) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => HomePage()),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Silakan isi nama pengguna!')),
                );
              }
            },
            icon: Image.asset(
              'assets/images/google.png', // Pastikan logo Google ada di assets
              height: 24.0,
            ),
            label: Text(
              'Lanjut dengan Google',
              style: TextStyle(
                fontSize: 16.0,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: _primaryColor,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white),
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
