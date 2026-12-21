<p align="center">
  <img src="https://uploads-ssl.webflow.com/5e2613cf294dc30503dcefb7/5e752025f8c3a31d56a51408_logo_red%20(1).svg" width="350" alt="RevenueCat"/>
<br>

[![pub package](https://img.shields.io/pub/v/purchases_ui_flutter.svg)](https://pub.dartlang.org/packages/purchases_ui_flutter)

## purchases_ui_flutter

*purchases_ui_flutter* allows to use [RevenueCat](https://www.revenuecat.com/)'s paywalls and customer center in your Flutter application. Check our [main SDK](https://pub.dev/packages/purchases_flutter) for more information and our [paywalls documentation](https://www.revenuecat.com/docs/paywalls)

## Installation
To use this plugin, add `purchases_flutter` and `purchases_ui_flutter` as a [dependency in your pubspec.yaml file](https://flutter.io/platform-plugins/).

## Paywalls

Present your paywall like:
```dart
await RevenueCatUI.presentPaywall();
```

or conditionally based on entitlements:
```dart
await RevenueCatUI.presentPaywallIfNeeded("requiredEntitlementId");
```

Embed a full paywall with `PaywallView`, or place an original-template paywall
below your own content with `OriginalTemplatePaywallFooterView` (formerly
`PaywallFooterView`).

On Android, Flutter attempts to use Texture Layer Hybrid Composition by
default, falling back to Hybrid Composition when necessary. If an embedded
view stops rendering on affected Android 10 devices, explicitly select the
more expensive Hybrid Composition mode:
```dart
PaywallView(
  androidPlatformViewMode: AndroidPlatformViewMode.hybridComposition,
);
```

The `androidPlatformViewMode` parameter is also available on
`OriginalTemplatePaywallFooterView`, `PaywallFooterView`, and
`CustomerCenterView`. It is ignored on iOS and macOS. See
[RevenueCat/purchases-flutter#1954](https://github.com/RevenueCat/purchases-flutter/issues/1954)
and [flutter/flutter#160854](https://github.com/flutter/flutter/issues/160854)
for details.

## Customer Center

 Present as a modal (callbacks optional):
```dart
await RevenueCatUI.presentCustomerCenter(
  onRestoreCompleted: (customerInfo) {
    // handle restore success
  },
  onRefundRequestCompleted: (productId, status) {
    // handle refund completion
  },
);

// Or, if you don't need callbacks:
await RevenueCatUI.presentCustomerCenter();
```

Or display inline using the `CustomerCenterView` widget. See the [CustomerCenterView implementation](./lib/views/customer_center_view.dart) for full API details and callback options.

## Checkpoints (Experimental)

> **Experimental**: This API is experimental and may be changed or removed in a future update.

Checkpoints let you gate navigation with flows (often paywalls) defined in the RevenueCat dashboard. Targeting by Checkpoint is in public beta. Configure Purchases with RevenueCat completing purchases before calling `checkpoint()` on iOS 15+ or Android API level 24+.

```dart
final removeCallback = RevenueCatUI.checkpoint(
  'upgrade',
  (result) {
    // Continue to the next screen here. The native SDK decides when the checkpoint passes.
    print('${result.customer} ${result.flow?.obtainedEntitlements} ${result.flow?.obtainedProducts}');
  },
  params: CheckpointParams(
    customVariables: {'level': CustomVariableValue.number(12)},
    presentationMode: FlowPresentationMode.modalSheet,
  ),
);

// Remove the callback when the owning screen is disposed. This does not dismiss native UI.
// removeCallback();
```

The callback is called at most once, only when the checkpoint passes. `result.flow` is `null` when there was nothing to present, such as an unconfigured identifier or no matching rule. Backing out, a blocking failure, or another checkpoint owning presentation does not invoke the callback. Treat a checkpoint as a callback rather than a pending operation to await. The SDK handles error presentation.

Use `result.hasEntitlement('pro')` to check whether an exact entitlement identifier is active in `result.customer`, including entitlements held before the checkpoint. It returns `false` for inactive or missing entitlements and does not fetch updated customer information.

### Custom checkpoint presenters

When a checkpoint rule serves an Offering directly, the SDK uses the presenter from `CheckpointParams.paywallPresenter`, then the default registered with `RevenueCatUI.setPaywallPresenter`. Each checkpoint captures the default when called. If neither presenter is set, the SDK presents the paywall. Pass `null` to `setPaywallPresenter` to clear the default for future calls.

To show a specific RevenueCat Paywall while keeping a custom default presenter, configure the checkpoint rule to serve the Flow containing that Paywall. The SDK presents the Flow itself.

```dart
RevenueCatUI.setPaywallPresenter((params, completion) async {
  // Present your own UI using params.offering, params.customVariables,
  // params.checkpointIdentifier, and params.presentationMode.
  // After dismissing it, report how it ended:
  completion(PaywallPresentationResult.continued);
});
```

Call completion exactly once, after dismissing the app-owned UI. Both `continued` and `closed` allow the native SDK to synchronize purchases before deciding whether the checkpoint passes. `navigatedBack` stops the checkpoint without calling `onPassed`. A returned future alone does not complete presentation. If a presenter throws or its future fails before completion, the checkpoint backs out. Repeated completion calls are ignored.

### Custom error dialogs

Use `RevenueCatUI.setErrorDialogFactory` to register a shared factory for future `RevenueCatUI.checkpoint` calls. Register another factory to replace it, or pass `null` to clear it. Each checkpoint captures its factory when called, so replacement and clearing leave calls in progress unaffected.

Set `CheckpointParams.errorDialogFactory` to override the shared factory for one checkpoint. Omitting it or passing `null` inherits the shared factory. Custom error dialog factories work with native and custom paywall presenters, including when purchase synchronization fails after a paywall closes.

```dart
RevenueCatUI.setErrorDialogFactory(
  (_) => const CheckpointErrorDialogOutcome.show(
    CheckpointErrorDialog(
      message: 'Please try again.',
      primaryButtonTitle: 'OK',
    ),
  ),
);
```

The SDK presents the dialog. Return `CheckpointErrorDialogOutcome.useDefault()` for the SDK's dialog or `CheckpointErrorDialogOutcome.suppress()` to skip it. Factories can return a future. If the factory throws, its future fails, or the dialog content is empty, the SDK shows its default dialog.

See the [sample app’s full navigation example](../revenuecat_examples/purchase_tester/README.md#present-a-checkpoint-paywall-in-a-flutter-route).

Call the removal function when the owning screen is disposed. It cancels queued custom presentations and uses default dialogs for pending or future errors. It does not dismiss an already shown app-owned paywall: dismiss that UI and call its completion as usual, even after removal. The checkpoint's `onPassed` callback will no longer run. Each checkpoint has independent callbacks, so overlapping calls do not overwrite another call's presenter or error factory.

### Requirements
*purchases_ui_flutter* requires XCode 14.0+ and minimum targets iOS 11.0+ and Android 24+. Paywalls will only work on iOS 15.0+ and Android 24+.

## SDK Reference
Our full SDK reference [can be found here](https://pub.dev/documentation/purchases_ui_flutter/latest/).

## Getting Started
For more detailed information, you can view our complete documentation at [docs.revenuecat.com](https://docs.revenuecat.com/docs/flutter).
