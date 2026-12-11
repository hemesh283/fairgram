import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/app_config.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/data/repositories.dart';
import 'package:fairgram/data/supabase_repositories.dart';
import 'package:fairgram/data/voice_player.dart';
import 'package:fairgram/features/jobs/job_timeline_screen.dart';
import 'package:fairgram/features/karigar/karigar_home_screen.dart';
import 'package:fairgram/features/login/login_screen.dart';
import 'package:fairgram/features/reconcile/reconcile_screen.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FunctionException, FunctionResponse;

import '../../helpers/fake_voice_player.dart';
import '../../helpers/profile_language.dart';

import 'package:material_ui/material_ui.dart';

class _SpyAiRepository extends FakeAiRepository {
  _SpyAiRepository(super.store, {this.shouldFail = false});

  final bool shouldFail;
  final List<(String entryId, String language)> calls = [];

  @override
  Future<Uri> readAloud(String entryId, String language) async {
    calls.add((entryId, language));
    if (shouldFail) {
      throw StateError('TTS unavailable');
    }
    return super.readAloud(entryId, language);
  }
}

/// Jobs repository whose list is fixed by the test (or fails).
class _StubJobsRepository extends FakeJobsRepository {
  _StubJobsRepository(super.store, this.jobs, {this.fail = false});

  final List<JobSummary> jobs;
  final bool fail;

  @override
  Future<List<JobSummary>> myJobs() async {
    if (fail) throw StateError('Offline');
    return jobs;
  }
}

JobSummary _job(String code, JobStatus status, {int waiting = 0}) => JobSummary(
  id: 'job-$code',
  code: code,
  description: 'Job $code',
  purityPpt: 916,
  wastageBp: 300,
  status: status,
  counterpartName: 'Suresh (Demo Jewellers)',
  waitingForMe: waiting,
);

