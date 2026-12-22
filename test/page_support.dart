// Whole pages of the app for tests that look at every page: a small library, a
// stand-in server, and the size, text size, language and theme to show it in.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/safety_copies.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/auto_backup_service.dart';
import 'package:recipespellbook/services/family_service.dart';
import 'package:recipespellbook/services/ingredient_resolver_service.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/settings/auto_backup_screen.dart';
import 'package:recipespellbook/ui/screens/settings/safety_copies_screen.dart';
import 'package:recipespellbook/ui/shell/app_shell.dart';
import 'package:recipespellbook/utils/text_scale.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The test font is a square per letter, twice as wide as real text. Use the
/// font an Android phone draws with, from the Flutter that runs the test.
Future<void> loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final loader = FontLoader('Roboto');
  for (final style in ['Regular', 'Medium', 'Bold']) {
    final file = File('$root/bin/cache/artifacts/material_fonts/roboto-${style.toLowerCase()}.ttf');
    if (file.existsSync()) loader.addFont(file.readAsBytes().then((b) => ByteData.sublistView(b)));
  }
  await loader.load();
  final icons = File('$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(icons.readAsBytes().then((b) => ByteData.sublistView(b)))).load();
  }
  final serif = FontLoader('Fraunces')..addFont(rootBundle.load('assets/fonts/Fraunces-Variable.ttf'));
  await serif.load();
}

Future<void> settle(WidgetTester tester, {int rounds = 5}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void fakePlatform() {
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  for (final name in ['toggle', 'isEnabled']) {
    messenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.$name',
      (_) async => const StandardMessageCodec().encodeMessage(<Object?>[false]),
    );
  }
}

Future<AppDatabase> library() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  await db.select(db.cookbooks).get();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  for (var i = 0; i < 6; i++) {
    await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: 'r$i',
          cookbookId: 'starter',
          title: i == 0 ? 'Slow roasted tomato and white bean stew' : 'Chicken pie $i',
          description: const drift.Value('A warm bowl for a cold evening, good for the freezer too.'),
          servings: const drift.Value('4'),
          prepTimeMinutes: const drift.Value(25),
          cookTimeMinutes: const drift.Value(95),
          courseId: const drift.Value('main'),
          categoryId: const drift.Value('soup'),
          rating: const drift.Value(4),
          isFavorite: const drift.Value(true),
          lastViewedAt: drift.Value(now),
          notes: const drift.Value('Better the next day.'),
          nutritionJson: const drift.Value('{"calories":500,"protein":20,"carbohydrates":60,"fat":10}'),
        ));
  }
  const names = ['white beans', 'roasted red peppers', 'extra virgin olive oil'];
  for (var i = 0; i < names.length; i++) {
    await db.into(db.ingredients).insert(IngredientsCompanion.insert(
        id: 'i$i', recipeId: 'r0', sortOrder: i, name: names[i], amount: const drift.Value('250'), unit: const drift.Value('g')));
    await db.into(db.shoppingListItems).insert(ShoppingListItemsCompanion.insert(
        id: 's$i', listId: 'list_default', name: names[i], quantity: const drift.Value('250'), unit: const drift.Value('g')));
  }
  const steps = ['Roast the tomatoes for 40 minutes until they are soft.', 'Stir in the beans and simmer.', 'Serve.'];
  for (var i = 0; i < steps.length; i++) {
    await db.into(db.steps).insert(StepsCompanion.insert(id: 'p$i', recipeId: 'r0', sortOrder: i, instruction: steps[i]));
  }
  for (final (type, recipe) in [('Breakfast', 'r1'), ('Lunch', null), ('Dinner', 'r0')]) {
    await db.into(db.mealPlans).insert(MealPlansCompanion.insert(
          id: 'm$type',
          date: today,
          mealType: drift.Value(type),
          recipeId: drift.Value(recipe),
          customMeal: drift.Value(recipe == null ? 'Leftovers from the weekend' : null),
        ));
  }
  return db;
}

/// Two recipes with a link between them, as the list generator gets them.
RecipeResolutionResult resolvedRecipes() {
  ResolvedIngredient ingredient(int i, String name) => ResolvedIngredient(
        ingredient: Ingredient(id: 'g$i', recipeId: 'r0', sortOrder: i, amount: '2', unit: 'cups', name: name),
        sourceRecipeId: 'r0',
        sourceRecipeName: 'Slow roasted tomato and white bean stew',
      );
  return RecipeResolutionResult(
    recipes: [
      ResolvedRecipeNode(
        recipeId: 'r0',
        title: 'Slow roasted tomato and white bean stew',
        directIngredients: [ingredient(0, 'flour'), ingredient(1, 'crushed roasted tomatoes')],
        linkedIngredients: const [],
      ),
    ],
    conflicts: const [],
  );
}

