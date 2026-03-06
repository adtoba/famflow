import 'package:famflow/features/auth/ui/auth_page.dart';
import 'package:famflow/features/auth/ui/sign_up_page.dart';
import 'package:famflow/features/family/ui/join_family_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: "/auth",
    routes: [
      GoRoute(
        path: "/auth",
        builder: (context, state) => const AuthPage()
      ),
      GoRoute(
        path: "/signup",
        builder: (context, state) => const SignUpPage()
      ),
      GoRoute(
        path: "/family",
        builder: (context, state) => const JoinFamilyPage(),
      )
    ],
  );
});