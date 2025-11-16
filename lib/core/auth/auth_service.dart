// lib/core/auth/auth_service.dart
import 'package:flutter/foundation.dart';

/// Simple in-memory auth service for a small allowed user list.
/// NOTE: This stores plaintext passwords in code — OK for prototype/learning,
/// NOT secure for production. See security notes below.
class AuthService {
  // Singleton pattern
  AuthService._private();
  static final AuthService instance = AuthService._private();

  // Public notifier so UI can listen to login changes if desired
  final ValueNotifier<bool> loggedIn = ValueNotifier<bool>(false);

  // Currently logged in username (null when not signed in)
  String? currentUser;

  // Hard-coded allowed users (username -> password).
  // Replace/add the users you want to permit.
  final Map<String, String> _allowedUsers = {
    'alice': 'password123',
    'bob': 'letmein',
    'admin': 'secret',
  };

  /// Attempt to sign in. Returns true on success, false otherwise.
  bool signIn(String username, String password) {
    final pass = _allowedUsers[username];
    if (pass != null && pass == password) {
      currentUser = username;
      loggedIn.value = true;
      return true;
    }
    return false;
  }

  /// Sign out current user.
  void signOut() {
    currentUser = null;
    loggedIn.value = false;
  }

  /// Whether a user is currently signed in.
  bool isSignedIn() => currentUser != null;
}
