import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // The Web client ID from Firebase Console -> Authentication -> Sign-in method -> Google -> Web SDK configuration
  String? _serverClientId;

  void setServerClientId(String id) {
    _serverClientId = id;
  }

  Future<void> initialize({String? serverClientId}) async {
    if (serverClientId != null && serverClientId.isNotEmpty) {
      _serverClientId = serverClientId;
    }
    try {
      if (kIsWeb) {
        await _googleSignIn.initialize(
          clientId: _serverClientId,
        );
      } else {
        await _googleSignIn.initialize(
          serverClientId: _serverClientId,
        );
      }
    } catch (e) {
      debugPrint('GoogleSignIn.initialize warning: $e');
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      try {
        await _firebaseAuth.signOut();
      } catch (_) {}

      final GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.addScope('profile');
      googleProvider.setCustomParameters({
        'prompt': 'select_account',
      });
      return await _firebaseAuth.signInWithPopup(googleProvider);
    }

    // Clear any stale cached account credentials to prevent [16] Account reauth failed
    try {
      await _googleSignIn.signOut();
    } catch (_) {}

    final GoogleSignInAccount googleUser =
        await _googleSignIn.authenticate();

    final GoogleSignInAuthentication googleAuth =
        googleUser.authentication;

    if (googleAuth.idToken == null) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'No ID token received from Google. Ensure serverClientId is configured.',
      );
    }

    final OAuthCredential credential =
        GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return await _firebaseAuth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      if (!kIsWeb) {
        await _googleSignIn.signOut();
      }
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
  }

  User? get currentUser => _firebaseAuth.currentUser;
}

final googleAuthService = GoogleAuthService();
