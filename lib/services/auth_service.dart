// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserModel?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      return await _syncUserToFirestore(credential.user!, name: name);
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Sign Up Error: ${e.code}');
      throw _handleAuthError(e);
    } catch (e) {
      print('Firestore Sync Failed (Fallback Activated): $e');
      // FALLBACK: Return a local user model even if Firestore write failed
      return UserModel(
        uid: _auth.currentUser!.uid,
        name: name,
        email: email,
        createdAt: DateTime.now(),
      );
    }
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      UserModel? user = await getUserById(credential.user!.uid);
      
      // Lazy Sync: If user exists in Auth but not Firestore
      if (user == null) {
        print('Lazy Sync: User missing from Firestore. Attempting recovery...');
        user = await _syncUserToFirestore(credential.user!);
      }
      
      return user;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error Code: ${e.code}');
      throw _handleAuthError(e);
    } catch (e) {
      print('Firestore Load Failed (Fallback Activated): $e');
      // FALLBACK: Return a local user model from Auth data if Firestore is unreachable
      return UserModel(
        uid: _auth.currentUser!.uid,
        name: _auth.currentUser!.displayName ?? _auth.currentUser!.email!.split('@')[0],
        email: _auth.currentUser!.email ?? '',
        createdAt: DateTime.now(),
      );
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<UserModel?> getUserById(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<UserModel?> _syncUserToFirestore(User firebaseUser, {String? name}) async {
    final userModel = UserModel(
      uid: firebaseUser.uid,
      name: name ?? firebaseUser.displayName ?? firebaseUser.email!.split('@')[0],
      email: firebaseUser.email ?? '',
      createdAt: DateTime.now(),
    );

    try {
      await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .set(userModel.toMap(), SetOptions(merge: true));

      return userModel;
    } catch (e) {
      print('Firestore Sync Warning (Ignored for UI): $e');
      return userModel; // Proceed even if sync fails
    }
  }

  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Invalid email address format.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email and password sign-in is not enabled in the Firebase console.';
      case 'invalid-credential':
        return 'Invalid login credentials. Please check your email and password.';
      default:
        return '${e.code}: ${e.message ?? "An error occurred."}';
    }
  }
}
