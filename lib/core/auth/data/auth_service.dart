import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:zero_smoke/core/database/isar_service.dart';
import 'package:zero_smoke/core/services/notification_service.dart';
import 'package:zero_smoke/core/services/preferences_service.dart';
import 'package:zero_smoke/core/utils/app_logger.dart';

final Provider<AuthService> authServiceProvider = Provider<AuthService>((Ref ref) => AuthService());

final StreamProvider<User?> authStateProvider = StreamProvider<User?>((Ref ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInAnonymously() async {
    return await _auth.signInAnonymously();
  }

  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e, stack) {
      AppLogger.error('Email login error', error: e, stackTrace: stack, tag: 'Auth');
      rethrow;
    }
  }

  Future<UserCredential?> signUpWithEmail(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e, stack) {
      AppLogger.error('Email signup error', error: e, stackTrace: stack, tag: 'Auth');
      rethrow;
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    } catch (e, stack) {
      AppLogger.error('Google auth error', error: e, stackTrace: stack, tag: 'Auth');
      rethrow;
    }
  }

  /// Sign in with Apple using FirebaseAuth native AppleAuthProvider (Apple Guideline 4.8).
  Future<UserCredential?> signInWithApple() async {
    try {
      final AppleAuthProvider appleProvider = AppleAuthProvider()
        ..addScope('email')
        ..addScope('name');
      return await _auth.signInWithProvider(appleProvider);
    } catch (e, stack) {
      AppLogger.error('Apple auth error', error: e, stackTrace: stack, tag: 'Auth');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> updatePassword(String newPassword) async {
    await _auth.currentUser?.updatePassword(newPassword);
  }

  /// Complete account & data deletion compliant with Apple 5.1.1(v) and Google Play User Data Policy.
  /// Deletes Firestore user document, cancels local notifications, clears Isar & local preferences,
  /// and deletes the Firebase Auth account.
  Future<void> deleteAccount({
    IsarService? isarService,
    PreferencesService? preferencesService,
  }) async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    final String uid = user.uid;

    // 1. Delete user data in Firestore (best-effort before auth deletion while still authenticated)
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();
    } catch (e, stack) {
      AppLogger.error('Firestore user deletion warning', error: e, stackTrace: stack, tag: 'Auth');
    }

    // 2. Delete Firebase Auth account first so `requires-recent-login` aborts before wiping local state
    await user.delete();

    // 3. Cancel scheduled local notifications
    await NotificationService.cancelDailyMoodNotifications();
    await NotificationService.cancelCrisisHourNotifications();

    // 4. Clear local Isar database & SharedPreferences / SecureStorage
    if (isarService != null) {
      try {
        await isarService.clearAllData();
      } catch (e, stack) {
        AppLogger.error('Isar clearAllData warning', error: e, stackTrace: stack, tag: 'Auth');
      }
    }
    if (preferencesService != null) {
      await preferencesService.clearAll();
    }

    await _googleSignIn.signOut();
  }
}
