import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../firebase_options.dart';

class GoogleAuthResult {
  final bool isSuccess;
  final bool isCancelled;
  final bool isUnavailable;
  final String? fullName;
  final String? email;
  final String? message;

  const GoogleAuthResult({
    this.isSuccess = false,
    this.isCancelled = false,
    this.isUnavailable = false,
    this.fullName,
    this.email,
    this.message,
  });
}

class GoogleAuthService {
  GoogleAuthService._();

  static const String webClientId =
      '651807707975-rm0ok9tdeme8nkf0umrka7enq69fcbsb.apps.googleusercontent.com';

  static bool _firebaseReady = false;
  static bool _googleInitialized = false;

  static bool get isFirebaseReady => _firebaseReady;

  static Future<void> ensureFirebaseInitialized() async {
    if (_firebaseReady) return;
    if (Firebase.apps.isNotEmpty) {
      _firebaseReady = true;
      return;
    }
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _firebaseReady = true;
    } catch (e) {
      _firebaseReady = false;
      debugPrint('Firebase init dilewati/gagal: $e');
    }
  }

  static Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: webClientId,
    );
    _googleInitialized = true;
  }

  static Future<GoogleAuthResult> signIn() async {
    if (kIsWeb) {
      if (!_firebaseReady) {
        await ensureFirebaseInitialized();
      }
      if (!_firebaseReady) {
        return const GoogleAuthResult(
          isUnavailable: true,
          message:
              'Firebase Web belum dikonfigurasi (belum ada firebase_options.dart).',
        );
      }
      try {
        final provider = GoogleAuthProvider();
        final cred = await FirebaseAuth.instance.signInWithPopup(provider);
        final user = cred.user;
        if (user == null || user.email == null) {
          return const GoogleAuthResult(
            message: 'Akun Google tidak mengembalikan alamat email.',
          );
        }
        return GoogleAuthResult(
          isSuccess: true,
          fullName: user.displayName ?? user.email!.split('@').first,
          email: user.email!,
        );
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' ||
            e.code == 'cancelled-popup-request') {
          return const GoogleAuthResult(isCancelled: true);
        }
        return GoogleAuthResult(
          message: e.message ?? 'Login Google Web gagal (${e.code}).',
        );
      } catch (e) {
        return GoogleAuthResult(
          message: 'Login Google Web gagal: $e',
        );
      }
    }

    // Android / Mobile flow using google_sign_in v7 + FirebaseAuth
    await ensureFirebaseInitialized();
    if (!_firebaseReady) {
      return const GoogleAuthResult(
        isUnavailable: true,
        message: 'Firebase belum siap di perangkat ini.',
      );
    }

    try {
      await _ensureGoogleInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        return const GoogleAuthResult(
          isUnavailable: true,
          message: 'Platform ini belum mendukung Google Sign-In interaktif.',
        );
      }

      final GoogleSignInAccount googleUser =
          await GoogleSignIn.instance.authenticate();

      final String? idToken = googleUser.authentication.idToken;
      if (idToken != null) {
        final credential = GoogleAuthProvider.credential(idToken: idToken);
        await FirebaseAuth.instance.signInWithCredential(credential);
      }

      return GoogleAuthResult(
        isSuccess: true,
        fullName: googleUser.displayName ?? googleUser.email.split('@').first,
        email: googleUser.email,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const GoogleAuthResult(isCancelled: true);
      }
      return GoogleAuthResult(
        message: 'Google Sign-In gagal: ${e.description ?? e.code.name}',
      );
    } catch (e) {
      return GoogleAuthResult(
        message: 'Google Sign-In gagal: $e',
      );
    }
  }

  static Future<void> signOut() async {
    if (!_firebaseReady) return;
    try {
      if (!kIsWeb && _googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      debugPrint('Sign out Google dilewati: $e');
    }
  }
}
