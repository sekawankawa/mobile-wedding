import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../helpers/session.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import 'forgot_password_page.dart';
import 'home/home_page.dart';
import 'register_page.dart';
import 'vendor/vendor_home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _pink = Color(0xFFE7B6B0);
  static const Color _textDark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8F8D);

  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _login() async {
    if (_isLoading) return;

    final id = _idController.text.trim();
    final password = _passwordController.text;

    if (id.isEmpty || password.isEmpty) {
      _showMessage('Email/nama dan password wajib diisi');
      return;
    }
    if (password.length < 8) {
      _showMessage('Password minimal 8 karakter');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final role = await AuthService.login(email: id, password: password);
      Session.isLoggedIn = true;

      if (!mounted) return;
      _showMessage('Login berhasil');

      // Buka halaman sesuai role dan hapus halaman sebelumnya,
      // jadi tombol back tidak kembali ke Login.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) =>
              role == 'vendor' ? const VendorHomePage() : const HomePage(),
        ),
        (route) => false,
      );
    } on ApiException catch (e) {
      _showMessage(e.message);
    } catch (e) {
      debugPrint('Login error: $e');
      _showMessage('Gagal terhubung ke server');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Login dengan akun Google (hanya jalan di HP Android).
  Future<void> _loginWithGoogle() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await AuthService.loginWithGoogle();
      Session.isLoggedIn = true;
      if (!mounted) return;
      _showMessage('Login Google berhasil');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    } catch (e) {
      if (mounted) _showMessage('Login Google gagal: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToRegister() {
    if (_isLoading) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: _textDark,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  InputDecoration _fieldDecoration(
    String hint,
    IconData icon, {
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _hint, fontSize: 12),
      prefixIcon: Icon(icon, color: _textDark, size: 22),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0x99FFFFFF),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _pink),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _rose, width: 1.5),
      ),
    );
  }

  // Tab "Masuk" / "Daftar" dengan garis bawah.
  Widget _tab(String text, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? _rose : const Color(0x33C58A85),
                width: selected ? 2 : 1,
              ),
            ),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? _rose : const Color(0xFFD9B3AF),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _googleButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _loginWithGoogle,
      child: Opacity(
        opacity: _isLoading ? 0.6 : 1.0,
        child: Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0x99FFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _pink),
          ),
          child: SvgPicture.asset(
            'assets/images/google.svg',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  // Panel kaca di bagian bawah layar.
  Widget _buildPanel() {
    final screen = MediaQuery.of(context);
    final bottomSpace = screen.viewInsets.bottom + screen.padding.bottom;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          // Efek kaca: buram pada bunga di belakang panel.
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(maxHeight: screen.size.height * 0.9),
            padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + bottomSpace),
            decoration: const BoxDecoration(
              color: Color(0x66FFFFFF),
              border: Border(top: BorderSide(color: Color(0x99FFFFFF))),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Tab Masuk / Daftar
                  Row(
                    children: [
                      _tab('Masuk', true, () {}),
                      _tab('Daftar', false, _goToRegister),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Email atau Nama Lengkap
                  _label('Email atau Nama Lengkap'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _idController,
                    style: const TextStyle(color: _textDark, fontSize: 13),
                    decoration: _fieldDecoration(
                      'Masukan email atau nama lengkap',
                      Icons.mail_outline,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Password
                  _label('Password'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    style: const TextStyle(color: _textDark, fontSize: 13),
                    decoration: _fieldDecoration(
                      'Masukan password',
                      Icons.lock_outline,
                      suffix: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: _hint,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscure = !_obscure;
                          });
                        },
                      ),
                    ),
                  ),

                  // Lupa Password?
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ForgotPasswordPage(),
                              ),
                            ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Lupa Password?',
                        style: TextStyle(color: _rose, fontSize: 11),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Tombol Masuk
                  ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _rose,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size.fromHeight(46),
                      shape: const StadiumBorder(),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Masuk',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  const SizedBox(height: 14),

                  // atau masuk dengan
                  const Text(
                    'atau masuk dengan',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _hint, fontSize: 10),
                  ),
                  const SizedBox(height: 8),
                  Center(child: _googleButton()),
                  const SizedBox(height: 8),

                  // Belum punya akun?
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Belum punya akun?',
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _hint, fontSize: 11),
                        ),
                      ),
                      TextButton(
                        onPressed: _goToRegister,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Daftar sekarang',
                          style: TextStyle(color: _rose, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF4EF),
      // Latar tidak ikut bergeser saat keyboard muncul.
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // Latar: bunga, logo, dan kalimat (hasil ekspor Figma).
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/images/Login.svg',
              fit: BoxFit.cover,
            ),
          ),
          // Panel kaca di bagian bawah.
          Align(alignment: Alignment.bottomCenter, child: _buildPanel()),
        ],
      ),
    );
  }
}
