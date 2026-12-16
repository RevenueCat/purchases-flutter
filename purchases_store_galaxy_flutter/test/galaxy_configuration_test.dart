import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_store_galaxy_flutter/purchases_store_galaxy_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('purchases_flutter');
  final log = <MethodCall>[];

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          log.add(call);
          return null;
        });
    log.clear();
  });

  test('defaults to the production billing mode', () async {
    final configuration = GalaxyConfiguration('galx_api_key');
    expect(configuration.store, Store.galaxy);

    await Purchases.configure(configuration);

    final arguments = log.single.arguments as Map;
    expect(arguments['apiKey'], 'galx_api_key');
    expect(arguments['store'], 'GALAXY');
    expect(arguments['galaxyBillingMode'], 'PRODUCTION');
  });

  test('sends the billing mode set after construction', () async {
    await Purchases.configure(
      GalaxyConfiguration('galx_api_key')
        ..galaxyBillingMode = GalaxyBillingMode.alwaysFail,
    );

    expect(log.single.arguments['galaxyBillingMode'], 'ALWAYS_FAIL');
  });

  test('purchases_flutter detects this add-on by its plugin class', () {
    const pluginClass =
        'com.revenuecat.purchases_store_galaxy_flutter.PurchasesStoreGalaxyFlutterPlugin';
    final corePlugin = File(
      '../android/src/main/java/com/revenuecat/purchases_flutter/PurchasesFlutterPlugin.java',
    ).readAsStringSync();
    final addOnPlugin = File(
      'android/src/main/java/${pluginClass.replaceAll('.', '/')}.java',
    );

    expect(corePlugin, contains('"$pluginClass"'));
    expect(addOnPlugin.existsSync(), isTrue);
  });
}
