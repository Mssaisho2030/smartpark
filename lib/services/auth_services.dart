import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthServices {
  Future<UserCredential?> loginWithEmailAndPassword(
      String email, String password) async {
    try {
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase Auth errors
      debugPrint('Login failed: \\${e.code} - \\${e.message}');
      return null;
    } catch (e) {
      // Handle any other errors
      debugPrint('Login error: \\${e.toString()}');
      return null;
    }
  }

  Future<UserCredential?> signUpWithEmailAndPassword(
      String email, String password) async {
    try {
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('Sign up failed: \\${e.code} - \\${e.message}');
      return null;
    } catch (e) {
      debugPrint('Sign up error: \\${e.toString()}');
      return null;
    }
  }

  Stream<User?> get authStateChanges =>
      FirebaseAuth.instance.authStateChanges();
}
