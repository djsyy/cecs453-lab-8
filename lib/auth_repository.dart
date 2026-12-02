import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository extends ChangeNotifier {
  late final StreamSubscription<User?> _subscription;
  User? user;
  bool loading = true;
  String? error;
  Future<void>? _googleInitialization;

  AuthRepository() {
    _subscription = FirebaseAuth.instance.authStateChanges().listen(
      (value) {
        user = value;
        loading = false;
        error = null;
        notifyListeners();
      },
      onError: (Object e) {
        loading = false;
        error = 'Unable to load authentication state. Please restart the app.';
        notifyListeners();
      },
    );
  }

  Future<void> login(String email, String password) async {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> register(String email, String password) async {
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> googleLogin() async {
    final google = GoogleSignIn.instance;
    await (_googleInitialization ??= google.initialize());
    final account = await google.authenticate();
    final token = account.authentication.idToken;
    if (token == null) {
      throw FirebaseAuthException(
        code: 'google-token-missing',
        message:
            'Google did not provide an ID token. Check Firebase configuration.',
      );
    }
    await FirebaseAuth.instance.signInWithCredential(
      GoogleAuthProvider.credential(idToken: token),
    );
  }

  Future<void> signOut() async {
    final usesGoogle =
        FirebaseAuth.instance.currentUser?.providerData.any(
          (provider) => provider.providerId == 'google.com',
        ) ??
        false;
    try {
      if (usesGoogle) {
        final google = GoogleSignIn.instance;
        await (_googleInitialization ??= google.initialize());
        await google.signOut();
      }
    } finally {
      await FirebaseAuth.instance.signOut();
    }
  }

  Future<void> resetPassword(String email) =>
      FirebaseAuth.instance.sendPasswordResetEmail(email: email);

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
