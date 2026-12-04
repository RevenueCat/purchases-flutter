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
        return Future<JSAny?>.value(<String, dynamic>{}.jsify()).toJS;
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

  setUp(calls.clear);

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
    },
  );
}
