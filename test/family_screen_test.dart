// The family page: "could not load" is not "no family", an action that fails
// says so, and leaving, removing and deleting say what they end.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/family_service.dart';
import 'package:recipespellbook/ui/screens/premium/family_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  var role = 'owner';
  var down = false;
  var actionsFail = false;
  var hasFamily = true;
  var code = 'CODE1';
  var members = <String>[];
  final calls = <String>[];

  http.Response json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status);

  final client = MockClient((r) async {
    final key = '${r.method} ${r.url.path}';
    if (key == 'GET /v1/family') {
      if (down) return json({'error': 'x'}, 502);
      return json({
        'family': !hasFamily
            ? null
            : {
                'id': 'f1',
                'name': 'The Cooks',
                'ownerId': role == 'owner' ? 'me' : 'kim',
                'inviteCode': code,
                'maxMembers': 30,
                'myRole': role,
                'members': [
                  for (final m in members)
                    {'userId': m, 'name': m, 'role': (role == 'owner') == (m == 'me') ? 'owner' : 'member'},
                ],
              },
      });
    }
    calls.add(key);
    if (actionsFail) return json({'error': 'x'}, 500);
    if (key.startsWith('DELETE /v1/family/members/')) members.remove(r.url.pathSegments.last);
    if (key == 'POST /v1/family/regenerate-code') code = 'CODE2';
    if (key == 'POST /v1/family/leave') hasFamily = false;
    return json({'success': true, 'inviteCode': code});
  });

  setUp(() {
    role = 'owner';
    down = actionsFail = false;
    hasFamily = true;
    code = 'CODE1';
    members = ['me', 'kim'];
    calls.clear();
    FamilyService.instance.reset();
    SharedPreferences.setMockInitialValues({});
    AuthService.instance.debugSetSession(const AuthUser(id: 'me', email: 'me@example.com'), 'jwt');
  });
  tearDown(() => AuthService.instance.debugSetSession(null, null));

  Future<void> show(WidgetTester tester, Future<void> Function() body) => http.runWithClient(() async {
        tester.view.physicalSize = const Size(900, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: FamilyScreen(),
          ),
        ));
        await tester.pumpAndSettle();
        await body();
        await tester.pump(const Duration(seconds: 8));
        await tester.pumpAndSettle();
      }, () => client);

  testWidgets('a family that did not load is not "no family"', (tester) async {
    down = true;
    await show(tester, () async {
      expect(find.textContaining('Could not load your family'), findsOneWidget);
      expect(find.text('Start a family'), findsNothing);
      down = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('The Cooks'), findsOneWidget);
    });
  });

  testWidgets('without a family the page offers to start one', (tester) async {
    hasFamily = false;
    await show(tester, () async {
      expect(find.textContaining('Could not load'), findsNothing);
      expect(find.byType(FilledButton), findsNWidgets(2));
    });
  });

  testWidgets('removing someone says what ends and changes the code they know', (tester) async {
    await show(tester, () async {
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.textContaining('kim loses the cookbooks and lists'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      // This server, an older one, leaves the code as it was.
      expect(calls, ['DELETE /v1/family/members/kim', 'POST /v1/family/regenerate-code']);
      expect(find.text('CODE2'), findsOneWidget);
    });
  });

  testWidgets('leaving that fails says so and stays in the family', (tester) async {
    role = 'member';
    actionsFail = true;
    await show(tester, () async {
      await tester.tap(find.text('Leave family'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Your own recipes stay with you'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Leave'));
      await tester.pumpAndSettle();
      expect(find.textContaining('nothing changed'), findsOneWidget);
      expect(find.text('The Cooks'), findsOneWidget);
    });
  });

  testWidgets('deleting and a new code that fail say so', (tester) async {
    actionsFail = true;
    await show(tester, () async {
      await tester.tap(find.text('New code'));
      await tester.pumpAndSettle();
      expect(find.textContaining('nothing changed'), findsOneWidget);
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete family'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Everyone keeps their own recipes'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.textContaining('nothing changed'), findsOneWidget);
    });
  });
}
