// lib/services/firebase_auth_service.dart
//
// Phone OTP authentication for CashewAI
// Farmers log in with just their mobile number — no password needed
//
// pubspec.yaml dependencies needed:
//   firebase_core: ^3.3.0
//   firebase_auth: ^5.1.4

import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Current logged-in user
  static User? get currentUser => _auth.currentUser;
  static bool get isLoggedIn => _auth.currentUser != null;
  static String? get currentUserId => _auth.currentUser?.uid;

  // Stream to listen for auth state changes
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Step 1: Send OTP to phone number ─────────────────────────
  // Call this when farmer taps "Send OTP"
  // phoneNumber format: "+919876543210"
  static Future<AuthResult> sendOTP({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      String formattedNumber = phoneNumber.trim();
      if (!formattedNumber.startsWith('+')) {
        formattedNumber = '+91$formattedNumber'; // Default India
      }

      await _auth.verifyPhoneNumber(
        phoneNumber: formattedNumber,
        timeout: const Duration(seconds: 60),

        // Auto-retrieval (Android only — reads SMS automatically)
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
        },

        // SMS sent successfully — show OTP input screen
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
        },

        // Verification failed
        verificationFailed: (FirebaseAuthException e) {
          String message = 'Verification failed';
          if (e.code == 'invalid-phone-number') {
            message = 'Invalid phone number. Use format: +91XXXXXXXXXX';
          } else if (e.code == 'too-many-requests') {
            message = 'Too many attempts. Please try again later.';
          } else if (e.code == 'quota-exceeded') {
            message = 'SMS quota exceeded. Contact support.';
          }
          onError(message);
        },

        // Code auto-retrieval timeout
        codeAutoRetrievalTimeout: (String verificationId) {},
      );

      return AuthResult.success('OTP sent successfully');
    } catch (e) {
      return AuthResult.error('Failed to send OTP: $e');
    }
  }

  // ── Step 2: Verify OTP and sign in ────────────────────────────
  // Call this when farmer enters the 6-digit OTP
  static Future<AuthResult> verifyOTP({
    required String verificationId,
    required String otp,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp.trim(),
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final isNewUser = userCredential.additionalUserInfo?.isNewUser ?? false;
      return AuthResult.success(
        isNewUser ? 'new_user' : 'existing_user',
        user: userCredential.user,
      );
    } on FirebaseAuthException catch (e) {
      String message = 'Invalid OTP';
      if (e.code == 'invalid-verification-code') {
        message = 'Wrong OTP. Please check and try again.';
      } else if (e.code == 'session-expired') {
        message = 'OTP expired. Please request a new one.';
      }
      return AuthResult.error(message);
    } catch (e) {
      return AuthResult.error('Login failed: $e');
    }
  }

  // ── Sign out ──────────────────────────────────────────────────
  static Future<void> signOut() async {
    await _auth.signOut();
  }
}

// Simple result wrapper
class AuthResult {
  final bool success;
  final String message;
  final User? user;

  AuthResult._({required this.success, required this.message, this.user});

  factory AuthResult.success(String message, {User? user}) =>
      AuthResult._(success: true, message: message, user: user);

  factory AuthResult.error(String message) =>
      AuthResult._(success: false, message: message);
}

// ── Usage in LoginScreen ──────────────────────────────────────────
//
// String _verificationId = '';
//
// // When farmer taps "Send OTP":
// await FirebaseAuthService.sendOTP(
//   phoneNumber: _phoneController.text,
//   onCodeSent: (verificationId) {
//     setState(() => _verificationId = verificationId);
//     // Navigate to OTP input screen
//   },
//   onError: (error) => showSnackBar(error),
// );
//
// // When farmer enters OTP and taps "Verify":
// final result = await FirebaseAuthService.verifyOTP(
//   verificationId: _verificationId,
//   otp: _otpController.text,
// );
// if (result.success) {
//   if (result.message == 'new_user') {
//     Navigator.pushNamed(context, '/setup-profile');
//   } else {
//     Navigator.pushNamed(context, '/home');
//   }
// } else {
//   showSnackBar(result.message);
// }
