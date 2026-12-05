import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../firebase_options.dart';

class AuthProfileSnapshot {
  const AuthProfileSnapshot({this.name = '', this.email = '', this.photoUrl = '', this.phone = ''});
  final String name;
  final String email;
  final String photoUrl;
  final String phone;
}

/// Firebase-backed auth for phone OTP, email/password, and Google.
class AuthService extends ChangeNotifier {
  bool initialized = false;
  bool firebaseReady = false;
  User? user;
  String? verificationId;
  int? forceResendingToken;
  StreamSubscription<User?>? _sub;

  bool get isSignedIn => user != null;

  AuthProfileSnapshot get profileSnapshot {
    final u = user;
    if (u == null) return const AuthProfileSnapshot();
    final digits = (u.phoneNumber ?? '').replaceAll(RegExp(r'\D'), '');
    return AuthProfileSnapshot(
      name: u.displayName?.trim() ?? '',
      email: u.email?.trim() ?? '',
      photoUrl: u.photoURL?.trim() ?? '',
      phone: digits.length >= 10 ? digits.substring(digits.length - 10) : '',
    );
  }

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
    await _refreshUser();
  }

  Future<void> signInWithEmail({required String email, required String password}) async {
    _ensureReady();
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _refreshUser();
  }

  Future<void> createAccountWithEmail({required String email, required String password}) async {
    _ensureReady();
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _refreshUser();
  }

  Future<void> sendPasswordReset(String email) async {
    _ensureReady();
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  }

  /// Signs in with Google and returns name/email/photo from Google + Firebase.
  Future<AuthProfileSnapshot> signInWithGoogle() async {
    _ensureReady();
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw Exception('Google sign-in did not return an ID token.');
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final result = await FirebaseAuth.instance.signInWithCredential(credential);
    await result.user?.reload();
    user = FirebaseAuth.instance.currentUser;
    notifyListeners();

    final snap = AuthProfileSnapshot(
      name: (user?.displayName?.trim().isNotEmpty == true)
          ? user!.displayName!.trim()
          : (account.displayName?.trim() ?? ''),
      email: (user?.email?.trim().isNotEmpty == true) ? user!.email!.trim() : account.email,
      photoUrl: (user?.photoURL?.trim().isNotEmpty == true)
          ? user!.photoURL!.trim()
          : (account.photoUrl ?? ''),
      phone: profileSnapshot.phone,
    );

    // Persist Google name/photo onto Firebase when missing.
    try {
      if ((user?.displayName == null || user!.displayName!.trim().isEmpty) && snap.name.isNotEmpty) {
        await user!.updateDisplayName(snap.name);
      }
      if ((user?.photoURL == null || user!.photoURL!.trim().isEmpty) && snap.photoUrl.isNotEmpty) {
        await user!.updatePhotoURL(snap.photoUrl);
      }
      await user?.reload();
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {}
    notifyListeners();
    return AuthProfileSnapshot(
      name: snap.name.isNotEmpty ? snap.name : (user?.displayName?.trim() ?? ''),
      email: snap.email.isNotEmpty ? snap.email : (user?.email?.trim() ?? ''),
      photoUrl: snap.photoUrl.isNotEmpty ? snap.photoUrl : (user?.photoURL?.trim() ?? ''),
      phone: profileSnapshot.phone,
    );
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

  Future<void> _refreshUser() async {
    await FirebaseAuth.instance.currentUser?.reload();
    user = FirebaseAuth.instance.currentUser;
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
      'operation-not-allowed' =>
          'Phone OTP is not enabled. Firebase Console → Authentication → Sign-in method → enable Phone. Or use Google / Email for now.',
      'invalid-verification-code' => 'Wrong OTP. Check the SMS and try again.',
      'invalid-phone-number' => 'Enter a valid phone number with country code.',
      'session-expired' || 'code-expired' => 'OTP expired. Request a new one.',
      'missing-client-identifier' || 'missing-app-credential' =>
          'Phone OTP needs this app’s SHA-1 in Firebase (Project settings → Your apps → Add fingerprint). Use Google sign-in until then.',
      'quota-exceeded' => 'SMS quota exceeded for today. Try Google or email sign-in, or retry tomorrow.',
      'user-disabled' => 'This account has been disabled.',
      'app-not-authorized' =>
          'This Android build is not authorized for Phone OTP. Add the debug/release SHA-1 in Firebase, or use Google sign-in.',
      _ => error.message?.contains('PHONE') == true || (error.message?.toLowerCase().contains('not enabled') ?? false)
          ? 'Phone OTP is not enabled in Firebase Console (Authentication → Sign-in method → Phone). Use Google or Email instead.'
          : (error.message ?? 'Authentication failed.'),
    };
    return text;
  }
  return error.toString().replaceFirst('Exception: ', '');
}
