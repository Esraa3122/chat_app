import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {
  static const enabled =
      bool.fromEnvironment('GOOGLE_SIGN_IN', defaultValue: true);
  static const _configured = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  bool _initialized = false;

  // Only accept the public Web client ID for this Firebase project.
  static bool matchesProject(String client, String projectNumber) {
    return client.startsWith('$projectNumber-') &&
        RegExp(r'^[0-9]+-[a-zA-Z0-9_-]+[.]apps[.]googleusercontent[.]com$')
            .hasMatch(client);
  }

  // A public OAuth client ID is specific to a single Firebase project.
  static const _demoWebClient =
      '896533594906-gi6jfmhs1m5k339l5oaf192q0pantlrv.apps.googleusercontent.com';

  static String? webClientFor(String projectNumber,
      {String override = _configured}) {
    final id = override.trim();
    if (id.isEmpty) {
      // Other projects use the Web client in their own google-services.json.
      return matchesProject(_demoWebClient, projectNumber)
          ? _demoWebClient
          : null;
    }
    if (!matchesProject(id, projectNumber)) {
      throw const GoogleSignInException(
          code: GoogleSignInExceptionCode.clientConfigurationError);
    }
    return id;
  }

  Future<void> initialize() async {
    if (!enabled || _initialized) return;
    final id = webClientFor(Firebase.app().options.messagingSenderId);
    await GoogleSignIn.instance.initialize(serverClientId: id);
    _initialized = true;
  }

  Future<GoogleSignInAccount?> signIn() async {
    if (!enabled) return null;
    await initialize();
    try {
      return await GoogleSignIn.instance
          .authenticate(scopeHint: const ['openid', 'email', 'profile']);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError) {
        _initialized = false;
      }
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (!_initialized) return;
    await GoogleSignIn.instance.signOut();
  }
}
