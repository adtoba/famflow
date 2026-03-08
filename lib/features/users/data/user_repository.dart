abstract interface class UserRepository {
  Future<void> createIfMissing({
    required String uid,
    required String email,
    required String displayName,
    String? photoUrl,
  });
}

