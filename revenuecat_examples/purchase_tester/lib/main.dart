import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_flutter_example/src/constant.dart';
import 'package:purchases_store_galaxy_flutter/purchases_store_galaxy_flutter.dart';

import 'store_config.dart';
import 'src/app.dart';
import 'src/galaxy_billing_mode_screen.dart';

void main() async {
  if (kIsWeb) {
    StoreConfig(
      store: Store.rcBilling,
      apiKey: webApiKey,
    );
  } else if (Platform.isIOS || Platform.isMacOS) {
    StoreConfig(
      store: Store.appStore,
      apiKey: appleApiKey,
    );
  } else if (Platform.isAndroid) {
    // Run the app passing --dart-define=amazon=true or --dart-define=galaxy=true
    const useAmazon = bool.fromEnvironment("amazon");
    const useGalaxy = bool.fromEnvironment("galaxy");
    if (useGalaxy) {
      StoreConfig(store: Store.galaxy, apiKey: galaxyApiKey);
    } else if (useAmazon) {
      StoreConfig(store: Store.amazon, apiKey: amazonApiKey);
    } else {
      StoreConfig(store: Store.playStore, apiKey: googleApiKey);
    }
  }
  WidgetsFlutterBinding.ensureInitialized();

  if (StoreConfig.isForGalaxyStore()) {
    // Choose the Galaxy billing mode before configuring the SDK.
    runApp(GalaxyBillingModeScreen(onSelected: (galaxyBillingMode) async {
      await _configureSDK(galaxyBillingMode: galaxyBillingMode);
      runApp(const PurchaseTester());
    }));
    return;
  }

  await _configureSDK();
  runApp(const PurchaseTester());
}

Future<void> _configureSDK({GalaxyBillingMode? galaxyBillingMode}) async {
  await Purchases.setLogLevel(LogLevel.debug);

  if (proxyUrl.isNotEmpty) {
    await Purchases.setProxyURL(proxyUrl);
  }

  PurchasesConfiguration configuration;
  if (StoreConfig.isForGalaxyStore()) {
    configuration = GalaxyConfiguration(StoreConfig.instance.apiKey)
      ..galaxyBillingMode = galaxyBillingMode!;
  } else if (StoreConfig.isForAmazonAppstore()) {
    configuration = AmazonConfiguration(StoreConfig.instance.apiKey);
  } else {
    configuration = PurchasesConfiguration(StoreConfig.instance.apiKey);
  }

  if (testAppUserId.isNotEmpty) {
    configuration.appUserID = testAppUserId;
  }

  configuration.entitlementVerificationMode =
      EntitlementVerificationMode.informational;
  configuration.pendingTransactionsForPrepaidPlansEnabled = true;
  if (purchasesAreCompletedByMyApp) {
    configuration.purchasesAreCompletedBy = PurchasesAreCompletedByMyApp(
      storeKitVersion: StoreKitVersion.storeKit2,
    );
  }
  await Purchases.configure(configuration);

  await Purchases.enableAdServicesAttributionTokenCollection();
}
