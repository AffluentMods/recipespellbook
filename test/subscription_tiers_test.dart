// The plan in use is the higher of what the store says and what the account
// on the server says. Restore, or a late customer-info update, must not take
// a Stripe-bought or server-granted Premium back to Free; an offline Restore
// must say it could not check; and a purchase the server confirms must reach
// the signed-in account (the Account page's plan badge) without a restart.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/providers/subscription_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/revenuecat_service.dart';

const _purchases = MethodChannel('purchases_flutter');

/// RevenueCat's customer info: nothing bought, or the lifetime product.
Map<String, dynamic> _info({bool owns = false}) => {
      'entitlements': {'all': {}, 'active': {}, 'verification': 'NOT_REQUESTED'},
      'allPurchaseDates': {},
      'activeSubscriptions': [],
      'allPurchasedProductIdentifiers': [if (owns) RCConfig.premiumLifetimeId],
      'nonSubscriptionTransactions': [],
      'firstSeen': '',
      'originalAppUserId': 'u1',
      'allExpirationDates': {},
      'requestDate': '',
    };

/// The lifetime product with its entitlement, active or refunded.
Map<String, dynamic> _entitled({required bool active, String product = RCConfig.premiumLifetimeId}) {
  final entitlement = {
    'identifier': 'premium',
    'isActive': active,
    'willRenew': false,
    'latestPurchaseDate': '2026-01-01T00:00:00Z',
    'originalPurchaseDate': '2026-01-01T00:00:00Z',
    'productIdentifier': product,
    'isSandbox': false,
    'ownershipType': 'PURCHASED',
    'store': 'PLAY_STORE',
    'periodType': 'NORMAL',
    'verification': 'NOT_REQUESTED',
  };
  return _info(owns: true)
    ..['entitlements'] = {
      'all': {'premium': entitlement},
      'active': {if (active) 'premium': entitlement},
      'verification': 'NOT_REQUESTED',
    };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final rc = RevenueCatService.instance;

  setUp(() {
    rc.reset();
    AuthService.instance.debugSetSession(const AuthUser(id: 'u1', email: 'cook@example.com'), 'jwt');
  });

  tearDown(() {
    rc.reset();
    AuthService.instance.debugSetSession(null, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_purchases, null);
  });

  group('the tier in use', () {
    test('a store update with nothing bought keeps a server-granted Premium', () {
      rc.setTierFromBackend('premium');
      rc.debugSyncFromCustomerInfo(_info());

      expect(rc.currentTier, SubscriptionTier.premium);
      expect(rc.storeTier, SubscriptionTier.free);
    });

    test('a stale Free from the server keeps a store purchase', () {
      rc.debugSyncFromCustomerInfo(_info(owns: true));
      rc.setTierFromBackend('free');

      expect(rc.currentTier, SubscriptionTier.premium);
    });

    test('the server taking a plan back counts when the store has none', () {
      rc.setTierFromBackend('premium');
      rc.setTierFromBackend('free');
      rc.debugSyncFromCustomerInfo(_info());

      expect(rc.currentTier, SubscriptionTier.free);
    });

    test('a grandfathered family tier from the server is kept over a store Premium', () {
      rc.setTierFromBackend('cloudSyncFamily');
      rc.debugSyncFromCustomerInfo(_info(owns: true));

      expect(rc.currentTier, SubscriptionTier.family);
    });

    test('Google Play base-plan product ID suffix still grants Premium', () {
      final info = _info();
      info['allPurchasedProductIdentifiers'] = ['${RCConfig.premiumLifetimeId}:base-plan'];
      rc.debugSyncFromCustomerInfo(info);

      expect(rc.currentTier, SubscriptionTier.premium);
      expect(rc.storeTier, SubscriptionTier.premium);
    });
  });

  group('refunds', () {
    test('a refunded purchase no longer counts, though it is still listed', () {
      rc.debugSyncFromCustomerInfo(_entitled(active: true));
      expect(rc.storeTier, SubscriptionTier.premium);
      rc.debugSyncFromCustomerInfo(_entitled(active: false));
      expect(rc.storeTier, SubscriptionTier.free);
    });

    test('a base plan of the refunded product does not count either', () {
      final info = _entitled(active: false)
        ..['allPurchasedProductIdentifiers'] = ['${RCConfig.premiumLifetimeId}:base-plan'];
      rc.debugSyncFromCustomerInfo(info);
      expect(rc.storeTier, SubscriptionTier.free);
    });

    test('an owner whose product no entitlement knows keeps the plan', () {
      rc.debugSyncFromCustomerInfo(_entitled(active: false, product: 'something_else'));
      expect(rc.storeTier, SubscriptionTier.premium);
    });
  });

  group('the account changes while the store answers', () {
    void store(Future<Object?> Function(MethodCall) handler) =>
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_purchases, handler);
    Map<String, dynamic> loggedIn({required bool owns}) => {'customerInfo': _info(owns: owns), 'created': false};

    // Without a store key the service starts but does not set the SDK up;
    // the calls after that go to the mock.
    setUp(() => rc.initialize());
    tearDown(() async {
      store((call) async => call.method == 'logOut' ? _info() : null);
      await rc.logout();
    });

    test('the purchases of the person before never reach the next', () async {
      final slow = Completer<Object?>();
      store((call) async {
        if (call.method != 'logIn') return null;
        return (call.arguments as Map)['appUserID'] == 'u1' ? slow.future : loggedIn(owns: false);
      });
      final first = rc.login('u1');
      await rc.login('u2');
      slow.complete(loggedIn(owns: true));
      await first;
      expect(rc.storeTier, SubscriptionTier.free);
    });

    test('a restore that ends after signing out is left out', () async {
      final slow = Completer<Object?>();
      store((call) async => switch (call.method) {
            'logIn' => loggedIn(owns: false),
            'logOut' => _info(),
            'restorePurchases' => slow.future,
            _ => null,
          });
      await rc.login('u1');
      final restore = rc.restorePurchases();
      await rc.logout();
      slow.complete(_info(owns: true));
      await restore;
      expect(rc.storeTier, SubscriptionTier.free);
    });

    test('the plan the server confirms goes only to the account that asked', () async {
      final answer = Completer<http.Response>();
      await http.runWithClient(() async {
        final asked = AuthService.instance.verifySubscription();
        AuthService.instance.debugSetSession(const AuthUser(id: 'u2', email: 'b@example.com'), 'jwt2');
        answer.complete(http.Response(jsonEncode({'tier': 'premium'}), 200));
        expect(await asked, isNull);
      }, () => MockClient((_) => answer.future));
      expect(AuthService.instance.currentUser?.tier, isNot('premium'));
    });
  });

  test('store errors are told apart', () {
    StoreError kind(int code) => RevenueCatService.errorKind(PlatformException(code: '$code'));
    expect(kind(20), StoreError.pending);
    expect(kind(3), StoreError.notAllowed);
    expect(kind(5), StoreError.unavailable);
    expect(kind(7), StoreError.otherAccount);
    expect(kind(10), StoreError.network);
    expect(kind(35), StoreError.network);
    expect(kind(15), StoreError.busy);
    expect(kind(2), StoreError.other);
    expect(RevenueCatService.errorKind(StateError('x')), StoreError.other);
  });

  group('Restore on a phone', () {
    test('finds the Stripe Premium even though the store has nothing', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_purchases, (call) async => call.method == 'restorePurchases' ? _info() : null);
      rc.setTierFromBackend('premium');
      final notifier = SubscriptionNotifier();
      addTearDown(notifier.dispose);

      expect(await notifier.restorePurchases(), isTrue);
      expect(notifier.state.tier, SubscriptionTier.premium);
    });

    test('offline says the check failed, not that nothing was found', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_purchases, (call) async {
        // RevenueCat's NETWORK_ERROR.
        throw PlatformException(code: '10', message: 'Error performing request.', details: {'readableErrorCode': 'NETWORK_ERROR'});
      });
      final notifier = SubscriptionNotifier();
      addTearDown(notifier.dispose);

      await expectLater(notifier.restorePurchases(), throwsA(isA<PurchaseCheckFailed>()));
      expect(notifier.state.isLoading, isFalse);
    });

    test('a store error is reported as a failed restore', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_purchases, (call) async {
        throw PlatformException(code: '2', message: 'There was a problem with the store.');
      });
      final notifier = SubscriptionNotifier();
      addTearDown(notifier.dispose);

      await expectLater(
        notifier.restorePurchases(),
        throwsA(allOf(isA<PlatformException>(), isNot(isA<PurchaseCheckFailed>()))),
      );
    });
  });

  test('a phone purchase the server confirms updates the signed-in account', () async {
    final verified = <String>[];
    AuthUser? applied;
    final notifier = SubscriptionNotifier(onAccountRefreshed: (u) => applied = u);
    addTearDown(notifier.dispose);

    await http.runWithClient(() async {
      rc.debugSyncFromCustomerInfo(_info(owns: true));
      await pumpEventQueue();
    }, () => MockClient((req) async {
          verified.add(req.url.path);
          return http.Response(jsonEncode({'tier': 'premium'}), 200);
        }));

    expect(verified, ['/v1/subscription/verify']);
    expect(applied?.tier, 'premium');
    expect(AuthService.instance.currentUser?.tier, 'premium');
    expect(notifier.state.tier, SubscriptionTier.premium);
  });
}
