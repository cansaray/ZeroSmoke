import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/dashboard/domain/models/user_stats.dart';
import '../settings/domain/models/settings_model.dart';
import '../auth/domain/models/user_model.dart';

final Provider<FirestoreService> firestoreServiceProvider =
    Provider<FirestoreService>((Ref ref) => FirestoreService());

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> uploadData(String uid, String collection, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).collection(collection).doc('data').set(<String, dynamic>{
      ...data,
      'serverUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveSettingsModel(String uid, SettingsModel settings) async {
    await _db.collection('users').doc(uid).collection('settings').doc('current').set(<String, dynamic>{
      ...settings.toMap(),
      'serverUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveUserStats(String uid, UserStats stats) async {
    await _db.collection('users').doc(uid).collection('stats').doc('current').set(<String, dynamic>{
      ...stats.toMap(),
      'serverUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveUserModel(String uid, UserModel user) async {
    await _db.collection('users').doc(uid).set(
      <String, dynamic>{
        ...user.toMap(),
        'serverUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<SettingsModel?> getSettingsModel(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc =
        await _db.collection('users').doc(uid).collection('settings').doc('current').get();
    final Map<String, dynamic>? data = doc.data();
    if (doc.exists && data != null) return SettingsModel.fromMap(data);
    return null;
  }

  Future<UserStats?> getUserStats(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc =
        await _db.collection('users').doc(uid).collection('stats').doc('current').get();
    final Map<String, dynamic>? data = doc.data();
    if (doc.exists && data != null) return UserStats.fromMap(data);
    return null;
  }

  Future<UserModel?> getUserModel(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _db.collection('users').doc(uid).get();
    final Map<String, dynamic>? data = doc.data();
    if (doc.exists && data != null) return UserModel.fromMap(data);
    return null;
  }
}
