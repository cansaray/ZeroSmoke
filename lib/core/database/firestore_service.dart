import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/dashboard/domain/models/tree_model.dart';
import '../../features/dashboard/domain/models/user_stats.dart';
import '../settings/domain/models/settings_model.dart';
import '../auth/domain/models/user_model.dart';

final Provider<FirestoreService> firestoreServiceProvider = Provider<FirestoreService>((ProviderRef<FirestoreService> ref) => FirestoreService());

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Generic upload method
  Future<void> uploadData(String uid, String collection, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).collection(collection).doc('data').set(data);
  }

  // Specific methods for models
  Future<void> saveTreeModel(String uid, TreeModel tree) async {
    await _db.collection('users').doc(uid).collection('tree').doc('current').set(tree.toMap());
  }

  Future<void> saveSettingsModel(String uid, SettingsModel settings) async {
    await _db.collection('users').doc(uid).collection('settings').doc('current').set(settings.toMap());
  }

  Future<void> saveUserStats(String uid, UserStats stats) async {
    await _db.collection('users').doc(uid).collection('stats').doc('current').set(stats.toMap());
  }

  Future<void> saveUserModel(String uid, UserModel user) async {
    await _db.collection('users').doc(uid).set(user.toMap(), SetOptions(merge: true));
  }

  // Fetching methods
  Future<TreeModel?> getTreeModel(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _db.collection('users').doc(uid).collection('tree').doc('current').get();
    if (doc.exists) return TreeModel.fromMap(doc.data()!);
    return null;
  }

  Future<SettingsModel?> getSettingsModel(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _db.collection('users').doc(uid).collection('settings').doc('current').get();
    if (doc.exists) return SettingsModel.fromMap(doc.data()!);
    return null;
  }

  Future<UserStats?> getUserStats(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _db.collection('users').doc(uid).collection('stats').doc('current').get();
    if (doc.exists) return UserStats.fromMap(doc.data()!);
    return null;
  }

  Future<UserModel?> getUserModel(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) return UserModel.fromMap(doc.data()!);
    return null;
  }
}
