import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_store_galaxy_flutter/purchases_store_galaxy_flutter.dart';

// ignore_for_file: unused_element
// ignore_for_file: unused_local_variable
class _PurchasesStoreGalaxyFlutterApiTest {
  void _checkGalaxyConfiguration() async {
    GalaxyConfiguration configuration = GalaxyConfiguration('api_key')
      ..galaxyBillingMode = GalaxyBillingMode.test;
    PurchasesConfiguration purchasesConfiguration = configuration;
    GalaxyBillingMode billingMode = configuration.galaxyBillingMode;
    await Purchases.configure(configuration);
  }

  void _checkGalaxyBillingMode(GalaxyBillingMode mode) {
    switch (mode) {
      case GalaxyBillingMode.production:
      case GalaxyBillingMode.test:
      case GalaxyBillingMode.alwaysFail:
        break;
    }
    String value = mode.value;
  }
}