/// The community, a family of two, and "not found" for everything else.
MockClient standInServer() => MockClient((request) async {
      http.Response json(Object body, [int status = 200]) =>
          http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});
      final path = request.url.path;
      if (path == '/v1/community/recipes') {
        return json({
          'recipes': [
            for (var i = 0; i < 6; i++) {'id': 'c$i', 'title': 'Smoky aubergine and chickpea traybake $i', 'servings': '4'},
          ],
          'page': 1,
          'total': 6,
          'totalPages': 1,
        });
      }
      if (path == '/v1/family') {
        return json({
          'family': {
            'id': 'f1',
            'name': 'The Cooks of the long street',
            'ownerId': 'me',
            'inviteCode': 'CODE1234',
            'maxMembers': 30,
            'myRole': 'owner',
            'members': [
              {'userId': 'me', 'name': 'Me', 'role': 'owner'},
              {'userId': 'kim', 'name': 'Kimberley Longname', 'role': 'member'},
            ],
          },
        });
      }
      return json({'error': 'not found'}, 404);
    });

const phone = Size(360, 740);
const tablet = Size(820, 1180);
const desktop = Size(1280, 800);

/// Shows [page] and runs [body] with it on screen, then takes it all down.
Future<void> withPage(
  WidgetTester tester,
  Widget page, {
  Size size = phone,
  double scale = 1,
  Locale locale = const Locale('en'),
  Map<String, Object> prefs = const {},
  bool shell = false,
  bool signedIn = false,
  bool calm = false,
  ThemeData? theme,
  List<Override> overrides = const [],
  required Future<void> Function() body,
}) async {
  if (size.width >= 1000) debugDefaultTargetPlatformOverride = TargetPlatform.windows;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The first-run book lies over Home until it has been shown once.
  SharedPreferences.setMockInitialValues({'default_recipes_offered': true, ...prefs});
  fakePlatform();
  FamilyService.instance.reset();
  if (signedIn) AuthService.instance.debugSetSession(const AuthUser(id: 'me', email: 'me@example.com'), 'jwt');
  await tester.runAsync(loadRoboto);
  final db = (await tester.runAsync(library))!;
  final router = GoRouter(routes: [
    if (shell)
      ShellRoute(
        builder: (_, _, child) => AppShell(child: child),
        routes: [GoRoute(path: '/', builder: (_, _) => page)],
      )
    else
      GoRoute(path: '/', builder: (_, _) => page),
  ]);
  final at = DateTime(2026, 12, 1, 8, 30);
  await http.runWithClient(() async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        safetyCopiesProvider.overrideWith((ref) async => [
              for (final reason in SafetyReason.values) SafetyCopy(path: 'x', library: 'main', at: at, reason: reason),
            ]),
        autoBackupStatusProvider.overrideWith((ref) async => (
              settings: const AutoBackupSettings(folder: '/storage/emulated/0/Documents/A folder with a long name'),
              last: at,
              trouble: AutoBackupTrouble.noFolder,
              backups: [SavedBackup(path: '/a/b.zip', at: at, bytes: 123456789)],
            )),
        ...overrides,
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        theme: theme ?? AppTheme.lightTheme(AppColorTheme.values.first),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: AppTextScaler(TextScaler.noScaling, scale),
            disableAnimations: calm,
          ),
          child: child!,
        ),
      ),
    ));
    await settle(tester);
    try {
      await body();
    } finally {
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
      await tester.pump(const Duration(seconds: 9));
      router.dispose();
      AuthService.instance.debugSetSession(null, null);
      await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
      debugDefaultTargetPlatformOverride = null;
    }
  }, standInServer);
}

