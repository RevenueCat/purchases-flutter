<p align="center">
  <img src="https://uploads-ssl.webflow.com/5e2613cf294dc30503dcefb7/5e752025f8c3a31d56a51408_logo_red%20(1).svg" width="350" alt="RevenueCat"/>
<br>

[![pub package](https://img.shields.io/pub/v/purchases_store_galaxy_flutter.svg)](https://pub.dartlang.org/packages/purchases_store_galaxy_flutter)

## purchases_store_galaxy_flutter

*purchases_store_galaxy_flutter* adds support for the Galaxy Store to [purchases_flutter](https://pub.dev/packages/purchases_flutter). The Galaxy Store can only be used on Galaxy devices.

## Installation

Add `purchases_flutter` and `purchases_store_galaxy_flutter` as dependencies in your `pubspec.yaml`, using the same version for both.

## Usage

Configure `Purchases` with a `GalaxyConfiguration` and the API key of your RevenueCat Galaxy Store app:

```dart
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_store_galaxy_flutter/purchases_store_galaxy_flutter.dart';

await Purchases.configure(
  GalaxyConfiguration('galx_...')
    // PRODUCTION by default. TEST and ALWAYS_FAIL are for testing.
    ..galaxyBillingMode = GalaxyBillingMode.test,
);
```

`GalaxyConfiguration` is the only way to use the Galaxy Store: `Purchases.configure` throws a `PlatformException` with if `store` is set to `Store.galaxy` on a plain `PurchasesConfiguration`.
