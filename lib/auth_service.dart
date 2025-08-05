import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'utils/error_handler.dart';

class AuthService with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  bool get isSignedIn => currentUser != null;
  bool _isLocalGuest = false;
  bool get isGuest => currentUser?.isAnonymous ?? _isLocalGuest;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  // Email Sign In
  Future<bool> signInWithEmail(String email, String password) async {
    try {
      _setLoading(true);
      _setError(null);

      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } on FirebaseAuthException catch (e, s) {
      ErrorHandler.handleError(e, s, 'AuthService.signInWithEmail');
      _setError(_getErrorMessage(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Email Sign Up
  Future<bool> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      _setLoading(true);
      _setError(null);

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await credential.user?.updateDisplayName(displayName);
      return true;
    } on FirebaseAuthException catch (e, s) {
      ErrorHandler.handleError(e, s, 'AuthService.signUpWithEmail');
      _setError(_getErrorMessage(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Guest Sign In
  Future<bool> signInAsGuest() async {
    try {
      _setLoading(true);
      _setError(null);

      // Try Firebase anonymous auth first
      try {
        await _auth.signInAnonymously();
        return true;
      } on FirebaseAuthException catch (e) {
        // If anonymous auth is disabled, create a local guest session
        if (e.code == 'operation-not-allowed' ||
            e.code == 'admin-restricted-operation') {
          // Create a mock guest user for local development
          _createLocalGuestSession();
          return true;
        }
        rethrow;
      }
    } on FirebaseAuthException catch (e, s) {
      ErrorHandler.handleError(e, s, 'AuthService.signInAsGuest');
      _setError(_getErrorMessage(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _createLocalGuestSession() {
    // This is a temporary solution for local guest mode
    // In a real app, you'd want to implement proper local authentication
    _isLocalGuest = true;
    notifyListeners();
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      if (_isLocalGuest) {
        _isLocalGuest = false;
        notifyListeners();
      } else {
        await _auth.signOut();
      }
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'AuthService.signOut');
      rethrow;
    }
  }

  // Convert guest account to permanent account
  Future<bool> linkGuestWithEmail(String email, String password) async {
    if (!isGuest) return false;

    try {
      _setLoading(true);
      _setError(null);

      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await currentUser!.linkWithCredential(credential);
      return true;
    } on FirebaseAuthException catch (e, s) {
      ErrorHandler.handleError(e, s, 'AuthService.linkGuestWithEmail');
      _setError(_getErrorMessage(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Email address is invalid.';
      default:
        return e.message ?? 'An error occurred. Please try again.';
    }
  }
}