/// Scrolls every list on screen to its end, so all of it is laid out.
Future<void> scrollThrough(WidgetTester tester) async {
  for (final list in find.byType(Scrollable).evaluate().toList()) {
    if (!list.mounted) continue;
    final state = (list as StatefulElement).state as ScrollableState;
    if (!state.mounted || !state.position.hasContentDimensions || state.position.axis != Axis.vertical) continue;
    for (var i = 0; i < 12 && state.mounted && state.position.extentAfter > 0; i++) {
      state.position.jumpTo((state.position.pixels + 400).clamp(0, state.position.maxScrollExtent));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
  await settle(tester, rounds: 2);
}

/// Runs [body] and returns what ran out of its box meanwhile.
Future<Set<String>> overflowsDuring(Future<void> Function() body) async {
  final found = <String>{};
  final report = FlutterError.onError;
  FlutterError.onError = (details) {
    final text = details.toString();
    if (!text.contains('overflowed')) return report?.call(details);
    final where = RegExp(r'(\w+):file:///\S+/(lib/\S+)').firstMatch(text);
    final by = RegExp(r'overflowed by (.*)\.').firstMatch(text)?.group(1);
    found.add('${where?.group(1)} ${where?.group(2)} by $by');
  };
  try {
    await body();
  } finally {
    FlutterError.onError = report;
  }
  return found;
}

/// A page to look at, and what it needs around it.
class TestPage {
  final Widget page;
  final Map<String, Object> prefs;
  final bool shell;
  final bool signedIn;

  /// What to do on the page before looking at it.
  final Future<void> Function(WidgetTester)? then;
  const TestPage(this.page, {this.prefs = const {}, this.shell = false, this.signedIn = false, this.then});
}

/// Fails when anything on [p] runs out of its box.
Future<void> expectFits(WidgetTester tester, TestPage p, Size size, double scale, Locale locale) async {
  final found = await overflowsDuring(() => withPage(
        tester,
        p.page,
        size: size,
        scale: scale,
        locale: locale,
        prefs: p.prefs,
        shell: p.shell,
        signedIn: p.signedIn,
        body: () async {
          await p.then?.call(tester);
          await scrollThrough(tester);
        },
      ));
  expect(found, isEmpty, reason: '${size.width.round()} wide, $scale, ${locale.languageCode}');
}

/// One test per page and device, in English and German, at 1.5 and 2.0.
void bigTextTests(Map<String, TestPage> pages, List<(String, Size)> devices) {
  for (final MapEntry(key: name, value: p) in pages.entries) {
    for (final (device, size) in devices) {
      testWidgets('$name fits $device with large text', (tester) async {
        for (final locale in const [Locale('en'), Locale('de')]) {
          for (final scale in [1.5, 2.0]) {
            await expectFits(tester, p, size, scale, locale);
          }
        }
      }, timeout: const Timeout(Duration(seconds: 120)));
    }
  }
}

/// The colour each text is written in against the colour behind it: 4.5 to 1,
/// 3 to 1 for large text. The ready-made textContrastGuideline guesses both
/// from the pixels of the whole control, and takes the edges of thin letters
/// or a wide field's border for the text.
class ReadableTextGuideline extends AccessibilityGuideline {
  /// Words that are left alone, and why is said where they are named.
  final Set<String> except;
  const ReadableTextGuideline({this.except = const {}});

  @override
  String get description => 'Text stands out from what is behind it';

  @override
  Future<Evaluation> evaluate(WidgetTester tester) async {
    var result = const Evaluation.pass();
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    late ByteData pixels;
    late int width, height;
    await tester.binding.runAsync(() async {
      final image = await layer.toImage(Offset.zero & view.size);
      (width, height) = (image.width, image.height);
      pixels = (await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!;
      image.dispose();
    });
    for (final element in find.byType(RichText).hitTestable().evaluate()) {
      final box = element.renderObject! as RenderParagraph;
      final text = box.text;
      if (text is! TextSpan || !RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(text.toPlainText())) continue;
      if (except.contains(text.toPlainText())) continue;
      TextStyle? style;
      text.visitChildren((span) {
        style = span is TextSpan ? (text.style ?? const TextStyle()).merge(span.style) : null;
        return false;
      });
      final color = style?.color;
      if (color == null || style!.fontFamily == 'MaterialIcons') continue;
      final at = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
      if (at.left < 0 || at.top < 0 || at.right > width || at.bottom > height) continue;
      final seen = <int, int>{};
      var all = 0;
      for (var y = at.top.floor(); y < at.bottom; y++) {
        for (var x = at.left.floor(); x < at.right; x++) {
          all++;
          seen.update(pixels.getUint32((y * width + x) * 4), (n) => n + 1, ifAbsent: () => 1);
        }
      }
      // The test font fills whole squares with ink, so that is not the ground.
      final inkPixel = (color.toARGB32() << 8 & 0xFFFFFFFF) | (color.toARGB32() >>> 24);
      final ground = seen.entries.where((e) => e.key != inkPixel);
      if (ground.isEmpty) continue;
      final most = ground.reduce((a, b) => a.value >= b.value ? a : b);
      if (most.value < all * 0.2) continue; // On a photo.
      final rgba = most.key;
      final behind = Color.fromARGB(255, rgba >> 24, (rgba >> 16) & 0xFF, (rgba >> 8) & 0xFF);
      final ink = Color.alphaBlend(color, behind);
      final (a, b) = (ink.computeLuminance(), behind.computeLuminance());
      final ratio = a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
      final fontSize = style!.fontSize ?? 14;
      final bold = (style!.fontWeight ?? FontWeight.normal).value >= 700;
      final need = fontSize >= 18 || (bold && fontSize >= 14) ? 3.0 : 4.5;
      if (ratio < need - 0.01) {
        result += Evaluation.fail('"${text.toPlainText()}" ${ratio.toStringAsFixed(2)} ink=$ink behind=$behind at $at\n');
      }
    }
    return result;
  }
}
