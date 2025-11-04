import 'package:firebase_auth/firebase_auth.dart';

class UserModel {
  final String? uid;
  final String? email;
  final String? displayName;
  final String? photoURL;
  final String? role; // 'guest', 'host', or 'admin'
  final String? licenseNumber; // only for hosts

  UserModel({
    this.uid,
    this.email,
    this.displayName,
    this.photoURL,
    this.role = 'guest', // Default role is guest
    this.licenseNumber,
  });

  // Create UserModel from Firebase User
  factory UserModel.fromFirebaseUser(User user) {
    return UserModel(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoURL: user.photoURL,
    );
  }

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'role': role,
      'licenseNumber': licenseNumber,
    };
  }

  // Create UserModel from Map (from Firestore)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'],
      email: map['email'],
      displayName: map['displayName'],
      photoURL: map['photoURL'],
      role: map['role'] ?? 'guest',
      licenseNumber: map['licenseNumber'],
    );
  }
}
