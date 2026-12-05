import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../firebase_options.dart';

/// Firebase-backed auth for phone OTP, email/password, and Google.
class AuthService extends ChangeNotifier {
  bool initialized = false;
  bool firebaseReady = false;
  User? user;
  String? verificationId;
  int? forceResendingToken;
  StreamSubscription<User?>? _sub;

  bool get isSignedIn => user != null;

  Future<void> init() async {
    if (initialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      }
      firebaseReady = true;
      try {
        await GoogleSignIn.instance.initialize();
      } catch (_) {}
      user = FirebaseAuth.instance.currentUser;
      _sub = FirebaseAuth.instance.authStateChanges().listen((u) {
        user = u;
        notifyListeners();
      });
    } catch (e) {
      firebaseReady = false;
      debugPrint('Firebase init failed: $e');
    }
    initialized = true;
    notifyListeners();
  }

  Future<void> sendPhoneOtp(String e164Phone) async {
    _ensureReady();
    final completer = Completer<void>();
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: e164Phone,
      forceResendingToken: forceResendingToken,
      verificationCompleted: (credential) async {
        try {
          await FirebaseAuth.instance.signInWithCredential(credential);
          if (!completer.isCompleted) completer.complete();
        } catch (e) {
          if (!completer.isCompleted) completer.completeError(e);
        }
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) completer.completeError(e);
      },
      codeSent: (id, token) {
        verificationId = id;
        forceResendingToken = token;
        notifyListeners();
        if (!completer.isCompleted) completer.complete();
      },
      codeAutoRetrievalTimeout: (id) {
        verificationId = id;
        notifyListeners();
      },
      timeout: const Duration(seconds: 60),
    );
    await completer.future;
  }

  Future<void> verifyPhoneOtp(String smsCode) async {
    _ensureReady();
    final id = verificationId;
    if (id == null || id.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-verification-id',
        message: 'Request an OTP first.',
      );
    }
    final credential = PhoneAuthProvider.credential(verificationId: id, smsCode: smsCode.trim());
    await FirebaseAuth.instance.signInWithCredential(credential);
  }

  Future<void> signInWithEmail({required String email, required String password}) async {
    _ensureReady();
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> createAccountWithEmail({required String email, required String password}) async {
    _ensureReady();
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> sendPasswordReset(String email) async {
    _ensureReady();
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signInWithGoogle() async {
    _ensureReady();
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw Exception('Google sign-in did not return an ID token.');
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    await FirebaseAuth.instance.signInWithCredential(credential);
  }

  Future<void> updateDisplayName(String name) async {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return;
    await u.updateDisplayName(name.trim());
    await u.reload();
    user = FirebaseAuth.instance.currentUser;
    notifyListeners();
  }

  Future<void> signOut() async {
    if (firebaseReady) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
      await FirebaseAuth.instance.signOut();
    }
    user = null;
    verificationId = null;
    forceResendingToken = null;
    notifyListeners();
  }

  void _ensureReady() {
    if (!firebaseReady) {
      throw Exception('Firebase is not connected. Rebuild after google-services.json is present.');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

String describeAuthError(Object error) {
  if (error is GoogleSignInException) {
    if (error.code == GoogleSignInExceptionCode.canceled) {
      return 'Sign-in was cancelled.';
    }
    return 'Google sign-in failed. Check your internet and try again.';
  }
  if (error is FirebaseAuthException) {
    final text = switch (error.code) {
      'invalid-email' => 'That email address is not valid.',
      'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Incorrect email or password.',
      'email-already-in-use' => 'An account with this email already exists. Try Sign in instead.',
      'weak-password' => 'Choose a stronger password (at least 6 characters).',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      'network-request-failed' => 'No internet connection. Check your network and try again.',
      'operation-not-allowed' => 'This sign-in method is switched off in Firebase Console.',
      'invalid-verification-code' => 'Wrong OTP. Check the SMS and try again.',
      'invalid-phone-number' => 'Enter a valid phone number with country code.',
      'session-expired' || 'code-expired' => 'OTP expired. Request a new one.',
      'missing-client-identifier' => 'Phone auth needs a SHA-1 fingerprint on this Android app in Firebase.',
      'quota-exceeded' => 'SMS quota exceeded for today. Try email sign-in, or retry tomorrow.',
      'user-disabled' => 'This account has been disabled.',
      _ => error.message ?? 'Authentication failed.',
    };
    return text;
  }
  return error.toString().replaceFirst('Exception: ', '');
}
