import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/set_password_screen.dart';
import '../../features/community/create_post_screen.dart';
import '../../features/community/post_detail_screen.dart';
import '../../features/info/about_screen.dart';
import '../../features/info/privacy_policy_screen.dart';
import '../../features/info/terms_and_conditions_screen.dart';
import '../../features/library/exercise_library_screen.dart';
import '../../features/onboarding/position_quiz_screen.dart';
import '../../features/onboarding/position_selection_screen.dart';
import '../../features/onboarding/training_format_selection_screen.dart';
import '../../features/onboarding/training_level_selection_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/training_circle_screen.dart';
import '../../features/profile/user_profile_screen.dart';
import '../../features/shared/bottom_nav_shell.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/training/exercise_detail_screen.dart';
import '../../features/training/training_day_screen.dart';
import '../../features/training/workout_session_screen.dart';
import '../../providers/admin_session_provider.dart';
import '../../providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  String? adminRedirect(BuildContext context, GoRouterState state) {
    final session = ref.read(adminSessionProvider);
    final isFirestoreAdmin = ref.read(isAdminProvider);
    if (session.isLoading) return null;
    if (session.value == true || isFirestoreAdmin) return null;
    return '/login';
  }

  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding/format',
        builder: (context, state) => TrainingFormatSelectionScreen(
          fromSettings: state.uri.queryParameters['from'] == 'settings',
        ),
      ),
      GoRoute(
        path: '/onboarding/level',
        builder: (context, state) => TrainingLevelSelectionScreen(
          fromSettings: state.uri.queryParameters['from'] == 'settings',
        ),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => PositionSelectionScreen(
          fromSettings: state.uri.queryParameters['from'] == 'settings',
        ),
      ),
      GoRoute(
        path: '/onboarding/position',
        builder: (context, state) => PositionSelectionScreen(
          fromSettings: state.uri.queryParameters['from'] == 'settings',
        ),
      ),
      GoRoute(
        path: '/position-quiz',
        builder: (context, state) => PositionQuizScreen(
          fromSettings: state.uri.queryParameters['from'] == 'settings',
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/set-password',
        builder: (_, __) => const SetPasswordScreen(),
      ),
      GoRoute(
        path: '/admin',
        redirect: adminRedirect,
        builder: (_, __) => const AdminDashboardScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => const BottomNavShell(),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/program',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/community',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/settings',
            builder: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      GoRoute(
        path: '/library',
        builder: (_, __) => const ExerciseLibraryScreen(),
      ),
      GoRoute(
        path: '/training/:day',
        builder: (context, state) {
          final day = int.tryParse(state.pathParameters['day'] ?? '1') ?? 1;
          return TrainingDayScreen(dayNumber: day);
        },
      ),
      GoRoute(
        path: '/training/:day/workout',
        builder: (context, state) {
          final day = int.tryParse(state.pathParameters['day'] ?? '1') ?? 1;
          return WorkoutSessionScreen(dayNumber: day);
        },
      ),
      GoRoute(
        path: '/exercise/:exerciseId',
        builder: (context, state) {
          final id = state.pathParameters['exerciseId'] ?? '';
          return ExerciseDetailScreen(exerciseId: id);
        },
      ),
      GoRoute(
        path: '/post/:id',
        builder: (context, state) {
          return PostDetailScreen(postId: state.pathParameters['id']!);
        },
      ),
      GoRoute(
        path: '/create-post',
        builder: (_, __) => const CreatePostScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => EditProfileScreen(
          setupPhoto: state.uri.queryParameters['setup'] == '1',
        ),
      ),
      GoRoute(
        path: '/user/:uid',
        builder: (context, state) => UserProfileScreen(
          uid: state.pathParameters['uid']!,
        ),
      ),
      GoRoute(
        path: '/user/:uid/circle',
        builder: (context, state) => TrainingCircleScreen(
          uid: state.pathParameters['uid']!,
          initialTab: state.uri.queryParameters['tab'] ?? 'followers',
        ),
      ),
      GoRoute(
        path: '/about',
        builder: (_, __) => const AboutScreen(),
      ),
      GoRoute(
        path: '/privacy-policy',
        builder: (_, __) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/terms',
        builder: (_, __) => const TermsAndConditionsScreen(),
      ),
    ],
  );
});
