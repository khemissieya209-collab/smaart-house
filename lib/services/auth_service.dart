import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static Future<bool> login(String email, String password) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }

  static Future<bool> isLoggedIn() async {
    return FirebaseAuth.instance.currentUser != null;
  }

  static Future<String> getUsername() async {
    final user = FirebaseAuth.instance.currentUser;
    return user?.email ?? 'User';
  }

  static Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }
}
