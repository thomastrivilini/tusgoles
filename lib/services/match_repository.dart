import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/match_entry.dart';

class MatchRepository {
  MatchRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('matches');

  Stream<List<MatchEntry>> watchMatches(String userId) {
    return _collection
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MatchEntry.fromFirestore(doc))
            .toList());
  }

  Future<void> addMatch(MatchEntry entry) async {
    await _collection.add(entry.toFirestore());
  }

  Future<void> updateMatch(MatchEntry entry) async {
    await _collection.doc(entry.id).update(entry.toFirestore());
  }

  Future<void> deleteMatch(String id) async {
    await _collection.doc(id).delete();
  }

  Future<void> deleteAllMatches(String userId) async {
    final snapshot = await _collection.where('userId', isEqualTo: userId).get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
