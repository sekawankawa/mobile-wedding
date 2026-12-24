import 'package:flutter/material.dart';

import '../services/api_client.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  static const _rose = Color(0xFFC58A85);
  static const _dark = Color(0xFF493B38);
  static const _hint = Color(0xFFA18F89);

  final _emailC = TextEditingController();
  final _tokenC = TextEditingController();
  final _passC = TextEditingController();
  final _confirmC = TextEditingController();

  int _step = 1; // 1 = minta token, 2 = reset
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailC.dispose();
    _tokenC.dispose();
    _passC.dispose();
    _confirmC.dispose();
    super.dispose();
  }

  void _say(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _requestToken() async {
    final email = _emailC.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return _say('Masukkan email yang valid.');
    }
    setState(() => _loading = true);
    try {
      await ApiClient.post(
        '/auth/forgot-password',
        body: {'email': email},
        withAuth: false,
      );
      if (!mounted) return;
      setState(() => _step = 2);
      _say('Jika email terdaftar, kode reset sudah dikirim. Cek inbox/spam.');
    } on ApiException catch (e) {
      if (mounted) _say(e.message);
    } catch (_) {
      if (mounted) _say('Gagal mengirim permintaan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _reset() async {
    final token = _tokenC.text.trim();
    final pass = _passC.text;
    if (token.isEmpty) return _say('Kode reset wajib diisi.');
    if (pass.length < 8 || pass.length > 16) {
      return _say('Password baru harus 8–16 karakter.');
    }
    if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d).+$').hasMatch(pass)) {
      return _say('Password harus mengandung huruf dan angka.');
    }
    if (pass != _confirmC.text) {
      return _say('Konfirmasi password tidak sama.');
    }
    setState(() => _loading = true);
    try {
      await ApiClient.post(
        '/auth/reset-password',
        body: {
          'token': token,
          'newPassword': pass,
          'confirmPassword': _confirmC.text,
        },
        withAuth: false,
      );
      if (!mounted) return;
      _say('Password berhasil diubah. Silakan login.');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) _say(e.message);
    } catch (_) {
      if (mounted) _say('Gagal mengubah password. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _dec(String hint, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: _hint, fontSize: 13),
    filled: true,
    fillColor: Colors.white,
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFF0DCD8)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF1EE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _dark),
        title: const Text(
          'Lupa Password',
          style: TextStyle(color: _dark, fontSize: 16),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _step == 1
                    ? 'Masukkan email akunmu. Kami akan mengirim kode reset password.'
                    : 'Masukkan kode dari email dan buat password baru.',
                style: const TextStyle(color: _dark, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailC,
                enabled: _step == 1,
                keyboardType: TextInputType.emailAddress,
                decoration: _dec('Email'),
              ),
              if (_step == 2) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _tokenC,
                  decoration: _dec('Kode reset dari email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passC,
                  obscureText: _obscure,
                  decoration: _dec(
                    'Password baru (8–16, huruf & angka)',
                    suffix: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: _hint,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _confirmC,
                  obscureText: _obscure,
                  decoration: _dec('Konfirmasi password baru'),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _loading
                      ? null
                      : (_step == 1 ? _requestToken : _reset),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _rose,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(_step == 1 ? 'Kirim Kode' : 'Ubah Password'),
                ),
              ),
              if (_step == 2)
                TextButton(
                  onPressed: _loading ? null : _requestToken,
                  child: const Text(
                    'Kirim ulang kode',
                    style: TextStyle(color: _rose, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
