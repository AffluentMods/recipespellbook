// Backups that make themselves: when one is due, how many stay, and that a
// backup that fails costs none of the ones that are there.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/services/auto_backup_service.dart';
import 'package:recipespellbook/services/backup_archive.dart';
import 'package:recipespellbook/ui/screens/settings/auto_backup_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_restore_support.dart';

void main() {
  final phones = Phones.install();
  final service = AutoBackupService.instance;
  late Phone phone;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    phone = phones('phone')..use();
  });

  Directory inApp() => Directory(p.join(phone.support.path, 'backups'))..createSync();
  List<String> namesIn(Directory folder) => [for (final f in folder.listSync()) p.basename(f.path)]..sort();
  Future<void> lastWas(Duration ago) async => (await SharedPreferences.getInstance())
      .setInt('auto_backup_last_main', DateTime.now().subtract(ago).millisecondsSinceEpoch);
  Future<void> run() => service.runIfDue(phone.db, unlocked: true);

  test('the first one is made at once, the next a week later, and it can be restored', () async {
    await seedLibrary(phone);
    await run();
    final backup = (await service.list()).single;
    expect(isSoundBackup(backup.path), isTrue);
    expect(DateTime.now().difference((await service.lastBackup())!).inMinutes, 0);

    await run();
    expect(await service.list(), hasLength(1));

    final other = phones('other')..use();
    final result = await other.service.importFromZipPath(backup.path, updateExisting: true);
    expect(result.success, isTrue, reason: result.message);
    expect(await other.liveTitles(), contains('Deep-Dish Apple Pie'));
  });

  test('due by the day or the week, never without the plan, never when switched off', () async {
    await seedLibrary(phone);
    await service.runIfDue(phone.db, unlocked: false);
    expect(await service.list(), isEmpty);
    await service.setOn(false);
    await run();
    expect(await service.list(), isEmpty);
    await service.setOn(true);

    await lastWas(const Duration(days: 2));
    await run();
    expect(await service.list(), isEmpty, reason: 'a week is not over');
    await service.setEvery(AutoBackupEvery.day);
    await run();
    expect(await service.list(), hasLength(1));
  });

  test('a clock that was set back does not stop them', () async {
    await seedLibrary(phone);
    await lastWas(const Duration(days: -400));
    await run();
    expect(await service.list(), hasLength(1));
  });

  test('the oldest go, other files and the backups of other libraries stay', () async {
    await seedLibrary(phone);
    await service.setKeep(2);
    for (final name in [
      'RecipeSpellbook_Backup_2026-01-01_080000.zip',
      'RecipeSpellbook_Backup_2026-02-01_080000.zip',
      'RecipeSpellbook_Backup_2026-01-01_080000_library2.zip',
      'RecipeSpellbook_Backup_2026-03-01_080000.zip.part',
      'holiday.zip',
    ]) {
      File(p.join(inApp().path, name)).writeAsBytesSync([1]);
    }
    expect(await service.backUpNow(phone.db), isNull);
    final left = namesIn(inApp());
    expect(left, hasLength(4));
    expect(left, containsAll([
      'RecipeSpellbook_Backup_2026-02-01_080000.zip',
      'RecipeSpellbook_Backup_2026-01-01_080000_library2.zip',
      'holiday.zip',
    ]));
    expect(await service.list(), hasLength(2));
  });

  test('a folder that is gone is told, costs nothing and is not tried again at once', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await seedLibrary(phone);
    final usb = Directory(p.join(phone.home.path, 'usb'))..createSync();
    expect(await service.setFolder(p.join(phone.home.path, 'nowhere')), isFalse);
    expect(await service.setFolder(usb.path), isTrue);
    expect(namesIn(usb), isEmpty);
    expect(await service.backUpNow(phone.db), isNull);
    expect(namesIn(usb), hasLength(1));

    usb.deleteSync(recursive: true);
    await lastWas(const Duration(days: 8));
    (await SharedPreferences.getInstance()).remove('auto_backup_tried_main');
    await run();
    expect(await service.lastTrouble(), AutoBackupTrouble.noFolder);
    usb.createSync();
    await run();
    expect(namesIn(usb), isEmpty, reason: 'left alone for some hours');
    expect(await service.backUpNow(phone.db), isNull);
    expect(await service.lastTrouble(), isNull);
  });

  test('a damaged file is not a sound backup', () {
    final file = File(phone.file('x.zip'))..writeAsBytesSync(photo(1));
    expect(isSoundBackup(file.path), isFalse);
    file.writeAsBytesSync(zipOf({
      'manifest.json': jsonBytes({'recipeCount': 2, 'imageCount': 0}),
      'data.json': jsonBytes({
        'cookbooks': [
          {'recipes': <Object>[]},
        ],
      }),
    }));
    expect(isSoundBackup(file.path), isFalse);
  });

  testWidgets('the page offers what is there and asks for Premium only to make one', (tester) async {
    await tester.runAsync(() async {
      File(p.join(inApp().path, 'RecipeSpellbook_Backup_2026-02-01_080000.zip')).writeAsBytesSync([1]);
    });
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AutoBackupScreen(),
      ),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.text('Every week'), findsOneWidget);
    expect(find.text('Saved backups'), findsOneWidget);
    await tester.tap(find.text('Back up now'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
