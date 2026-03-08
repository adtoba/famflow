import 'package:famflow/features/family/domain/family.dart';

abstract class FamilyRepository {
  Future<void> createFamily({
    required String name,
    required String createdBy,
    required String relationshipLabel,
    required String role,
  });

  Future<List<FamilyMember>> getFamilyMembers({
    required String familyId,
    required String userId,
  });

  Future<List<Family>> getFamilies({
    required String userId,
  });

  Future<void> joinFamily({
    required String inviteCode,
    required String joinedBy,
    required String role,
    required String relationshipLabel,
  });
}