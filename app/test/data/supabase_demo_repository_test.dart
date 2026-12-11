// SupabaseDemoRepository with the Edge Function call replaced by a stand-in,
// so no network or Supabase is needed. The answers below copy what
// supabase/functions/reset-demo returns.

import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/supabase_repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const okBody = {
  'ok': true,
  'jobId': 'ca083210-3954-4a50-8fc5-cb79549498e7',
  'code': 'A-214',
  'archivedJobs': 1,
};

/// A stand-in for `client.functions.invoke` that records each call and who
/// was logged in at that moment.
class FakeInvoke {
  FakeInvoke(this.auth, this.answer);
  final FakeAuthRepository auth;
  final Future<FunctionResponse> Function() answer;

  final calls = <String>[];
  final loggedInAs = <Role?>[];

  Future<FunctionResponse> call(String name) {
    calls.add(name);
    loggedInAs.add(auth.currentProfile?.role);
    return answer();
  }
}

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository(FakeStore()));

  SupabaseDemoRepository repoAnswering(
    Future<FunctionResponse> Function() answer, {
    void Function(FakeInvoke)? keep,
  }) {
    final invoke = FakeInvoke(auth, answer);
    keep?.call(invoke);
    return SupabaseDemoRepository.withInvoke(invoke.call, auth);
  }

  Future<FunctionResponse> ok() async =>
      const FunctionResponse(data: okBody, status: 200);

  Matcher failsWith(int status) => throwsA(
    isA<DemoResetException>().having((e) => e.status, 'status', status),
  );

  test('calls reset-demo once and succeeds on ok: true', () async {
    late FakeInvoke invoke;
    final repo = repoAnswering(ok, keep: (i) => invoke = i);
    await auth.signInAsDemo(Role.jeweller);
    await repo.resetDemo();
    expect(invoke.calls, ['reset-demo']);
  });

  test('already logged in: uses that login and stays logged in', () async {
    late FakeInvoke invoke;
    final repo = repoAnswering(ok, keep: (i) => invoke = i);
    await auth.signInAsDemo(Role.karigar);
    await repo.resetDemo();
    expect(invoke.loggedInAs, [Role.karigar]);
    expect(auth.currentProfile?.role, Role.karigar);
  });

  test('nobody logged in: logs in as the demo jeweller for the call, '
      'then logs out', () async {
    late FakeInvoke invoke;
    final repo = repoAnswering(ok, keep: (i) => invoke = i);
    await repo.resetDemo();
    expect(invoke.loggedInAs, [Role.jeweller]);
    expect(auth.currentProfile, isNull);
  });

  test('nobody logged in and the call fails: still logs out', () async {
    final repo = repoAnswering(
      () => Future.error(const FunctionsHttpException(status: 500)),
    );
    await expectLater(repo.resetDemo(), failsWith(500));
    expect(auth.currentProfile, isNull);
  });

  test('the function\'s error statuses become DemoResetException', () async {
    for (final status in [401, 403, 409, 500]) {
      final repo = repoAnswering(
        () => Future.error(
          FunctionsHttpException(status: status, details: {'error': 'x'}),
        ),
      );
      await expectLater(repo.resetDemo(), failsWith(status), reason: '$status');
    }
  });

  test('no connection: status 0 with a plain message', () async {
    final repo = repoAnswering(
      () => Future.error(const FunctionsFetchException(details: 'offline')),
    );
    await expectLater(repo.resetDemo(), failsWith(0));
    expect(
      const DemoResetException(0).message,
      contains('internet connection'),
    );
  });

  test('a 200 without ok: true is not taken as success', () async {
    final repo = repoAnswering(
      () async => const FunctionResponse(data: {'ok': false}, status: 200),
    );
    await expectLater(repo.resetDemo(), failsWith(200));
  });

  test('each failure has a message a person can read', () {
    expect(const DemoResetException(403).message, contains('demo accounts'));
    expect(const DemoResetException(409).message, contains('seed.sql'));
    expect(const DemoResetException(500).toString(), contains('500'));
  });
}
