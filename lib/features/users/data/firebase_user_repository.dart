import 'package:cloud_firestore/cloud_firestore.dart';

import 'user_repository.dart';

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<void> createIfMissing({
    required String uid,
    required String email,
    required String displayName,
    String? photoUrl,
  }) async {
    final doc = _db.collection('users').doc(uid);
    final snap = await doc.get();
    if (snap.exists) return;

    await doc.set({
      'created_time': FieldValue.serverTimestamp(),
      'display_name': displayName,
      'email': email,
      'photo_url': photoUrl,
      'uid': uid,
      'family_ids': <String>[]      
    });
  }
}

