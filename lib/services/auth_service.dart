import 'package:google_sign_in/google_sign_in.dart';

import 'api_client.dart';
import '../helpers/google_auth.dart';
import 'session.dart';

class AuthService {
  static Future<String> login({
    required String email,
    required String password,
  }) async {
    final data = await ApiClient.post(
      '/auth/login',
      withAuth: false,
      body: {'email': email, 'password': password},
    );
    return _persistAuthResponse(data);
  }

  static Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required bool acceptTerms,
  }) async {
    final data = await ApiClient.post(
      '/auth/register',
      withAuth: false,
      body: {
        'name': name,
        'email': email,
        'password': password,
        'confirmPassword': confirmPassword,
        'acceptTerms': acceptTerms,
      },
    );
    if (data is Map<String, dynamic> && data.containsKey('accessToken')) {
      await _persistAuthResponse(data);
    }
  }

  static Future<void> loginWithGoogle() async {
    late final GoogleSignInAccount account;
    try {
      account = await GoogleAuth.signIn();
    } on GoogleAuthConfigurationException catch (e) {
      throw ApiException(e.message, 500);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw ApiException('Login Google dibatalkan', 400);
      }
      throw ApiException(e.description ?? 'Gagal login dengan Google', 400);
    }

    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw ApiException('Gagal mendapatkan ID Token Google', 400);
    }

    final data = await ApiClient.post(
      '/auth/google',
      withAuth: false,
      body: {'idToken': idToken},
    );
    await _persistAuthResponse(data);
  }

  static Future<void> logout() async {
    try {
      await ApiClient.post('/auth/logout');
    } catch (_) {
      // Tetap bersihkan sesi lokal meskipun jaringan gagal
    } finally {
      try {
        await GoogleAuth.signOut();
      } catch (_) {
        // Abaikan jika user tidak login menggunakan Google
      }
      await Session.clear();
    }
  }

  static Future<String> _persistAuthResponse(Map<String, dynamic> data) async {
    final user = data['user'] as Map<String, dynamic>;
    await Session.saveAuth(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
      userId: user['id'].toString(),
      name: (user['name'] ?? '').toString(),
      email: (user['email'] ?? '').toString(),
      role: (user['role'] ?? 'user').toString(),
    );
    // Autentikasi tidak boleh tampak gagal hanya karena sinkronisasi plan gagal.
    try {
      await syncActivePlan();
    } catch (_) {
      // Plan akan dimuat ulang saat halaman fitur dibuka.
    }
    return (user['role'] ?? 'user').toString();
  }

  /// Role akun yang sedang login. Sesi lama (belum menyimpan role) dicek lewat
  /// GET /vendors/me: berhasil = vendor, selain itu = user.
  static Future<String> currentRole() async {
    final saved = await Session.getRole();
    if (saved != null && saved.isNotEmpty) return saved;
    String role = 'user';
    try {
      await ApiClient.get('/vendors/me');
      role = 'vendor';
    } catch (_) {
      role = 'user';
    }
    await Session.saveRole(role);
    return role;
  }

  static Future<String?> syncActivePlan() async {
    final plans = await ApiClient.get('/plans');
    if (plans is List && plans.isNotEmpty) {
      final planId = plans.first['id'].toString();
      await Session.savePlanId(planId);
      return planId;
    }
    return null;
  }
}