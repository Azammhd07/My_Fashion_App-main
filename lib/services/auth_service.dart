import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Register with name, email & password and set displayName, then save to Firestore
  Future<User?> registerWithEmail(String name, String email, String password) async {
    // Trim inputs and do minimal validation
    email = email.trim();
    password = password.trim();
    name = name.trim();

    if (email.isEmpty || !email.contains('@')) {
      throw FirebaseAuthException(code: 'invalid-email', message: 'Enter a valid email address.');
    }
    if (password.length < 6) {
      throw FirebaseAuthException(code: 'weak-password', message: 'Password must be at least 6 characters.');
    }

    try {
      debugPrint('AuthService.registerWithEmail: attempting to create user for $email');
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = result.user;
      if (user == null) {
        debugPrint('AuthService.registerWithEmail: user creation returned null user');
        return null;
      }

      await user.updateDisplayName(name);
      await user.reload();

      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
              'uid': user.uid,
              'name': name,
              'email': email,
            })
            .timeout(
              const Duration(seconds: 10),
              onTimeout: () {
                throw FirebaseException(
                  plugin: 'cloud_firestore',
                  code: 'timeout',
                  message: 'Firestore user write timed out',
                );
              },
            );
        debugPrint('AuthService.registerWithEmail: created user ${user.uid} for $email');
      } on TimeoutException catch (e) {
        debugPrint('AuthService.registerWithEmail Firestore timeout: $e');
        rethrow;
      } on FirebaseException catch (e) {
        debugPrint('AuthService.registerWithEmail Firestore error: ${e.code} ${e.message}');
        rethrow;
      } catch (e, st) {
        debugPrint('AuthService.registerWithEmail Firestore unexpected error: $e');
        debugPrint(st.toString());
        rethrow;
      }

      return user;
    } on FirebaseAuthException catch (e) {
      debugPrint('AuthService.registerWithEmail FirebaseAuthException: ${e.code} ${e.message}');
      rethrow;
    } catch (e, st) {
      debugPrint('AuthService.registerWithEmail unexpected error: $e');
      debugPrint(st.toString());
      rethrow;
    }
  }

  // Login with email & password and ensure Firestore user doc exists/up-to-date
  Future<User?> signInWithEmail(String email, String password) async {
    // Trim inputs
    email = email.trim();
    password = password.trim();

    if (email.isEmpty || !email.contains('@')) {
      throw FirebaseAuthException(code: 'invalid-email', message: 'Enter a valid email address.');
    }
    if (password.isEmpty) {
      throw FirebaseAuthException(code: 'missing-password', message: 'Password cannot be empty.');
    }

    try {
      debugPrint('AuthService.signInWithEmail: signing in $email');
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = result.user;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': user.displayName ?? '',
          'email': user.email ?? email,
        }, SetOptions(merge: true));
        debugPrint('AuthService.signInWithEmail: signed in user ${user.uid} for $email');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      debugPrint('AuthService.signInWithEmail FirebaseAuthException: ${e.code} ${e.message}');
      rethrow;
    } catch (e, st) {
      debugPrint('AuthService.signInWithEmail unexpected error: $e');
      debugPrint(st.toString());
      rethrow;
    }
  }

  // Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get current user
  User? get currentUser => _auth.currentUser;
}
