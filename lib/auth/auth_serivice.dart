import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MockUser implements User {
  @override
  final String? displayName;
  @override
  final String? email;
  @override
  final String? photoURL;
  @override
  final String uid;

  MockUser({
    this.displayName,
    this.email,
    this.photoURL,
    required this.uid,
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class MockUserCredential implements UserCredential {
  @override
  final User? user;

  MockUserCredential({this.user});

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class AuthService {
  final FirebaseAuth? _firebaseAuth;
  
  // For Mock Auth state on Linux
  final StreamController<User?> _mockAuthStateController = StreamController<User?>.broadcast();
  User? _mockUser;

  AuthService() : _firebaseAuth = Platform.isLinux ? null : FirebaseAuth.instance {
    if (Platform.isLinux) {
      _mockUser = null;
      _mockAuthStateController.add(null);
    }
  }

  // Stream to listen to auth state changes
  Stream<User?> get authStateChanges async* {
    if (Platform.isLinux) {
      yield _mockUser;
      yield* _mockAuthStateController.stream;
    } else {
      yield* _firebaseAuth!.authStateChanges();
    }
  }

  // Get current user
  User? get currentUser {
    if (Platform.isLinux) {
      return _mockUser;
    }
    return _firebaseAuth!.currentUser;
  }

  // Check if user is logged in
  bool get isLoggedIn {
    if (Platform.isLinux) {
      return _mockUser != null;
    }
    return _firebaseAuth!.currentUser != null;
  }

  // Email/Password Sign Up
  Future<UserCredential?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    if (Platform.isLinux) {
      await Future.delayed(const Duration(milliseconds: 800));
      _mockUser = MockUser(
        uid: 'mock_uid_123',
        displayName: name,
        email: email,
      );
      _mockAuthStateController.add(_mockUser);
      return MockUserCredential(user: _mockUser);
    }

    try {
      final userCredential = await _firebaseAuth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update user profile
      await userCredential.user?.updateDisplayName(name);
      await userCredential.user?.reload();

      // Save custom fields in Cloud Firestore
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Email/Password Sign In
  Future<UserCredential?> signIn({
    required String email,
    required String password,
  }) async {
    if (Platform.isLinux) {
      await Future.delayed(const Duration(milliseconds: 800));
      _mockUser = MockUser(
        uid: 'mock_uid_123',
        displayName: email.split('@')[0],
        email: email,
      );
      _mockAuthStateController.add(_mockUser);
      return MockUserCredential(user: _mockUser);
    }

    try {
      return await _firebaseAuth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign Out
  Future<void> signOut() async {
    if (Platform.isLinux) {
      await Future.delayed(const Duration(milliseconds: 400));
      _mockUser = null;
      _mockAuthStateController.add(null);
      return;
    }

    try {
      await _firebaseAuth!.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }

  // Password Reset
  Future<void> resetPassword({required String email}) async {
    if (Platform.isLinux) {
      await Future.delayed(const Duration(milliseconds: 500));
      return;
    }

    try {
      await _firebaseAuth!.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Update Password
  Future<void> updatePassword({required String newPassword}) async {
    if (Platform.isLinux) {
      await Future.delayed(const Duration(milliseconds: 500));
      return;
    }

    try {
      await _firebaseAuth!.currentUser?.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Update Profile
  Future<void> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    if (Platform.isLinux) {
      await Future.delayed(const Duration(milliseconds: 500));
      _mockUser = MockUser(
        uid: _mockUser?.uid ?? 'mock_uid_123',
        displayName: displayName ?? _mockUser?.displayName,
        email: _mockUser?.email,
        photoURL: photoURL ?? _mockUser?.photoURL,
      );
      _mockAuthStateController.add(_mockUser);
      return;
    }

    try {
      final user = _firebaseAuth!.currentUser;
      if (user != null) {
        if (displayName != null) {
          await user.updateDisplayName(displayName);
        }
        if (photoURL != null) {
          await user.updatePhotoURL(photoURL);
        }
        await user.reload();
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Handle Firebase Auth Exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'User account has been disabled.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      case 'operation-not-allowed':
        return 'This operation is not allowed.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}