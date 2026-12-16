import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthConfigurationException implements Exception {
  const GoogleAuthConfigurationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GoogleAuth {
  static const String serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static Future<void>? _initialization;

  static Future<void> initialize() {
    if (serverClientId.trim().isEmpty) {
      throw const GoogleAuthConfigurationException(
        'Google Sign-In belum dikonfigurasi. Isi GOOGLE_SERVER_CLIENT_ID '
        'dengan Web OAuth Client ID saat build.',
      );
    }

    return _initialization ??= GoogleSignIn.instance.initialize(
      serverClientId: serverClientId.trim(),
    );
  }

  static Future<GoogleSignInAccount> signIn() async {
    await initialize();
    return GoogleSignIn.instance.authenticate();
  }

  static Future<void> signOut() async {
    if (_initialization == null) return;
    await GoogleSignIn.instance.signOut();
  }
}
