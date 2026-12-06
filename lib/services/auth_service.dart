import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Firebase Auth is used only after Firebase has been explicitly initialized.
/// Otherwise the UI can continue in its clearly labelled local demo mode.
class AuthService {
  bool get isConfigured => Firebase.apps.isNotEmpty;

  Future<UserCredential?> signIn(String email, String password) async {
    if (!isConfigured) return null;
    return FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential?> register({
    required String name,
    required String email,
    required String password,
    required String role,
    required String organization,
    required String location,
  }) async {
    if (!isConfigured) return null;
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
    final user = credential.user!;
    await user.updateDisplayName(name.trim());
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name.trim(),
      'email': email.trim(),
      'role': role,
      'organization': organization.trim(),
      'location': location.trim(),
      'phone': null,
      'profileImage': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return credential;
  }

  Future<void> sendPasswordReset(String email) async {
    if (!isConfigured) throw StateError('Firebase is not configured.');
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    if (isConfigured) await FirebaseAuth.instance.signOut();
  }

  Future<Map<String, dynamic>?> loadProfile(String uid) async {
    if (!isConfigured) return null;
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    return snapshot.data();
  }
}
