// SupabaseAiRepository with the Edge Function call replaced by a stand-in,
// and the speaker by a fake player, so no network, Supabase, Lyzr, Sarvam
// or sound is needed. The answers below copy what
// supabase/functions/agent-reconcile and agent-dispute return.

import 'package:fairgram/data/supabase_repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/fake_voice_player.dart';

const jobId = '00000000-0000-0000-0000-00000000a214';

const reconcileBody = {
  'ok': true,
  'kind': 'reconcile',
  'language': 'kn',
  'content': {'text': 'ಸೂಕ್ಷ್ಮ ಚಿನ್ನ 0.229 g ಹೆಚ್ಚು ಕಳೆದಿದೆ.'},
  'cached': false,
  'createdAt': '2026-12-11T10:00:00Z',
};

const disputeBody = {
  'ok': true,
  'kind': 'dispute',
  'language': 'en',
  'content': {
    'positions': ['Jeweller: 0.229 g over 3%.', 'Karigar: the scale was off.'],
    'options': [
      {
        'option': 'karigar returns the gold',
        'when_fair': 'If the scale is right.',
      },
      {'option': 'accept with a reason', 'when_fair': 'If it was not.'},
    ],
    'note': 'You both decide.',
  },
  'cached': true,
  'createdAt': '2026-12-11T10:00:00Z',
};

/// Records each call and answers with [answer].
class FakeInvoke {
  FakeInvoke(this.answer);
  final Future<FunctionResponse> Function() answer;
  final calls = <(String, Map<String, dynamic>)>[];

  Future<FunctionResponse> call(String name, Map<String, dynamic> body) {
    calls.add((name, body));
    return answer();
  }
}

Future<FunctionResponse> Function() respond(Object? data, [int status = 200]) =>
    () async => FunctionResponse(data: data, status: status);

Future<FunctionResponse> Function() fail(int status, [Object? details]) =>
    () async => throw FunctionException(status: status, details: details);

Matcher failsWith(int status, [String? message]) => throwsA(
  isA<AiException>()
      .having((e) => e.status, 'status', status)
      .having((e) => e.message, 'message', message ?? isNotEmpty),
);

