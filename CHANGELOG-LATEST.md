## Checkpoints public beta

The Flutter SDK now supports the public beta of Targeting by Checkpoint on iOS and Android. Use `RevenueCatUI.checkpoint` from `purchases_ui_flutter` to mark a moment in your app, such as `onboarding_completed`.

From the RevenueCat dashboard, set rules for what each audience sees at that moment. You can show a RevenueCat Flow or paywall, return an Offering for a custom paywall, or let the customer continue. You can change these rules without shipping an app update.

See the [Targeting by Checkpoint documentation](https://www.revenuecat.com/docs/tools/targeting/checkpoints) to get started.

## RevenueCat SDK
### 📦 Dependency Updates
* \[AUTOMATIC BUMP\] Updates purchases-hybrid-common to 21.9.0 ([`b97f89d`](https://github.com/RevenueCat/purchases-flutter/commit/b97f89d7952da6b36e4298319eed581bf8d3ad6b)) via RevenueCat Git Bot (@RCGitBot) ([RevenueCat/purchases-flutter_internal#118](https://github.com/RevenueCat/purchases-flutter_internal/pull/118))
  * [Android 11.10.0](https://github.com/RevenueCat/purchases-android/releases/tag/11.10.0)
  * [Android 11.9.0](https://github.com/RevenueCat/purchases-android/releases/tag/11.9.0)
  * [Android 11.8.0](https://github.com/RevenueCat/purchases-android/releases/tag/11.8.0)
  * [iOS 5.110.0](https://github.com/RevenueCat/purchases-ios/releases/tag/5.110.0)
  * [iOS 5.109.0](https://github.com/RevenueCat/purchases-ios/releases/tag/5.109.0)
  * [iOS 5.108.1](https://github.com/RevenueCat/purchases-ios/releases/tag/5.108.1)
  * [iOS 5.108.0](https://github.com/RevenueCat/purchases-ios/releases/tag/5.108.0)
  * [Web 1.83.0](https://github.com/RevenueCat/purchases-js/releases/tag/1.83.0)
  * [Web 1.82.0](https://github.com/RevenueCat/purchases-js/releases/tag/1.82.0)
* \[RENOVATE\] Update dependency revenuecat to v6.7.0 ([`67b5779`](https://github.com/RevenueCat/purchases-flutter/commit/67b577974db936f51b1d7907c1b0d4c288794df3)) via RevenueCat Git Bot (@RCGitBot) ([RevenueCat/purchases-flutter_internal#116](https://github.com/RevenueCat/purchases-flutter_internal/pull/116))
* \[RENOVATE\] Update dependency fastlane-plugin-revenuecat_internal to v0.8.0 ([`5c96f89`](https://github.com/RevenueCat/purchases-flutter/commit/5c96f894772870efa8b96489265ce73ba324dde8)) via RevenueCat Git Bot (@RCGitBot) ([RevenueCat/purchases-flutter_internal#117](https://github.com/RevenueCat/purchases-flutter_internal/pull/117))
* \[RENOVATE\] Update dependency fastlane-plugin-revenuecat_internal to v0.7.0 ([`cc5f131`](https://github.com/RevenueCat/purchases-flutter/commit/cc5f131ba637e20f5bc178eb98e5add4412d8c95)) via RevenueCat Git Bot (@RCGitBot) ([RevenueCat/purchases-flutter_internal#114](https://github.com/RevenueCat/purchases-flutter_internal/pull/114))
* \[RENOVATE\] Update dependency revenuecat to v6.6.0 ([`0d32172`](https://github.com/RevenueCat/purchases-flutter/commit/0d321726e0feccb6c50e14213ebcc7e1de393b11)) via RevenueCat Git Bot (@RCGitBot) ([RevenueCat/purchases-flutter_internal#112](https://github.com/RevenueCat/purchases-flutter_internal/pull/112))
* \[AUTOMATIC BUMP\] Updates purchases-hybrid-common to 21.8.0 ([`b11d3d3`](https://github.com/RevenueCat/purchases-flutter/commit/b11d3d35c3827165fc3cd78f3656c808bba8b012)) via RevenueCat Git Bot (@RCGitBot) ([RevenueCat/purchases-flutter_internal#113](https://github.com/RevenueCat/purchases-flutter_internal/pull/113))
* \[AUTOMATIC BUMP\] Updates purchases-hybrid-common to 21.7.1 ([`71a433f`](https://github.com/RevenueCat/purchases-flutter/commit/71a433f347b028a133b741631b932dd414532324)) via RevenueCat Git Bot (@RCGitBot) ([RevenueCat/purchases-flutter_internal#110](https://github.com/RevenueCat/purchases-flutter_internal/pull/110))

### 🔄 Other Changes
* chore(checkpoints): use the experimental API convention ([`be414c8`](https://github.com/RevenueCat/purchases-flutter/commit/be414c8aa1e59192ab4506c443532f5571d74dbd)) via Cesar de la Vega (@vegaro) ([RevenueCat/purchases-flutter_internal#107](https://github.com/RevenueCat/purchases-flutter_internal/pull/107))
