import 'package:purchases_flutter/purchases_flutter.dart';
// ignore: implementation_imports
import 'package:purchases_flutter/src/galaxy_store_setup.dart';

/// Represents the operation mode used by the Galaxy Store.
///
/// This allows you to specify whether the app should operate in
/// real production mode, test mode, or a mode that forces failures for
/// debugging and QA purposes.
///
/// Please ensure that you always provide the production value when submitting your app for beta testing
/// or normal app distribution.
///
/// Refer to https://developer.samsung.com/iap/programming-guide/iap-helper-programming.html
/// for more information.
enum GalaxyBillingMode {
  /// Process purchases with the production environment. Financial transactions occur for successful requests.
  /// Use this mode when submitting your app for beta or production distribution.
  production('PRODUCTION'),

  /// Payment requests are processed normally, except no financial transactions occur, and successful purchase
  /// results are always returned.
  ///
  /// To test in-app purchases, testers must be added as License Testers in the seller’s Seller Portal
  /// account. When operating as a tester, in-app items are available at no cost. Users not designated as a
  /// tester will receive an error if they attempt to purchase an in-app product in this mode.
  ///
  /// Do not submit your app for beta or production distribution with this mode enabled.
  test('TEST'),

  /// All IAP requests fail in this mode. Useful for testing error scenarios.
  alwaysFail('ALWAYS_FAIL');

  const GalaxyBillingMode(this.value);

  final String value;
}

/// A [PurchasesConfiguration] that configures the plugin to use the
/// Samsung Galaxy Store. Android only. Use an API key of your RevenueCat
/// Galaxy Store app.
class GalaxyConfiguration extends PurchasesConfiguration {
  GalaxyConfiguration(super.apiKey) {
    store = Store.galaxy;
    galaxyStoreSetup[this] =
        () => GalaxyStoreSetup(galaxyBillingMode: galaxyBillingMode.value);
  }

  /// How purchases are processed by the Galaxy Store.
  /// Defaults to [GalaxyBillingMode.production].
  GalaxyBillingMode galaxyBillingMode = GalaxyBillingMode.production;
}
