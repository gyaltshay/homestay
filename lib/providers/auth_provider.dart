import 'package:flutter/foundation.dart';
import 'package:homestay/models/user_model.dart';
import 'package:homestay/services/auth_service.dart';
import 'package:homestay/utils/constants.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  // Initialize auth state and check for auto-login
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // First check if there's a current Firebase user session
      var currentUser = _authService.getCurrentUser();
      
      // If no current user, try auto-login with saved credentials
      if (currentUser == null) {
        final userCredential = await _authService.autoSignIn();
        if (userCredential?.user != null) {
          currentUser = userCredential!.user;
        }
      }
      
      // Set user if authenticated (load role from Firestore if available)
      if (currentUser != null) {
        final profile = await _authService.getUserProfile(currentUser.uid);
        if (profile != null) {
          _user = UserModel.fromMap(profile);
        } else {
          _user = UserModel.fromFirebaseUser(currentUser);
        }
      }
    } catch (e) {
      // Silently handle auto-login failures - don't show error to user
      // If auto-login fails, user will just see the login screen
      _errorMessage = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign in with email and password
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userCredential = await _authService.signInWithEmailAndPassword(email, password);
      if (userCredential?.user != null) {
        final currentUser = userCredential!.user!;
        var profile = await _authService.getUserProfile(currentUser.uid);
        // If no profile yet (e.g., existing auth user), create a minimal one so admin sees real-time users
        if (profile == null) {
          final normalizedEmail = (currentUser.email ?? '').toLowerCase();
          final inferredRole = AdminConfig.adminEmails.contains(normalizedEmail) ? 'admin' : 'guest';
          await _authService.setUserProfile(
            uid: currentUser.uid,
            email: currentUser.email ?? email,
            role: inferredRole,
          );
          profile = await _authService.getUserProfile(currentUser.uid);
        }
        _user = profile != null
            ? UserModel.fromMap(profile)
            : UserModel.fromFirebaseUser(currentUser);
        return true;
      }
      return false;
    } catch (e) {
      // Extract user-friendly error message
      String errorMsg = e is String ? e : e.toString();
      if (errorMsg.contains('unavailable') || errorMsg.contains('offline')) {
        _errorMessage = 'Cannot connect to database. Please check your internet connection and Firestore security rules in Firebase Console.';
      } else {
        _errorMessage = errorMsg.replaceFirst('Exception: ', '');
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign up with email, password and role
  Future<bool> signUp(String email, String password, String role, {String? licenseNumber}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userCredential = await _authService.signUpWithEmailAndPassword(email, password);
      if (userCredential?.user != null) {
        final currentUser = userCredential!.user!;
        // Enforce admin via whitelist only; otherwise keep selected role
        final normalizedEmail = email.toLowerCase();
        final effectiveRole = AdminConfig.adminEmails.contains(normalizedEmail)
            ? 'admin'
            : role;
        await _authService.setUserProfile(
          uid: currentUser.uid,
          email: email,
          role: effectiveRole,
          licenseNumber: effectiveRole == 'host' ? licenseNumber : null,
        );
        final profile = await _authService.getUserProfile(currentUser.uid);
        _user = profile != null
            ? UserModel.fromMap(profile)
            : UserModel.fromFirebaseUser(currentUser);
        return true;
      }
      return false;
    } catch (e) {
      // Extract user-friendly error message
      String errorMsg = e is String ? e : e.toString();
      if (errorMsg.contains('unavailable') || errorMsg.contains('offline')) {
        _errorMessage = 'Cannot connect to database. Please check your internet connection and Firestore security rules in Firebase Console.';
      } else {
        _errorMessage = errorMsg.replaceFirst('Exception: ', '');
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign out
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _user = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