void main() {
  test(
    'explainBalance calls agent-reconcile with the job id and language',
    () async {
      final invoke = FakeInvoke(respond(reconcileBody));
      final repo = SupabaseAiRepository.withInvoke(
        invoke.call,
        FakeVoicePlayer(),
      );

      final text = await repo.explainBalance(jobId, 'kn');

      expect(text, 'ಸೂಕ್ಷ್ಮ ಚಿನ್ನ 0.229 g ಹೆಚ್ಚು ಕಳೆದಿದೆ.');
      expect(invoke.calls, hasLength(1));
      expect(invoke.calls.single.$1, 'agent-reconcile');
      expect(invoke.calls.single.$2, {'jobId': jobId, 'language': 'kn'});
    },
  );

  test(
    'disputeHelp calls agent-dispute and maps when_fair to whenFair',
    () async {
      final invoke = FakeInvoke(respond(disputeBody));
      final repo = SupabaseAiRepository.withInvoke(
        invoke.call,
        FakeVoicePlayer(),
      );

      final help = await repo.disputeHelp(jobId, 'en');

      expect(invoke.calls.single.$1, 'agent-dispute');
      expect(invoke.calls.single.$2, {'jobId': jobId, 'language': 'en'});
      expect(help.positions, [
        'Jeweller: 0.229 g over 3%.',
        'Karigar: the scale was off.',
      ]);
      expect(help.options.map((o) => o.option), [
        'karigar returns the gold',
        'accept with a reason',
      ]);
      expect(help.options.first.whenFair, 'If the scale is right.');
      expect(help.note, 'You both decide.');
    },
  );

  test('the function\'s own error text reaches the screen', () async {
    const refused =
        'The AI reply used numbers that are not in the record, so it was not shown';
    final repo = SupabaseAiRepository.withInvoke(
      FakeInvoke(fail(502, {'error': refused})).call,
      FakeVoicePlayer(),
    );
    expect(repo.explainBalance(jobId, 'en'), failsWith(502, refused));
  });

  test('known statuses get a plain message', () async {
    Future<void> check(int status, String message) async {
      final repo = SupabaseAiRepository.withInvoke(
        FakeInvoke(fail(status, {'error': 'server text'})).call,
        FakeVoicePlayer(),
      );
      await expectLater(
        repo.disputeHelp(jobId, 'en'),
        failsWith(status, message),
      );
    }

    await check(
      0,
      'Could not reach the server. Check the internet connection.',
    );
    await check(401, 'Please log in again.');
    await check(404, 'Job not found.');
    await check(503, 'The AI helper is not set up on the server yet.');
  });

  test('a 500 without details says it failed, with the status', () async {
    final repo = SupabaseAiRepository.withInvoke(
      FakeInvoke(fail(500)).call,
      FakeVoicePlayer(),
    );
    expect(
      repo.explainBalance(jobId, 'en'),
      failsWith(500, 'The AI helper failed (error 500). Try again.'),
    );
  });

  test(
    'a 200 that is not a good answer is an error, never sample text',
    () async {
      final bad = <Object?>[
        null,
        'hello',
        {'ok': false},
        {'ok': true},
        {'ok': true, 'content': 'text'},
        {
          'ok': true,
          'content': {'text': '  '},
        },
        {
          'ok': true,
          'content': {'explanation': 'x'},
        },
      ];
      for (final data in bad) {
        final repo = SupabaseAiRepository.withInvoke(
          FakeInvoke(respond(data)).call,
          FakeVoicePlayer(),
        );
        await expectLater(
          repo.explainBalance(jobId, 'en'),
          throwsA(isA<AiException>()),
          reason: '$data',
        );
      }
    },
  );

  test('a dispute answer in the wrong shape is an error', () async {
    final repo = SupabaseAiRepository.withInvoke(
      FakeInvoke(
        respond({
          'ok': true,
          'content': {'positions': 'one', 'options': [], 'note': ''},
        }),
      ).call,
      FakeVoicePlayer(),
    );
    expect(repo.disputeHelp(jobId, 'en'), throwsA(isA<AiException>()));
  });

  group('readAloud', () {
    const entryId = '00000000-0000-0000-0000-0000000e0001';
    const url =
        'https://x.supabase.co/storage/v1/object/sign/voice/e1/kn-ab.wav?token=t';

    test('calls read-aloud with the entry id and language, plays the URL '
        'once and returns it', () async {
      final invoke = FakeInvoke(
        respond({'ok': true, 'url': url, 'cached': false}),
      );
      final player = FakeVoicePlayer();
      final repo = SupabaseAiRepository.withInvoke(invoke.call, player);

      final result = await repo.readAloud(entryId, 'ta');

      expect(result, Uri.parse(url));
      expect(invoke.calls.single.$1, 'read-aloud');
      expect(invoke.calls.single.$2, {'entryId': entryId, 'language': 'ta'});
      expect(player.played, [Uri.parse(url)]);
    });

    test('a cached answer plays the same way', () async {
      final player = FakeVoicePlayer();
      final repo = SupabaseAiRepository.withInvoke(
        FakeInvoke(respond({'ok': true, 'url': url, 'cached': true})).call,
        player,
      );
      await repo.readAloud(entryId, 'kn');
      expect(player.played, [Uri.parse(url)]);
    });

    test('function errors become AiException, nothing is played', () async {
      for (final status in [0, 400, 401, 404, 502, 503]) {
        final player = FakeVoicePlayer();
        final repo = SupabaseAiRepository.withInvoke(
          FakeInvoke(fail(status, {'error': 'server text'})).call,
          player,
        );
        await expectLater(
          repo.readAloud(entryId, 'kn'),
          throwsA(isA<AiException>()),
          reason: '$status',
        );
        expect(player.played, isEmpty, reason: '$status');
      }
    });

    test('a 200 without a proper link is an error', () async {
      final bad = <Object?>[
        null,
        {'ok': true},
        {'ok': false, 'url': url},
        {'ok': true, 'url': 42},
        {'ok': true, 'url': ''},
        {'ok': true, 'url': 'file:///etc/passwd'},
      ];
      for (final data in bad) {
        final player = FakeVoicePlayer();
        final repo = SupabaseAiRepository.withInvoke(
          FakeInvoke(respond(data)).call,
          player,
        );
        await expectLater(
          repo.readAloud(entryId, 'kn'),
          throwsA(isA<AiException>()),
          reason: '$data',
        );
        expect(player.played, isEmpty, reason: '$data');
      }
    });

    test('audio that cannot be played is an AiException', () async {
      final repo = SupabaseAiRepository.withInvoke(
        FakeInvoke(respond({'ok': true, 'url': url, 'cached': true})).call,
        FakeVoicePlayer(failPlay: true),
      );
      await expectLater(
        repo.readAloud(entryId, 'kn'),
        failsWith(502, 'Could not play the voice summary.'),
      );
    });
  });
}
