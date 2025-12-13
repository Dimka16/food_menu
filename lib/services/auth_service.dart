import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static Future<void> ensureLoggedIn() async {
    final auth = FirebaseAuth.instance;

    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
  }
}