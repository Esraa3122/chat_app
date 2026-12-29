import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {
  bool _initialized = false;

  // Enable only for builds with a registered OAuth client and signing certificate.
  static const enabled = bool.fromEnvironment('GOOGLE_SIGN_IN');

  Future<void> initialize() async {
    if (!enabled || _initialized) return;
    await GoogleSignIn.instance.initialize();
    _initialized = true;
  }

  Future<GoogleSignInAccount?> signIn() async {
    if (!enabled) return null;
    await initialize();
    try {
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw Exception(
            'Google sign-in is not supported on this platform. Use the platform-specific button widget.');
      }
      return await GoogleSignIn.instance.authenticate(
        scopeHint: const ['openid', 'email', 'profile'],
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      print('GoogleSignInException [${e.code}]: ${e.description}');
      rethrow;
    } catch (e) {
      print('Google sign-in error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (!enabled) return;
    await initialize();
    try {
      await GoogleSignIn.instance.signOut();
      await GoogleSignIn.instance.disconnect();
    } catch (_) {}
  }
}
