import 'package:cloud_firestore/cloud_firestore.dart';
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

  Future<String?> _webClient() async {
    var id = _configured.trim();
    if (id.isEmpty) {
      try {
        final config = await FirebaseFirestore.instance
            .doc('appConfig/google')
            .get()
            .timeout(const Duration(seconds: 6));
        final value = config.data()?['webClientId'];
        if (value is String) id = value.trim();
      } on FirebaseException {
        // A local build may already provide default_web_client_id through Gradle.
        return null;
      }
    }
    if (id.isEmpty) return null;
    if (!matchesProject(id, Firebase.app().options.messagingSenderId)) {
      throw const GoogleSignInException(
          code: GoogleSignInExceptionCode.clientConfigurationError);
    }
    return id;
  }

  Future<void> initialize() async {
    if (!enabled || _initialized) return;
    final id = await _webClient();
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
