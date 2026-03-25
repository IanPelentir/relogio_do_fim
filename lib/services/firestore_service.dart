import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  Future<void> toggleFavorite(String uid, String eventId, bool isAdding) async {
    final userRef = _db.collection('users').doc(uid);
    if (isAdding) {
      await userRef.update({
        'favoriteEventIds': FieldValue.arrayUnion([eventId])
      });
    } else {
      await userRef.update({
        'favoriteEventIds': FieldValue.arrayRemove([eventId])
      });
    }
  }

  Stream<UserModel?> streamUser(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }
}
