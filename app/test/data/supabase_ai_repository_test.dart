// SupabaseAiRepository with the Edge Function call replaced by a stand-in,
// so no network, Supabase or Lyzr is needed. The answers below copy what
// supabase/functions/agent-reconcile and agent-dispute return.

import 'package:fairgram/data/supabase_repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
      final repo = SupabaseAiRepository.withInvoke(invoke.call);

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
      final repo = SupabaseAiRepository.withInvoke(invoke.call);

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
    );
    expect(repo.explainBalance(jobId, 'en'), failsWith(502, refused));
  });

  test('known statuses get a plain message', () async {
    Future<void> check(int status, String message) async {
      final repo = SupabaseAiRepository.withInvoke(
        FakeInvoke(fail(status, {'error': 'server text'})).call,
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
    final repo = SupabaseAiRepository.withInvoke(FakeInvoke(fail(500)).call);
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
    );
    expect(repo.disputeHelp(jobId, 'en'), throwsA(isA<AiException>()));
  });

  test('readAloud is still a sample until H5, with no network call', () async {
    final invoke = FakeInvoke(respond(reconcileBody));
    final repo = SupabaseAiRepository.withInvoke(invoke.call);
    final url = await repo.readAloud('any-entry', 'kn');
    expect(url.path, endsWith('.mp3'));
    expect(invoke.calls, isEmpty);
  });
}
