import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/jobs/jeweller_home_screen.dart';
import '../features/karigar/karigar_home_screen.dart';
import '../features/login/login_screen.dart';

/// Every screen's address. Use these instead of typing paths by hand.
abstract final class AppRoutes {
  static const login = '/';
  static const jewellerHome = '/jeweller';
  static const karigarHome = '/karigar';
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
        path: AppRoutes.karigarHome,
        builder: (context, state) => const KarigarHomeScreen(),
      ),
    ],
  );
});
