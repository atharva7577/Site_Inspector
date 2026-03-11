import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/constants/app_constants.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/signup_screen.dart';
import 'features/auth/presentation/profile_screen.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/projects/presentation/project_detail_screen.dart';
import 'features/projects/presentation/projects_screen.dart';
import 'features/site_visit/presentation/plan_viewer_screen.dart';
import 'features/site_visit/presentation/visit_log_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: authState.isAuthenticated
        ? AppConstants.projectsRoute
        : AppConstants.loginRoute,
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == AppConstants.loginRoute ||
          state.matchedLocation == AppConstants.signupRoute;

      // If not authenticated and trying to access protected route
      if (!isAuthenticated && !isAuthRoute) {
        return AppConstants.loginRoute;
      }

      // If authenticated and trying to access auth routes
      if (isAuthenticated && isAuthRoute) {
        return AppConstants.projectsRoute;
      }

      return null;
    },
    routes: [
      // Auth Routes
      GoRoute(
        path: AppConstants.loginRoute,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppConstants.signupRoute,
        builder: (context, state) => const SignupScreen(),
      ),

      // Main Routes
      GoRoute(
        path: AppConstants.projectsRoute,
        builder: (context, state) => const ProjectsScreen(),
      ),
      GoRoute(
        path: AppConstants.visitLogRoute,
        builder: (context, state) => const VisitLogScreen(),
      ),
      GoRoute(
        path: AppConstants.profileRoute,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/project/:id',
        name: 'projectDetail',
        builder: (context, state) {
          final projectId = state.pathParameters['id']!;
          return ProjectDetailScreen(projectId: projectId);
        },
      ),
      GoRoute(
        path: '/sitevisit/:id',
        name: 'siteVisit',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PlanViewerScreen(siteVisitId: id);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              '404 - Page Not Found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              state.matchedLocation,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    ),
  );
});