Future<ProviderContainer> _openKarigarHome(
  WidgetTester tester, {
  FakeStore? store,
  bool signIn = true,
  AiRepository? aiRepository,
  VoicePlayer? voicePlayer,
  bool? voiceEnabled,
  JobsRepository Function(FakeStore store)? jobsRepository,
}) async {
  final fakeStore = store ?? FakeStore(clock: () => DateTime(2026, 12, 9));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(speakDeviceLanguage(fakeStore)),
        if (aiRepository != null)
          aiRepositoryProvider.overrideWithValue(aiRepository),
        if (voicePlayer != null)
          voicePlayerProvider.overrideWithValue(voicePlayer),
        if (voiceEnabled != null)
          voiceEnabledProvider.overrideWithValue(voiceEnabled),
        if (jobsRepository != null)
          jobsRepositoryProvider.overrideWithValue(jobsRepository(fakeStore)),
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(FairGramApp)),
  );

  if (signIn) {
    await container.read(authRepositoryProvider).signInAsDemo(Role.karigar);
  }
  container.read(routerProvider).go(AppRoutes.karigarHome);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets(
    'shows A-214 issue card with jeweller, job, kind, and large weight',
    (tester) async {
      await _openKarigarHome(tester);

      expect(find.byType(KarigarHomeScreen), findsOneWidget);
      expect(find.text('A-214 · Entry #1'), findsOneWidget);
      expect(find.text('Gold issued'), findsOneWidget);
      expect(find.text('Suresh (Demo Jewellers)'), findsOneWidget);
      expect(find.text('50.000 g'), findsOneWidget);
      expect(find.text('22K (916)'), findsOneWidget);
      expect(find.text('Fine gold: 45.800 g'), findsOneWidget);
      expect(
        find.text('50.000 g of 22K for the bridal necklace'),
        findsOneWidget,
      );

      final weightText = tester.widget<Text>(find.text('50.000 g'));
      expect(weightText.style?.fontSize, greaterThanOrEqualTo(32));
    },
  );

  testWidgets('karigar action buttons are at least 56 px tall with icons', (
    tester,
  ) async {
    await _openKarigarHome(tester, voiceEnabled: true);

    for (final label in ['Listen', 'Confirm', "Something's wrong"]) {
      final buttonFinder = find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate(
          (w) => w is FilledButton || w is OutlinedButton,
        ),
      );
      expect(buttonFinder, findsOneWidget, reason: label);
      expect(
        tester.getSize(buttonFinder).height,
        greaterThanOrEqualTo(56),
        reason: label,
      );
    }

    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
  });

  test('voice is on since H5.2 (AppConfig.voiceEnabled)', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(AppConfig.voiceEnabled, isTrue);
    expect(container.read(voiceEnabledProvider), isTrue);
  });

  testWidgets('voice off: no Listen button, Confirm and flag still there', (
    tester,
  ) async {
    await _openKarigarHome(tester, voiceEnabled: false);

    expect(find.text('Listen'), findsNothing);
    expect(find.byIcon(Icons.play_arrow), findsNothing);
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.text("Something's wrong"), findsOneWidget);
  });

  testWidgets('voice on: Listen button shown with its play icon', (
    tester,
  ) async {
    await _openKarigarHome(tester, voiceEnabled: true);

    expect(find.text('Listen'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });

  testWidgets('confirming A-214 issue makes it disappear from his list', (
    tester,
  ) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    await _openKarigarHome(tester, store: store);

    expect(find.text('50.000 g'), findsOneWidget);

    await tester.ensureVisible(find.text('Confirm'));
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('50.000 g'), findsNothing);
    expect(find.text('All caught up'), findsOneWidget);
    expect(
      find.text('Nothing is waiting for your confirmation.'),
      findsOneWidget,
    );
    expect(store.statusOf(store.entries.single), EntryStatus.agreed);
  });

  testWidgets(
    'flagging requires a comment and removes entry from waiting list',
    (tester) async {
      final store = FakeStore(clock: () => DateTime(2026, 12, 9));
      await _openKarigarHome(tester, store: store);

      await tester.ensureVisible(find.text("Something's wrong"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Something's wrong"));
      await tester.pumpAndSettle();

      expect(find.text("What's wrong?"), findsOneWidget);

      await tester.tap(find.text('Send flag'));
      await tester.pumpAndSettle();
      expect(find.text('Please write what is wrong.'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField),
        'Scale showed 49.500 g',
      );
      await tester.tap(find.text('Send flag'));
      await tester.pumpAndSettle();

      expect(find.text('All caught up'), findsOneWidget);
      expect(store.statusOf(store.entries.single), EntryStatus.flagged);
      final view = store.viewOf(store.entries.single);
      expect(view.flagComment, 'Scale showed 49.500 g');
    },
  );

  testWidgets('Listen button calls readAloud with entry id and language', (
    tester,
  ) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final spyAi = _SpyAiRepository(store);
    final expectedEntryId = store.entries.single.id;

    await _openKarigarHome(
      tester,
      store: store,
      aiRepository: spyAi,
      voiceEnabled: true,
    );

    // The screen is in English (see speakDeviceLanguage). Give his profile
    // another language without leaving the screen: Listen must send the
    // profile's language, not the screen's.
    final karigar = store.profiles[demoKarigarId]!;
    store.profiles[demoKarigarId] = Profile(
      id: karigar.id,
      role: karigar.role,
      name: karigar.name,
      language: 'kn',
    );

    await tester.ensureVisible(find.text('Listen'));
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();

    expect(spyAi.calls, [(expectedEntryId, 'kn')]);
    // The fake plays nothing, so the button is ready again at once; the
    // old "Voice summary ready" snackbar is gone.
    expect(find.text('Voice summary ready.'), findsNothing);
    expect(find.text('Listen'), findsOneWidget);
  });

  testWidgets('Listen button shows error snackbar when readAloud fails', (
    tester,
  ) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final failingAi = _SpyAiRepository(store, shouldFail: true);

    await _openKarigarHome(
      tester,
      store: store,
      aiRepository: failingAi,
      voiceEnabled: true,
    );

    await tester.ensureVisible(find.text('Listen'));
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load voice summary. Please try again.'),
      findsOneWidget,
    );
  });

  group('Listen with read-aloud (fake function, fake player)', () {
    const url =
        'https://x.supabase.co/storage/v1/object/sign/voice/e1/kn-ab.wav?token=t';

    /// The real repository with the function call replaced; records calls.
    (SupabaseAiRepository, List<Map<String, dynamic>>) realAi(
      FakeVoicePlayer player, {
      bool fail = false,
    }) {
      final calls = <Map<String, dynamic>>[];
      final repo = SupabaseAiRepository.withInvoke((name, body) async {
        expect(name, 'read-aloud');
        calls.add(body);
        if (fail) {
          throw const FunctionException(
            status: 502,
            details: {
              'error': 'The voice service answered with an error (500)',
            },
          );
        }
        return FunctionResponse(
          data: {'ok': true, 'url': url, 'cached': false},
          status: 200,
        );
      }, player);
      return (repo, calls);
    }

    testWidgets('success plays the URL once and shows a playing state', (
      tester,
    ) async {
      final player = FakeVoicePlayer();
      final calls = <Map<String, dynamic>>[];
      final repo = SupabaseAiRepository.withInvoke((name, body) async {
        calls.add(body);
        return FunctionResponse(
          data: {'ok': true, 'url': url, 'cached': false},
          status: 200,
        );
      }, player);
      final store = FakeStore(clock: () => DateTime(2026, 12, 9));
      await _openKarigarHome(
        tester,
        store: store,
        aiRepository: repo,
        voicePlayer: player,
        voiceEnabled: true,
      );

      await tester.ensureVisible(find.text('Listen'));
      await tester.tap(find.text('Listen'));
      await tester.pumpAndSettle();

      expect(calls, hasLength(1));
      expect(calls.single['entryId'], store.entries.single.id);
      expect(player.played, [Uri.parse(url)]);
      expect(find.text('Playing · tap to stop'), findsOneWidget);
      expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsNothing);
      expect(find.text('Voice summary ready.'), findsNothing);
      final button = find.ancestor(
        of: find.text('Playing · tap to stop'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      expect(tester.getSize(button).height, greaterThanOrEqualTo(56));

      // The summary plays to its end: the button is ready again.
      player.finish();
      await tester.pumpAndSettle();
      expect(find.text('Listen'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      expect(player.played, hasLength(1)); // played once
    });

    testWidgets('a tap while playing stops it, with no new call', (
      tester,
    ) async {
      final player = FakeVoicePlayer();
      var calls = 0;
      final repo = SupabaseAiRepository.withInvoke((name, body) async {
        calls++;
        return FunctionResponse(
          data: {'ok': true, 'url': url, 'cached': true},
          status: 200,
        );
      }, player);
      await _openKarigarHome(
        tester,
        aiRepository: repo,
        voicePlayer: player,
        voiceEnabled: true,
      );

      await tester.ensureVisible(find.text('Listen'));
      await tester.tap(find.text('Listen'));
      await tester.pumpAndSettle();
      expect(player.isPlaying, isTrue);

      await tester.tap(find.text('Playing · tap to stop'));
      await tester.pumpAndSettle();

      expect(player.stops, 1);
      expect(player.isPlaying, isFalse);
      expect(calls, 1);
      expect(player.played, hasLength(1));
      expect(find.text('Listen'), findsOneWidget);
    });

    testWidgets('an error shows listenFailedMessage and plays nothing', (
      tester,
    ) async {
      final player = FakeVoicePlayer();
      final (repo, calls) = realAi(player, fail: true);
      await _openKarigarHome(
        tester,
        aiRepository: repo,
        voicePlayer: player,
        voiceEnabled: true,
      );

      await tester.ensureVisible(find.text('Listen'));
      await tester.tap(find.text('Listen'));
      await tester.pumpAndSettle();

      expect(calls, hasLength(1));
      expect(player.played, isEmpty);
      expect(
        find.text('Could not load voice summary. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('Listen'), findsOneWidget);
    });

    testWidgets('audio that cannot play shows listenFailedMessage', (
      tester,
    ) async {
      final player = FakeVoicePlayer(failPlay: true);
      final repo = SupabaseAiRepository.withInvoke(
        (name, body) async => FunctionResponse(
          data: {'ok': true, 'url': url, 'cached': true},
          status: 200,
        ),
        player,
      );
      await _openKarigarHome(
        tester,
        aiRepository: repo,
        voicePlayer: player,
        voiceEnabled: true,
      );

      await tester.ensureVisible(find.text('Listen'));
      await tester.tap(find.text('Listen'));
      await tester.pumpAndSettle();

      expect(
        find.text('Could not load voice summary. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('Listen'), findsOneWidget);
    });

    for (final language in ['en', 'kn', 'hi', 'ta']) {
      testWidgets('his chosen language ($language) is sent', (tester) async {
        final store = FakeStore(clock: () => DateTime(2026, 12, 9));
        final player = FakeVoicePlayer();
        final (repo, calls) = realAi(player);
        await _openKarigarHome(
          tester,
          store: store,
          aiRepository: repo,
          voicePlayer: player,
          voiceEnabled: true,
        );

        final karigar = store.profiles[demoKarigarId]!;
        store.profiles[demoKarigarId] = Profile(
          id: karigar.id,
          role: karigar.role,
          name: karigar.name,
          language: language,
        );

        await tester.ensureVisible(find.text('Listen'));
        await tester.tap(find.text('Listen'));
        await tester.pumpAndSettle();

        expect(calls.single['language'], language);
      });
    }
  });

  testWidgets('pull to refresh loads newly issued entries', (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final container = await _openKarigarHome(tester, store: store);

    expect(find.text('20.000 g'), findsNothing);

    await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
    await container
        .read(jobsRepositoryProvider)
        .createJobWithIssue(
          const NewJob(
            relationshipId: demoRelationshipId,
            code: 'A-215',
            description: 'Gold bangles',
            purityPpt: 916,
            wastageBp: 300,
          ),
          grossMg: 20000,
        );
    await container.read(authRepositoryProvider).signInAsDemo(Role.karigar);

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('A-215 · Entry #1'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('A-215 · Entry #1'), findsOneWidget);
    expect(find.text('20.000 g'), findsOneWidget);
  });

  testWidgets('shows error state and retries when loading fails', (
    tester,
  ) async {
    final container = await _openKarigarHome(tester, signIn: false);

    expect(
      find.text('Could not load your entries and jobs. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);

    await container.read(authRepositoryProvider).signInAsDemo(Role.karigar);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('A-214 · Entry #1'), findsOneWidget);
  });

  group('My jobs (product rule 4)', () {
    testWidgets('lists A-214 with Open status and its waiting count', (
      tester,
    ) async {
      await _openKarigarHome(tester);

      expect(find.text('Waiting for you'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('My jobs'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('My jobs'), findsOneWidget);
      expect(find.text('A-214'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Waiting (1)'), findsOneWidget);
      expect(find.text('Open job'), findsOneWidget);
    });

    testWidgets('after confirming, the job stays but waits for nothing', (
      tester,
    ) async {
      await _openKarigarHome(tester);

      await tester.ensureVisible(find.text('Confirm'));
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(find.text('All caught up'), findsOneWidget);
      expect(find.text('A-214'), findsOneWidget);
      expect(find.text('Waiting (1)'), findsNothing);
    });

    testWidgets('shows every status as a word with an icon', (tester) async {
      await _openKarigarHome(
        tester,
        jobsRepository: (store) => _StubJobsRepository(store, [
          _job('A-301', JobStatus.open, waiting: 2),
          _job('A-302', JobStatus.returned),
          _job('A-303', JobStatus.settled),
        ]),
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('A-303'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('Settled'), findsOneWidget);
      expect(find.byIcon(Icons.verified_outlined), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('A-301'),
        -200,
        scrollable: scrollable,
      );
      expect(find.text('Waiting (2)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Returned'),
        200,
        scrollable: scrollable,
      );
      expect(find.byIcon(Icons.assignment_return_outlined), findsOneWidget);
    });

    testWidgets('no jobs shows a message, not a blank space', (tester) async {
      await _openKarigarHome(
        tester,
        jobsRepository: (store) => _StubJobsRepository(store, const []),
      );

      await tester.scrollUntilVisible(
        find.text('No jobs yet.'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('No jobs yet.'), findsOneWidget);
    });

    testWidgets('jobs failing to load shows the error state', (tester) async {
      await _openKarigarHome(
        tester,
        jobsRepository: (store) =>
            _StubJobsRepository(store, const [], fail: true),
      );

      expect(
        find.text('Could not load your entries and jobs. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('tapping a job opens its timeline, and Reconcile from there', (
      tester,
    ) async {
      await _openKarigarHome(tester);

      await tester.scrollUntilVisible(
        find.text('Open job'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Open job'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open job'));
      await tester.pumpAndSettle();

      expect(find.byType(JobTimelineScreen), findsOneWidget);

      await tester.tap(find.text('Reconcile'));
      await tester.pumpAndSettle();

      expect(find.byType(ReconcileScreen), findsOneWidget);
    });

    testWidgets('tapping a waiting card (not a button) opens its job', (
      tester,
    ) async {
      await _openKarigarHome(tester);

      await tester.tap(find.text('A-214 · Entry #1'));
      await tester.pumpAndSettle();

      expect(find.byType(JobTimelineScreen), findsOneWidget);
    });

    testWidgets('Confirm on a waiting card does not open the job', (
      tester,
    ) async {
      await _openKarigarHome(tester);

      await tester.ensureVisible(find.text('Confirm'));
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(find.byType(JobTimelineScreen), findsNothing);
      expect(find.byType(KarigarHomeScreen), findsOneWidget);
    });
  });

  testWidgets('log out signs out and returns to login screen', (tester) async {
    await _openKarigarHome(tester);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('renders cleanly on a 360 px wide screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openKarigarHome(tester);

    expect(find.text('A-214 · Entry #1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final code in ['kn', 'hi', 'ta']) {
    testWidgets('renders without error in "$code" locale', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await _openKarigarHome(tester);

      final strings = lookupAppLocalizations(Locale(code));
      expect(find.text(strings.jobEntryLabel('A-214', 1)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
