import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:famflow/features/auth/data/auth_repository.dart';
import 'package:famflow/features/family/data/family_repository.dart';
import 'package:famflow/features/family/domain/family.dart';
import 'package:uuid/uuid.dart';

class FirebaseFamilyRepository implements FamilyRepository {
  FirebaseFamilyRepository({FirebaseFirestore? firestore, required AuthRepository authRepository})
      : _db = firestore ?? FirebaseFirestore.instance, 
      _authRepository = authRepository;

  final FirebaseFirestore _db;
  final AuthRepository _authRepository;

  CollectionReference<Map<String, dynamic>> get _familiesCollection => _db.collection('families');
  CollectionReference<Map<String, dynamic>> get _usersCollection => _db.collection('users');

  @override
  Future<void> createFamily({
    required String name,
    required String createdBy,
    required String relationshipLabel,
    required String role,
  }) async {
    final user = _authRepository.currentUser;
    final familyId = const Uuid().v4();
    final inviteCode = const Uuid().v4().substring(0, 6).toUpperCase();

    final doc = _familiesCollection.doc(familyId);
    final family = Family(
      id: familyId,
      name: name, 
      createdBy: createdBy, 
      inviteCode: inviteCode,
      createdAt: FieldValue.serverTimestamp()
    );
    await doc.set(family.toJson());

    var familyMember = FamilyMember(
      userId: user!.uid,
      role: role,
      relationshipLabel: relationshipLabel,
      joinedAt: FieldValue.serverTimestamp()
    );

    await _familiesCollection.doc(familyId).collection("members")
      .doc(user.uid)
      .set(familyMember.toJson());

    await _usersCollection.doc(user.uid).update({
      'family_ids': FieldValue.arrayUnion([familyId]),
    });
  }

  @override
  Future<void> joinFamily({
    required String inviteCode,
    required String joinedBy,
    required String role,
    required String relationshipLabel,
  }) async {
    final user = _authRepository.currentUser!;
    final query = await _familiesCollection.where('invite_code', isEqualTo: inviteCode)
      .get();

    if (query.docs.isEmpty) throw Exception('Invalid invite code');
    final familyDoc = query.docs.first;
    final familyId = familyDoc.id;

    await _familiesCollection.doc(familyId).collection("members")
      .doc(user.uid)
      .set(FamilyMember(
        userId: user.uid, 
        role: role, 
        relationshipLabel: relationshipLabel,
        joinedAt: FieldValue.serverTimestamp()
      ).toJson());

    await _usersCollection.doc(user.uid).update({
      'family_ids': FieldValue.arrayUnion([familyId]),
    });
  }

  @override
  Future<List<Family>> getFamilies({
    required String userId,
  }) async {
    final user = _authRepository.currentUser;
    final userDoc = await _usersCollection.doc(user!.uid).get();
    List familyIds = userDoc.data()?['family_ids'] ?? [];
    List<Family> families = [];
    for (var familyId in familyIds) {
      final familyDoc = await _familiesCollection.doc(familyId).get();
      families.add(Family.fromJson(familyDoc.data() ?? {}, familyId));
    }
    return families;
  }



  @override
  Future<List<FamilyMember>> getFamilyMembers({
    required String familyId,
    required String userId,
  }) async {
    final membersSnapshot = await _familiesCollection
      .doc(familyId)
      .collection("members")
      .get();

    List<FamilyMember> members = [];

    for (var member in membersSnapshot.docs) {
      String userId = member.id;
      String role = member['role'];

      final userDoc = await _usersCollection.doc(userId).get();
      final userData = userDoc.data();

      if(userData != null) {
        members.add(FamilyMember(
          userId: userId,
          role: role,
          name: userData['display_name'],
          photoUrl: userData['photo_url'],
          email: userData['email'],
          joinedAt: member['joined_at'],
        ));
      }
    }

    return members;
  }
}