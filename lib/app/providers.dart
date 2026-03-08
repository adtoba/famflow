import 'package:famflow/features/auth/data/auth_repository.dart';
import 'package:famflow/features/auth/data/firebase_auth_repository.dart';
import 'package:famflow/features/auth/domain/app_user.dart';
import 'package:famflow/features/family/data/family_repository.dart';
import 'package:famflow/features/family/data/firebase_family_repository.dart';
import 'package:famflow/features/users/data/firebase_user_repository.dart';
import 'package:famflow/features/users/data/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository();
});

final authStateProvider = StreamProvider<AppUser?>((ref) {
  final repository = ref.read(authRepositoryProvider);
  return repository.authStateChanges();
});

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  var authRepository = ref.watch(authRepositoryProvider);
  return FirebaseFamilyRepository(
    authRepository: authRepository,
  );
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return FirestoreUserRepository();
});

/// Holds any pending media shared into the app (until consumed).
final sharedMediaProvider = StateProvider<List<SharedMediaFile>>((ref) => const []);