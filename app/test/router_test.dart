import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/features/issue/new_job_screen.dart';
import 'package:fairgram/features/jobs/jeweller_home_screen.dart';
import 'package:fairgram/features/jobs/job_timeline_screen.dart';
import 'package:fairgram/features/karigar/karigar_home_screen.dart';
import 'package:fairgram/features/login/login_screen.dart';
import 'package:fairgram/features/reconcile/reconcile_screen.dart';
import 'package:fairgram/features/returns/return_screen.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Starts the app and returns its Riverpod container, so a test can reach
/// the router and the repositories the screens use.
Future<ProviderContainer> startApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: FairGramApp()));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(LoginScreen)));
}

void main() {
  test('job paths fill in the id', () {
    expect(AppRoutes.jobTimelinePath('job-1'), '/job/job-1');
    expect(AppRoutes.jobReturnPath('job-1'), '/job/job-1/return');
    expect(AppRoutes.jobReconcilePath('job-1'), '/job/job-1/reconcile');
  });

  final screens = {
    AppRoutes.login: LoginScreen,
    AppRoutes.jewellerHome: JewellerHomeScreen,
    AppRoutes.newJob: NewJobScreen,
    AppRoutes.karigarHome: KarigarHomeScreen,
    AppRoutes.jobTimelinePath('job-7'): JobTimelineScreen,
    AppRoutes.jobReturnPath('job-7'): ReturnScreen,
    AppRoutes.jobReconcilePath('job-7'): ReconcileScreen,
  };
  screens.forEach((path, screen) {
    testWidgets('$path opens $screen', (tester) async {
      final container = await startApp(tester);
      container.read(routerProvider).go(path);
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('job screens get the id from the address', (tester) async {
    final container = await startApp(tester);
    final router = container.read(routerProvider);

    router.go(AppRoutes.jobTimelinePath('job-7'));
    await tester.pumpAndSettle();
    expect(tester.widget<JobTimelineScreen>(find.byType(JobTimelineScreen))
        .jobId, 'job-7');

    router.go(AppRoutes.jobReturnPath('job-8'));
    await tester.pumpAndSettle();
    expect(tester.widget<ReturnScreen>(find.byType(ReturnScreen)).jobId,
        'job-8');

    router.go(AppRoutes.jobReconcilePath('job-9'));
    await tester.pumpAndSettle();
    expect(tester.widget<ReconcileScreen>(find.byType(ReconcileScreen)).jobId,
        'job-9');
  });

  for (final role in Role.values) {
    testWidgets('the login button signs in as the demo ${role.name}',
        (tester) async {
      final container = await startApp(tester);
      await tester.tap(find.text(
          role == Role.jeweller ? 'Try as Jeweller' : 'Try as Karigar'));
      await tester.pumpAndSettle();
      expect(container.read(authRepositoryProvider).currentProfile?.role,
          role);
    });
  }
}
