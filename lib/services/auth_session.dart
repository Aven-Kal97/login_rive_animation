import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthSession {
  static Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      return FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
    }

    final googleUser = await GoogleSignIn.instance.authenticate();
    final googleAuth = googleUser.authentication;
    final idToken = googleAuth.idToken;

    if (idToken == null) {
      throw StateError('No se recibió el token de Google.');
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);

    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  static Future<UserCredential?> signInWithFacebook() async {
    if (kIsWeb) {
      return FirebaseAuth.instance.signInWithPopup(FacebookAuthProvider());
    }

    final result = await FacebookAuth.instance.login(
      permissions: ['email', 'public_profile'],
    );

    if (result.status == LoginStatus.cancelled) {
      return null;
    }

    final token = result.accessToken?.tokenString;

    if (result.status != LoginStatus.success || token == null) {
      throw StateError(
        result.message ?? 'No se pudo iniciar sesión con Facebook.',
      );
    }

    final credential = FacebookAuthProvider.credential(token);

    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}

      try {
        await FacebookAuth.instance.logOut();
      } catch (_) {}
    }
  }
}
