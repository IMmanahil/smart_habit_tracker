import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  User? get user => _user;

  AuthProvider() {
    // Listen to auth state changes
    AuthService.instance.authStateChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  // Sign up with email & password
  Future<void> signUp({required String email, required String password}) async {
    try {
      _user = await AuthService.instance.signUp(
        email: email,
        password: password,
      );
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  // Sign in with email & password
  Future<void> signIn({required String email, required String password}) async {
    try {
      _user = await AuthService.instance.signIn(
        email: email,
        password: password,
      );
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    await AuthService.instance.signOut();
    _user = null;
    notifyListeners();
  }

  // Check if user is logged in
  bool get isLoggedIn => _user != null;

  // Smooth user-friendly error messages
  Exception _handleFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return Exception('The email address is not valid.');
      case 'user-disabled':
        return Exception('This user has been disabled.');
      case 'user-not-found':
        return Exception('No user found with this email.');
      case 'wrong-password':
        return Exception('Incorrect password.');
      case 'email-already-in-use':
        return Exception('Email is already registered.');
      case 'weak-password':
        return Exception('Password should be at least 6 characters.');
      default:
        return Exception(e.message ?? 'Authentication error');
    }
  }
}
