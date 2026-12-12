// After a page reload Supabase still has the login, but the app has to read
// the person's profile again (H6.1b). Without it, Switch role disappeared and
// the karigar's screens lost his language.

import 'dart:async';
import 'dart:convert';

import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/data/supabase_repositories.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const karigarId = '22222222-2222-2222-2222-222222222222';

const karigarRow = <String, dynamic>{
  'id': karigarId,
  'role': 'karigar',
  'name': 'Manjunath (Demo Karigar)',
  'language': 'kn',
};

/// A client that never connects. With [userId], it holds a saved login for
/// that person, as after a page reload.
Future<SupabaseClient> clientWithLogin(String? userId) async {
  final client = SupabaseClient(
    'http://localhost:54321',
    'test-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
  addTearDown(client.dispose);
  if (userId != null) {
    await client.auth.setInitialSession(
      jsonEncode({
        'access_token': 'test-token',
        'token_type': 'bearer',
        'user': {
          'id': userId,
          'app_metadata': <String, dynamic>{},
          'user_metadata': <String, dynamic>{},
          'aud': 'authenticated',
          'created_at': '2026-12-09T09:30:00Z',
        },
      }),
    );
  }
  return client;
}

void main() {
  group('loadSavedProfile', () {
    test('nobody logged in: null, and nothing is fetched', () async {
      var fetches = 0;
      final profile = await loadSavedProfile(null, (id) async {
        fetches++;
        return karigarRow;
      });
      expect(profile, isNull);
      expect(fetches, 0);
    });

    test('a saved login: that person\'s profile', () async {
      final asked = <String>[];
      final profile = await loadSavedProfile(karigarId, (id) async {
        asked.add(id);
        return karigarRow;
      });
      expect(asked, [karigarId]);
      expect(profile!.role, Role.karigar);
      expect(profile.language, 'kn');
    });

    test('a failed or endless request: null, so the app still opens', () async {
      expect(
        await loadSavedProfile(karigarId, (_) async => throw Exception('down')),
        isNull,
      );
      expect(
        await loadSavedProfile(
          karigarId,
          (_) => Completer<DbRow>().future,
          timeout: const Duration(milliseconds: 10),
        ),
        isNull,
      );
    });
  });

  group('SupabaseAuthRepository with a saved profile', () {
    final karigar = profileFromRow(karigarRow);

    test('is the logged-in person while the saved login is theirs', () async {
      final client = await clientWithLogin(karigarId);
      final auth = SupabaseAuthRepository(client, savedProfile: karigar);
      expect(auth.currentProfile, same(karigar));
    });

    test('is ignored when nobody, or someone else, is logged in', () async {
      for (final userId in [null, '11111111-1111-1111-1111-111111111111']) {
        final client = await clientWithLogin(userId);
        final auth = SupabaseAuthRepository(client, savedProfile: karigar);
        expect(auth.currentProfile, isNull, reason: 'user $userId');
      }
    });
  });

  group('the app', () {
    // Made here, not in the test: widget tests run on a fake clock, where
    // the Supabase client's own timers would never finish.
    late SupabaseClient client;
    setUp(() async => client = await clientWithLogin(karigarId));

    testWidgets('app start with a saved karigar login: Kannada at once, and '
        'the jeweller can be switched to', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            useFakeDataProvider.overrideWithValue(false),
            supabaseClientProvider.overrideWithValue(client),
            savedProfileProvider.overrideWithValue(profileFromRow(karigarRow)),
          ],
          child: const FairGramApp(),
        ),
      );
      await tester.pumpAndSettle();

      final kn = lookupAppLocalizations(const Locale('kn'));
      expect(find.text(kn.tryAsKarigar), findsOneWidget);
      // The demo button plus Switch role's "Try as Jeweller".
      expect(find.text(kn.tryAsJeweller), findsNWidgets(2));
    });
  });
}
