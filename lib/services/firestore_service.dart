import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/firestore_paths.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> setUser(String uid, Map<String, dynamic> data) async {
    if (uid.isEmpty) return;
    await _db.doc(FirestorePaths.userDoc(uid)).set(data, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> userStream(String uid) {
    if (uid.isEmpty) return Stream.empty();
    return _db.doc(FirestorePaths.userDoc(uid)).snapshots();
  }

  CollectionReference<Map<String, dynamic>> habitsCol(String uid) {
    if (uid.isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }
    return _db.collection(FirestorePaths.habitsCol(uid));
  }

  Future<void> addHabit(String uid, Map<String, dynamic> data) async {
    if (uid.isEmpty) return;
    await habitsCol(uid).add(data);
  }

  Future<void> updateHabit(String uid, String habitId, Map<String, dynamic> data) async {
    if (uid.isEmpty || habitId.isEmpty) return;
    await _db.doc(FirestorePaths.habitDoc(uid, habitId)).update(data);
  }

  Future<void> deleteHabit(String uid, String habitId) async {
    if (uid.isEmpty || habitId.isEmpty) return;
    await _db.doc(FirestorePaths.habitDoc(uid, habitId)).delete();
  }

  CollectionReference<Map<String, dynamic>> favoriteQuotesCol(String uid) {
    if (uid.isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }
    return _db.collection(FirestorePaths.favoritesQuotesCol(uid));
  }

  Future<void> saveFavoriteQuote(String uid, String quoteId, Map<String, dynamic> data) async {
    if (uid.isEmpty || quoteId.isEmpty) return;
    await _db.doc(FirestorePaths.favoriteQuoteDoc(uid, quoteId)).set(data);
  }

  Future<void> removeFavoriteQuote(String uid, String quoteId) async {
    if (uid.isEmpty || quoteId.isEmpty) return;
    await _db.doc(FirestorePaths.favoriteQuoteDoc(uid, quoteId)).delete();
  }
}
