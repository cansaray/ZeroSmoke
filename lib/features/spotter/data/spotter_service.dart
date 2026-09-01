import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<SpotterService> spotterServiceProvider = Provider((ProviderRef<Object?> ref) => SpotterService());

class SpotterService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Generates a unique 6-digit invite code and stores it in Firestore.
  Future<String> generateInviteCode(String uid) async {
    final Random random = Random();
    String code;
    bool exists = true;
    
    // Attempt to generate a unique code (unlikely to collide at 1M combinations for small scale)
    int attempts = 0;
    do {
      code = (random.nextInt(900000) + 100000).toString();
      final DocumentSnapshot<Map<String, dynamic>> doc = await _db.collection('spotter_invites').doc(code).get();
      exists = doc.exists;
      attempts++;
    } while (exists && attempts < 5);

    if (exists) throw Exception("Failed to generate a unique invite code. Try again.");

    await _db.collection('spotter_invites').doc(code).set(<String, dynamic>{
      'creatorId': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(DateTime.now().add(const Duration(hours: 24))),
    });

    return code;
  }

  /// Links two users using an invite code.
  Future<void> joinPartner(String code, String jointerUid) async {
    final DocumentSnapshot<Map<String, dynamic>> inviteDoc = await _db.collection('spotter_invites').doc(code).get();
    
    if (!inviteDoc.exists) {
      throw Exception("Geçersiz veya süresi dolmuş davet kodu.");
    }

    final Map<String, dynamic> data = inviteDoc.data()!;
    final String creatorId = data['creatorId'] as String;
    
    if (creatorId == jointerUid) {
      throw Exception("Kendi kodunuzu kullanamazsınız.");
    }

    // Atomic transaction to link both partners and delete the invite
    await _db.runTransaction((Transaction transaction) async {
      final DocumentReference<Map<String, dynamic>> creatorRef = _db.collection('users').doc(creatorId);
      final DocumentReference<Map<String, dynamic>> jointerRef = _db.collection('users').doc(jointerUid);

      transaction.update(creatorRef, <String, dynamic>{'partnerId': jointerUid});
      transaction.update(jointerRef, <String, dynamic>{'partnerId': creatorId});
      transaction.delete(inviteDoc.reference);
    });
  }

  /// Updates the user's live status for their partner to see.
  Future<void> updateStatus(String uid, {bool? isCrisis, DateTime? lastRelapse}) async {
    final Map<String, dynamic> updates = <String, dynamic>{
      'lastUpdate': FieldValue.serverTimestamp(),
    };
    if (isCrisis != null) updates['isCrisis'] = isCrisis;
    if (lastRelapse != null) updates['lastRelapse'] = Timestamp.fromDate(lastRelapse);

    await _db.collection('users').doc(uid).collection('live_status').doc('current').set(
      updates,
      SetOptions(merge: true),
    );
  }

  /// Listens to the partner's status in real-time.
  Stream<Map<String, dynamic>?> watchPartnerStatus(String? partnerId) {
    if (partnerId == null || partnerId.isEmpty) return Stream.value(null);
    
    return _db
        .collection('users')
        .doc(partnerId)
        .collection('live_status')
        .doc('current')
        .snapshots()
        .map((DocumentSnapshot<Map<String, dynamic>> doc) => doc.data());
  }

  /// Helper to get the partner UID from user document
  Future<String?> getPartnerId(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return doc.data()?['partnerId'] as String?;
    }
    return null;
  }
}
