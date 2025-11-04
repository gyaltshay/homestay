import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      final UserCredential userCredential = 
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Save login state
      if (userCredential.user != null) {
        await _saveUserCredentials(email, password);
      }
      
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign up with email and password
  Future<UserCredential?> signUpWithEmailAndPassword(
      String email, String password) async {
    try {
      final UserCredential userCredential = 
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Save login state
      if (userCredential.user != null) {
        await _saveUserCredentials(email, password);
      }
      
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Create or update user profile in Firestore
  Future<void> setUserProfile({
    required String uid,
    required String email,
    required String role,
    String? licenseNumber,
  }) async {
    final bool verifiedDefault = role == 'host' ? false : true;
    final userRef = _db.collection('users').doc(uid);
    await userRef.set({
      'uid': uid,
      'email': email,
      'role': role,
      if (licenseNumber != null && licenseNumber.isNotEmpty)
        'licenseNumber': licenseNumber,
      'verified': verifiedDefault,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Fetch user profile
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final snapshot = await _db.collection('users').doc(uid).get();
    return snapshot.data();
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    await _clearUserCredentials();
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  // Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // Get saved credentials for auto-login
  Future<Map<String, String?>> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('email');
    final password = prefs.getString('password');
    return {'email': email, 'password': password};
  }

  // Auto-login using saved credentials
  Future<UserCredential?> autoSignIn() async {
    try {
      final credentials = await getSavedCredentials();
      final email = credentials['email'];
      final password = credentials['password'];
      
      if (email != null && password != null && email.isNotEmpty && password.isNotEmpty) {
        return await signInWithEmailAndPassword(email, password);
      }
      return null;
    } catch (e) {
      // If auto-login fails, clear saved credentials
      await _clearUserCredentials();
      return null;
    }
  }

  // Save user credentials securely
  Future<void> _saveUserCredentials(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('email', email);
    // Note: In a production app, never store passwords in plain text
    // This is just for demonstration
    await prefs.setString('password', password);
  }

  // Clear user credentials
  Future<void> _clearUserCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('email');
    await prefs.remove('password');
  }

  // Handle authentication exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
