This project is a starting point for a Flutter application with a RevenueCat integration. For help 
getting started with, view our [online documentation](https://docs.revenuecat.com).

## Inspect configured ad rewards

Configure the tester with your RevenueCat project as usual. Supply your ad unit
through `RC_TEST_AD_UNIT_ID` using a local `--dart-define` or
`--dart-define-from-file` configuration; keep real IDs and SDK keys out of
committed source.

Tap the gift icon (**Configured Ad Rewards**) in the Upsell or Cats screen's
app bar, then tap **Get configured rewards**. The button is disabled if no ad
unit is configured. No ad needs to be loaded or watched.

The screen calls `Purchases.getAdRewards` with the configured ID unchanged and
shows the primary reward and additional rewards in order, including virtual
currency amounts, entitlement durations, and unsupported reward types. It
distinguishes unavailable/malformed configuration from a successful lookup with
no configured reward. Repeat the lookup to exercise native caching/fetching.

Use a project with configured rewarded-ad rewards to inspect real values.
To test the no-reward result, run with an unmatched ID in your local configuration.
For ad loading, playback, tracking, and earned-reward verification, use the
separate [`ads_tester`](../ads_tester/README.md) app.

## Present a checkpoint paywall in a Flutter route

**Experimental**: This API is experimental and may be changed or removed in a future update. Import `package:purchases_ui_flutter/purchases_ui_flutter.dart`; no Dart opt-in is required.

Targeting by Checkpoint is in public beta. Run this example on iOS 15+ or Android API level 24+ and configure Purchases with RevenueCat completing purchases before calling `checkpoint()`.

Set `paywallPresenter` and `errorDialogFactory` together to customize both for one checkpoint, including synchronization errors after the paywall completes. This example hosts `PaywallView` in an app-owned Flutter route; you can replace it with your own purchase UI.

```dart
VoidCallback showUpgradeCheckpoint(BuildContext context) {
  final navigator = Navigator.of(context);

  return RevenueCatUI.checkpoint(
    'upgrade',
    (result) {
      // Continue navigation after the native SDK passes the checkpoint.
    },
    params: CheckpointParams(
      paywallPresenter: (params, completion) async {
        var outcome = PaywallPresentationResult.closed;
        final route = MaterialPageRoute<PaywallPresentationResult>(
          fullscreenDialog: true,
          builder: (_) => Scaffold(
            body: PaywallView(
              offering: params.offering,
              customVariables: params.customVariables,
              displayCloseButton: true,
              onPurchaseCompleted: (customerInfo, transaction) {
                outcome = PaywallPresentationResult.continued;
              },
              onRestoreCompleted: (customerInfo) {
                outcome = PaywallPresentationResult.continued;
              },
              onDismiss: () => navigator.pop(outcome),
            ),
          ),
        );

        final result = await navigator.push(route);
        // Wait until the route's dismissal animation and UI removal finish.
        await route.completed;
        completion(result ?? PaywallPresentationResult.navigatedBack);
      },
      errorDialogFactory: (error) async {
        return const CheckpointErrorDialogOutcome.show(
          CheckpointErrorDialog(
            message: 'Please try again.',
            primaryButtonTitle: 'OK',
          ),
        );
      },
    ),
  );
}
```
