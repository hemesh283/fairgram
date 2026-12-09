import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/issue/new_job_screen.dart';
import '../features/jobs/jeweller_home_screen.dart';
import '../features/jobs/job_timeline_screen.dart';
import '../features/karigar/karigar_home_screen.dart';
import '../features/login/login_screen.dart';
import '../features/reconcile/reconcile_screen.dart';
import '../features/returns/return_screen.dart';

/// Every screen's address. Use these instead of typing paths by hand.
/// Frozen after task H1: change only if Hemesh and Karthik both agree.
///
/// Go to a job's screens with the helpers, for example
/// `context.go(AppRoutes.jobTimelinePath(job.id))`.
abstract final class AppRoutes {
  static const login = '/';
  static const jewellerHome = '/jeweller';
  static const newJob = '/jeweller/new-job';
  static const karigarHome = '/karigar';
  static const jobTimeline = '/job/:id';
  static const jobReturn = '/job/:id/return';
  static const jobReconcile = '/job/:id/reconcile';

  static String jobTimelinePath(String jobId) => '/job/$jobId';
  static String jobReturnPath(String jobId) => '/job/$jobId/return';
  static String jobReconcilePath(String jobId) => '/job/$jobId/reconcile';
}

/// The app's navigation map, shared through Riverpod so any part of the app
/// (and tests) can reach the same router.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.login,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.jewellerHome,
        builder: (context, state) => const JewellerHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.newJob,
        builder: (context, state) => const NewJobScreen(),
      ),
      GoRoute(
        path: AppRoutes.karigarHome,
        builder: (context, state) => const KarigarHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.jobTimeline,
        builder: (context, state) =>
            JobTimelineScreen(jobId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.jobReturn,
        builder: (context, state) =>
            ReturnScreen(jobId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.jobReconcile,
        builder: (context, state) =>
            ReconcileScreen(jobId: state.pathParameters['id']!),
      ),
    ],
  );
});
