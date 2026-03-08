import 'package:famflow/app/providers.dart';
import 'package:famflow/features/auth/ui/auth_page.dart';
import 'package:famflow/features/auth/ui/sign_up_page.dart';
import 'package:famflow/features/calendar/ui/calendar_page.dart';
import 'package:famflow/features/children/ui/children_page.dart';
import 'package:famflow/features/children/ui/child_detail_page.dart';
import 'package:famflow/features/dashboard/ui/dashboard_shell.dart';
import 'package:famflow/features/dashboard/ui/home_page.dart';
import 'package:famflow/features/family/ui/join_family_page.dart';
import 'package:famflow/features/events/ui/event_page.dart';
import 'package:famflow/features/settings/ui/settings_page.dart';
import 'package:famflow/features/splash/ui/splash_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.watch(authStateProvider);
  final auth = authAsync.valueOrNull;
  final shared = ref.watch(sharedMediaProvider);

  return GoRouter(
    initialLocation: "/splash",
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isAuth = location == '/auth';
      final isSignUp = location == '/signup';
      final isSplash = location == '/splash';
      final isNewEvent = location == '/event/new';

      if (authAsync.isLoading) {
        return isSplash ? null : "/splash";
      }

      // Once auth is resolved, splash should never be the final stop.
      if (auth == null) {
        if (isSplash) return "/auth";
        return (isAuth || isSignUp) ? null : "/auth";
      }

      // If the user is authed and we have a pending share, take them to event creation.
      if (shared.isNotEmpty && !isNewEvent) return "/event/new";

      if (isSplash || isAuth || isSignUp) return "/home";
      return null;
    },
    routes: [
      GoRoute(
        path: "/splash",
        builder: (context, state) => const SplashPage(),
      ),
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
      ),
      GoRoute(
        path: "/event/new",
        builder: (context, state) => const EventPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) {
          return DashboardShell(navigationShell: shell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/home",
                builder: (context, state) => const HomePage(),
              ),
            ]
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/calendar",
                builder: (context, state) => const CalendarPage(),
              ),
            ]
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/children",
                builder: (context, state) => const ChildrenPage()               
              ),
            ]
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/settings",
                builder: (context, state) => const SettingsPage(),
              ),
            ]
          ),
        ],
      ),
      GoRoute(
        path: "/children/:childId",
        builder: (context, state) {
          final childId = state.pathParameters['childId']!;
          return ChildDetailPage(childId: childId);
        },
      ),
    ],
  );
});