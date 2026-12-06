import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase persistence boundary. Callers can keep their demo implementation
/// when [isConfigured] is false.
class FirestoreService {
  final FirebaseFirestore? _db;
  FirestoreService({FirebaseFirestore? db}) : _db = db;

  bool get isConfigured => Firebase.apps.isNotEmpty;
  FirebaseFirestore get _firestore => _db ?? FirebaseFirestore.instance;
  String get _uid =>
      FirebaseAuth.instance.currentUser?.uid ??
      (throw StateError('Sign in is required for this operation.'));

  Stream<List<Map<String, dynamic>>> watchListings({String? category}) {
    Query<Map<String, dynamic>> query = _firestore.collection('waste_listings');
    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => {...doc.data(), 'listingId': doc.id})
          .toList(growable: false),
    );
  }

  Future<String> createListing(Map<String, dynamic> values) async {
    final id = _firestore.collection('waste_listings').doc().id;
    await _firestore.collection('waste_listings').doc(id).set({
      ...values,
      'listingId': id,
      'ownerId': _uid,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'active',
    });
    return id;
  }

  Future<void> updateListing(String id, Map<String, dynamic> values) =>
      _firestore.collection('waste_listings').doc(id).update(values);

  Future<void> deleteListing(String id) =>
      _firestore.collection('waste_listings').doc(id).delete();

  Future<String> requestExchange({
    required String listingId,
    required String sellerId,
    required double quantity,
  }) async {
    final id = _firestore.collection('transactions').doc().id;
    await _firestore.collection('transactions').doc(id).set({
      'transactionId': id,
      'listingId': listingId,
      'sellerId': sellerId,
      'buyerId': _uid,
      'quantity': quantity,
      'status': 'Pending',
      'timeline': [
        {'status': 'Pending', 'at': Timestamp.now()},
      ],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return id;
  }

  Future<void> updateTransactionStatus(
    String id,
    String status, {
    required List<String> allowedFrom,
  }) async {
    final ref = _firestore.collection('transactions').doc(id);
    await _firestore.runTransaction((tx) async {
      final snapshot = await tx.get(ref);
      if (!snapshot.exists) throw StateError('Transaction no longer exists.');
      final current = snapshot.data()!;
      if (current['sellerId'] != _uid && current['buyerId'] != _uid) {
        throw StateError('You are not a party to this transaction.');
      }
      if (!allowedFrom.contains(current['status'])) {
        throw StateError('This status transition is not allowed.');
      }
      tx.update(ref, {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
        'timeline': FieldValue.arrayUnion([
          {'status': status, 'at': Timestamp.now()},
        ]),
      });
    });
  }

  Future<void> toggleSavedListing(
    String listingId, {
    required bool saved,
  }) async {
    final ref = _firestore
        .collection('saved_listings')
        .doc(_uid)
        .collection('items')
        .doc(listingId);
    if (saved) {
      await ref.set({
        'listingId': listingId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.delete();
    }
  }
}
