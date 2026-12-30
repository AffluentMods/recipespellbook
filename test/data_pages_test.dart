// Sync status, Safety copies and Automatic backups on a small phone, a wide
// window, in the dark and in a language with long words.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/safety_copies.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/l10n/app_localizations_en.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/library_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/auto_backup_service.dart';
import 'package:recipespellbook/ui/screens/settings/auto_backup_screen.dart';
import 'package:recipespellbook/ui/screens/settings/safety_copies_screen.dart';
import 'package:recipespellbook/ui/screens/settings/sync_status_screen.dart';
import 'package:recipespellbook/ui/widgets/account_switch_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Library extends LibrarySwitcher {
  _Library(super.ref);
  @override
  Future<({Set<String> cookbooks, Set<String> recipes})?> addedSince(SafetyCopy copy) async => null;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final at = DateTime(2026, 12, 1, 8, 30);

  for (final (size, dark, language) in [
    (const Size(320, 640), false, 'de'),
    (const Size(400, 800), true, 'en'),
    (const Size(1200, 800), false, 'ja'),
  ]) {
    testWidgets('they fit on ${size.width.round()} wide, $language, ${dark ? 'dark' : 'light'}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      for (final page in const [SyncStatusScreen(), SafetyCopiesScreen(), AutoBackupScreen()]) {
        await tester.pumpWidget(ProviderScope(
          key: UniqueKey(),
          overrides: [
            databaseProvider.overrideWithValue(db),
            libraryProvider.overrideWith(_Library.new),
            safetyCopiesProvider.overrideWith((ref) async => [
                  for (final reason in SafetyReason.values)
                    SafetyCopy(path: 'x', library: 'main', at: at, reason: reason),
                ]),
            autoBackupStatusProvider.overrideWith((ref) async => (
                  settings: const AutoBackupSettings(folder: '/storage/emulated/0/Documents/A folder with a long name'),
                  last: at,
                  trouble: dark ? null : AutoBackupTrouble.noFolder,
                  backups: [SavedBackup(path: '/a/b.zip', at: at, bytes: 123456789, missingPhotos: 12)],
                )),
          ],
          child: MaterialApp(
            theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        ));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: '$page');
        expect(find.byType(CircularProgressIndicator), findsNothing);
        if (dark && page is AutoBackupScreen) {
          expect(find.textContaining('Older complete backups are kept'), findsOneWidget);
          expect(find.textContaining('12 photos missing'), findsOneWidget);
        }
        if (page is! SafetyCopiesScreen) continue;
        await tester.tap(find.byType(TextButton).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(AlertDialog), findsOneWidget);
        for (final recipes in [0, 12]) {
          askWhoseRecipes(tester.element(find.byWidget(page)), const AuthUser(id: 'b', email: 'b@example.com'), recipes);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        if (dark) expect(find.text('Whose things are these?'), findsOneWidget);
      }
    });
  }

  test('every reason of the server has words', () {
    final l10n = AppLocalizationsEn();
    expect(refusalText(l10n, 'too_long:notes'), contains('Too long'));
    expect(refusalText(l10n, 'too_large'), contains('too large'));
    for (final reason in ['missing:title', 'invalid:steps', 'too_many:ingredients', 'not_saved', 'missing_cookbook', '']) {
      expect(refusalText(l10n, reason), isNotEmpty);
    }
  });
}
