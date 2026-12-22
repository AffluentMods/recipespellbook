// The Premium page never names a price it does not know, lists what Premium
// adds (not the free shared shopping lists), and explains a failed purchase
// in plain words.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/services/revenuecat_service.dart';
import 'package:recipespellbook/ui/screens/premium/paywall_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _purchases = MethodChannel('purchases_flutter');

Map<String, dynamic> _offerings(String price) {
  final package = {
    'identifier': r'$rc_lifetime',
    'packageType': 'LIFETIME',
    'product': {
      'identifier': RCConfig.premiumLifetimeId,
      'description': '',
      'title': 'Premium',
      'price': 8.99,
      'priceString': price,
      'currencyCode': 'CAD',
    },
    'offeringIdentifier': 'default',
    'presentedOfferingContext': {'offeringIdentifier': 'default'},
  };
  final offering = {
    'identifier': 'default',
    'serverDescription': '',
    'metadata': <String, Object>{},
    'availablePackages': [package],
    'lifetime': package,
  };
  return {
    'all': {'default': offering},
    'current': offering,
  };
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PaywallScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('on a computer no price is made up, and only real extras are listed', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await open(tester);
    expect(find.textContaining(r'$'), findsNothing);
    expect(find.text('Get Premium'), findsOneWidget);
    expect(find.text('You see the price before you pay.'), findsOneWidget);
    expect(find.text('Make your own theme'), findsOneWidget);
    expect(find.text('Automatic backups'), findsOneWidget);
    expect(find.text('Shared cookbooks'), findsOneWidget);
    expect(find.textContaining('shopping list'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets("on a phone the store's price shows, and without it a retry", (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    var storeDown = true;
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_purchases, (call) async {
      if (call.method != 'getOfferings') return null;
      if (storeDown) throw PlatformException(code: '10');
      return _offerings(r'CA$8.99');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_purchases, null));
    await RevenueCatService.instance.initialize();

    await open(tester);
    expect(find.textContaining(r'$'), findsNothing);
    expect(find.text('Get Premium'), findsOneWidget);
    storeDown = false;
    await tester.tap(find.text('Load the price again'));
    await tester.pumpAndSettle();
    expect(find.text(r'Get Premium: CA$8.99'), findsOneWidget);
    expect(find.text('Load the price again'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('every store error has its own plain sentence', (tester) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final texts = {for (final kind in StoreError.values) storeErrorText(l10n, kind)};
    expect(texts, hasLength(StoreError.values.length));
    expect(texts.where((t) => t.contains('Exception') || t.contains('Error')), isEmpty);
  });
}
