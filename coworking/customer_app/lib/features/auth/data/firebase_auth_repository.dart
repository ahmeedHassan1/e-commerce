import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/app_exception.dart';
import '../domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);
  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> watchUser() => _auth
      .authStateChanges()
      .map((u) => u == null ? null : AppUser(id: u.uid, email: u.email ?? ''));

  @override
  Future<void> signIn(String email, String password) =>
      _guard(() => _auth.signInWithEmailAndPassword(email: email, password: password));

  @override
  Future<void> register(String email, String password) =>
      _guard(() => _auth.createUserWithEmailAndPassword(email: email, password: password));

  @override
  Future<void> signOut() => _auth.signOut();

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AppException(switch (e.code) {
        'invalid-credential' || 'user-not-found' || 'wrong-password' => 'Wrong email or password.',
        'email-already-in-use' => 'An account with this email already exists.',
        'weak-password' => 'Password must be at least 6 characters.',
        'invalid-email' => 'Enter a valid email address.',
        'network-request-failed' => 'No connection. Check your internet and retry.',
        _ => 'Authentication failed (${e.code}). Please try again.',
      });
    }
  }
}
