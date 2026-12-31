@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_flutter/web/purchases_flutter_web.dart';
import 'package:web/web.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <String>[];
  String? requestedScriptUrl;
  HTMLScriptElement? sdkScript;
  var lastPurchaseIncludedProductChange = false;
  Map<String, String?>? lastProductChange;

  setUpAll(() {
    // The vendored web SDK isn't served in tests. Loads an empty script in its
    // place and exposes a fake that records the calls made to it.
    final head = document.head!;
    final append = head['append'] as JSFunction;
    head['append'] = ((HTMLScriptElement script) {
      requestedScriptUrl = script.getAttribute('src');
      script.src = 'data:text/javascript,';
      sdkScript = script;
      append.callAsFunction(head, script);
    }).toJS;
    final purchases = JSObject()
      ..['getOfferings'] = (([JSObject? options]) {
        final currency = options == null
            ? null
            : (options['currency'] as JSString).toDart;
        calls.add(
          currency == null
              ? 'getOfferings()'
              : 'getOfferings(currency: $currency)',
        );
        return Future<JSAny?>.value(
          {'all': <String, dynamic>{}, 'current': null}.jsify(),
        ).toJS;
      }).toJS
      ..['purchasePackage'] = ((JSObject options) {
        final currency = (options['currency'] as JSString).toDart;
        calls.add('purchasePackage(currency: $currency)');
        final change = options['productChangeInfo'];
        lastPurchaseIncludedProductChange = change != null;
        if (change != null && change.isA<JSObject>()) {
          final changeObject = change as JSObject;
          String? field(String name) {
            final value = changeObject[name];
            if (value == null || !value.isA<JSString>()) {
              return null;
            }
            return (value as JSString).toDart;
          }

          lastProductChange = {
            'subscriptionId': field('subscriptionId'),
            'productIdentifier': field('productIdentifier'),
            'subscriberToken': field('subscriberToken'),
          };
        } else {
          lastProductChange = null;
        }
        return Future<JSAny?>.value(_purchaseResult.jsify()).toJS;
      }).toJS;
    globalContext['PurchasesHybridMappings'] = JSObject()
      ..['PurchasesCommon'] = (JSObject()
        ..['setProxyUrl'] = ((JSString url) {
          calls.add('setProxyUrl(${url.toDart})');
        }).toJS
        ..['isConfigured'] = (() => true.toJS).toJS
        ..['getInstance'] = (() => purchases).toJS);

    PurchasesFlutterPlugin.registerWith(webPluginRegistrar);
    final plugin = PurchasesFlutterPlugin();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('purchases_flutter'),
      plugin.handleMethodCall,
    );
  });

  setUp(() {
    calls.clear();
    lastPurchaseIncludedProductChange = false;
    lastProductChange = null;
  });

  test('loads the web SDK script from the default asset base', () {
    expect(
      requestedScriptUrl,
      'assets/packages/purchases_flutter/assets/web/'
      'purchases_js_hybrid_mappings.js',
    );
  });

  test('setProxyURL forwards the URL to the web SDK', () async {
    await Purchases.setProxyURL('https://proxy.example.com');

    expect(calls, ['setProxyUrl(https://proxy.example.com)']);
  });

  test('ignores further load and error events for the web SDK script',
      () async {
    await Purchases.setProxyURL('https://proxy.example.com');
    calls.clear();

    final uncaughtErrors = <String>[];
    final onError = ((ErrorEvent event) {
      uncaughtErrors.add(event.message);
      event.preventDefault();
    }).toJS;
    window.addEventListener('error', onError);
    addTearDown(() => window.removeEventListener('error', onError));

    sdkScript!
      ..dispatchEvent(Event('load'))
      ..dispatchEvent(Event('error'));

    expect(uncaughtErrors, isEmpty);

    await Purchases.setProxyURL('https://proxy.example.com');
    expect(calls, ['setProxyUrl(https://proxy.example.com)']);
  });

  test(
    'getOfferings forwards currency to purchases-js hybrid mappings',
    () async {
      await Purchases.getOfferings(currency: 'EUR');

      expect(calls, ['getOfferings(currency: EUR)']);
    },
  );

  test(
    'getOfferings without currency calls purchases-js without options',
    () async {
      await Purchases.getOfferings();

      expect(calls, ['getOfferings()']);
    },
  );

  test(
    'purchasePackage forwards currency to purchases-js hybrid mappings',
    () async {
      await const MethodChannel('purchases_flutter').invokeMethod<void>(
        'purchasePackage',
        {
          'packageIdentifier': 'monthly',
          'currency': 'EUR',
          'presentedOfferingContext': {'offeringIdentifier': 'default'},
        },
      );

      expect(calls, ['purchasePackage(currency: EUR)']);
      expect(lastPurchaseIncludedProductChange, isFalse);
    },
  );

  test('purchase forwards an existing subscriber upgrade', () async {
    await Purchases.purchase(
      PurchaseParams.package(
        _monthlyPackage(),
        webProductChangeInfo: const WebBillingProductChangeInfo(
          subscriptionId: 'sub_monthly',
          subscriberToken: 'subscriber-token',
        ),
      ),
    );

    expect(lastProductChange, {
      'subscriptionId': 'sub_monthly',
      'productIdentifier': null,
      'subscriberToken': 'subscriber-token',
    });
  });

  test('purchase forwards an existing subscriber downgrade', () async {
    await Purchases.purchase(
      PurchaseParams.package(
        _monthlyPackage(),
        webProductChangeInfo: const WebBillingProductChangeInfo(
          productIdentifier: 'premium_monthly',
          subscriberToken: 'subscriber-token',
        ),
      ),
    );

    expect(lastProductChange, {
      'subscriptionId': null,
      'productIdentifier': 'premium_monthly',
      'subscriberToken': 'subscriber-token',
    });
  });

  test('purchase omits product change information for a new purchase',
      () async {
    await Purchases.purchase(PurchaseParams.package(_monthlyPackage()));

    expect(lastPurchaseIncludedProductChange, isFalse);
    expect(calls, ['purchasePackage(currency: USD)']);
  });

  test(
      'purchase still sends an empty product change when every field is blank',
      () async {
    await Purchases.purchase(
      PurchaseParams.package(
        _monthlyPackage(),
        webProductChangeInfo: const WebBillingProductChangeInfo(
          subscriptionId: '   ',
          subscriberToken: '',
        ),
      ),
    );

    expect(lastPurchaseIncludedProductChange, isTrue);
    expect(lastProductChange, {
      'subscriptionId': null,
      'productIdentifier': null,
      'subscriberToken': null,
    });
  });

  test('Play product change info is not sent as a web product change',
      () async {
    await Purchases.purchase(
      PurchaseParams.package(
        _monthlyPackage(),
        productChangeInfo: const StoreProductChangeInfo(
          'premium_monthly',
          replacementMode: StoreReplacementMode.deferred,
        ),
      ),
    );

    expect(lastPurchaseIncludedProductChange, isFalse);
  });

  test('a non-map product change is forwarded empty instead of dropped',
      () async {
    await const MethodChannel('purchases_flutter').invokeMethod<void>(
      'purchasePackage',
      {
        'packageIdentifier': 'monthly',
        'currency': 'USD',
        'presentedOfferingContext': {'offeringIdentifier': 'default'},
        'webProductChangeInfo': 'not-a-map',
      },
    );

    expect(lastPurchaseIncludedProductChange, isTrue);
    expect(lastProductChange, {
      'subscriptionId': null,
      'productIdentifier': null,
      'subscriberToken': null,
    });
  });
}

Package _monthlyPackage() => const Package(
      'monthly',
      PackageType.monthly,
      StoreProduct(
        'premium_annual',
        'Annual',
        'Annual',
        99.99,
        r'$99.99',
        'USD',
      ),
      PresentedOfferingContext('default', null, null),
    );

const _purchaseResult = <String, dynamic>{
  'customerInfo': {
    'originalAppUserId': 'app-user',
    'entitlements': {
      'all': <String, dynamic>{},
      'active': <String, dynamic>{},
      'verification': 'NOT_REQUESTED',
    },
    'activeSubscriptions': <String>[],
    'allExpirationDates': <String, String>{},
    'allPurchasedProductIdentifiers': <String>[],
    'firstSeen': '2021-01-09T14:48:00.000Z',
    'requestDate': '2021-04-09T14:48:00.000Z',
    'allPurchaseDates': <String, String>{},
    'nonSubscriptionTransactions': <Map<String, String>>[],
  },
  'transaction': {
    'transactionIdentifier': 'txn',
    'productIdentifier': 'premium_annual',
    'purchaseDate': '2021-04-09T14:48:00.000Z',
  },
};
