import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthRepository extends ChangeNotifier {
  late final StreamSubscription<User?> _subscription;
  User? user;
  bool loading = true;
  String? error;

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

  Future<void> signOut() => FirebaseAuth.instance.signOut();

  Future<void> resetPassword(String email) =>
      FirebaseAuth.instance.sendPasswordResetEmail(email: email);

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
