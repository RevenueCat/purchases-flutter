import 'package:flutter/material.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:purchases_flutter/models/offering_wrapper.dart';
import 'package:purchases_flutter/models/package_wrapper.dart';
import 'package:purchases_flutter/models/customer_info_wrapper.dart';
import 'package:purchases_flutter/models/entitlement_info_wrapper.dart';
import 'package:purchases_flutter/models/store_product_wrapper.dart';
import 'package:purchases_flutter/models/purchases_error.dart';
import 'package:purchases_flutter/models/store_transaction.dart';

// ignore_for_file: unused_element
// ignore_for_file: unused_local_variable
// ignore_for_file: deprecated_member_use
// ignore_for_file: prefer_const_literals_to_create_immutables
class _PurchasesFlutterApiTest {
  // Experimental Checkpoints remain available through the public UI export.
  // Dart requires no annotation or opt-in, as with the core IAM APIs.
  void _checkCheckpoint() {
    void Function() remove1 = RevenueCatUI.checkpoint(
      "upgrade",
      (CheckpointResult result) {},
    );
    void Function() remove2 = RevenueCatUI.checkpoint(
      "upgrade",
      (CheckpointResult result) {},
      params: const CheckpointParams(
        presentationMode: FlowPresentationMode.modalSheet,
      ),
    );
    void Function() remove3 = RevenueCatUI.checkpoint(
      "upgrade",
      (CheckpointResult result) {},
      params: const CheckpointParams(
        customVariables: {"level": CustomVariableValue.number(12)},
        presentationMode: FlowPresentationMode.modalFullScreen,
      ),
    );
    remove1();
    remove2();
    remove3();
  }

  void _checkCheckpointPresenters() {
    Future<void> presenter(PaywallPresentationParams params,
        void Function(PaywallPresentationResult) complete) async {
      String identifier = params.checkpointIdentifier;
      Offering offering = params.offering;
      Map<String, CustomVariableValue> variables = params.customVariables;
      FlowPresentationMode mode = params.presentationMode;
      complete(PaywallPresentationResult.continued);
    }

    PaywallPresenter typedPresenter = presenter;
    RevenueCatUI.setPaywallPresenter(typedPresenter);
    RevenueCatUI.setPaywallPresenter(null);
    Future<CheckpointErrorDialogOutcome> factory(CheckpointError error) async {
      CheckpointErrorKind kind = error.kind;
      int code = error.code;
      String message = error.message;
      return const CheckpointErrorDialogOutcome.show(
        CheckpointErrorDialog(message: 'Try again', primaryButtonTitle: 'OK'),
      );
    }

    CheckpointErrorDialogFactory typedFactory = factory;
    RevenueCatUI.setErrorDialogFactory(typedFactory);
    RevenueCatUI.setErrorDialogFactory(null);
    final params = CheckpointParams(
      paywallPresenter: presenter,
      errorDialogFactory: typedFactory,
    );
    PaywallPresenter? perCall = params.paywallPresenter;
    CheckpointErrorDialogFactory? perCallFactory = params.errorDialogFactory;
    RevenueCatUI.checkpoint('upgrade', (_) {}, params: params)();
    const CheckpointErrorDialogOutcome defaultDialog =
        CheckpointErrorDialogOutcome.useDefault();
    const CheckpointErrorDialogOutcome suppress =
        CheckpointErrorDialogOutcome.suppress();
    PaywallPresentationResult closed = PaywallPresentationResult.closed;
    PaywallPresentationResult navigatedBack =
        PaywallPresentationResult.navigatedBack;
    CheckpointErrorKind shown = CheckpointErrorKind.flowCouldNotBeShown;
    CheckpointErrorKind action = CheckpointErrorKind.flowActionFailed;
    CheckpointErrorKind sync = CheckpointErrorKind.flowResultSyncFailed;
  }

  void _checkCheckpointTypes(CheckpointResult result, CheckpointPassed passed) {
    FlowResult? flow = result.flow;
    CustomerInfo customer = result.customer;
    bool hasEntitlement = result.hasEntitlement('pro');
    List<ObtainedEntitlement>? entitlements = flow?.obtainedEntitlements;
    List<ObtainedProduct>? products = flow?.obtainedProducts;
    EntitlementInfo? entitlementInfo = entitlements?.first.entitlementInfo;
    StoreProduct? product = products?.first.product;
    Map<String, CustomVariableValue>? variables =
        const CheckpointParams().customVariables;
    FlowPresentationMode mode = const CheckpointParams().presentationMode;
    FlowPresentationMode defaultMode = FlowPresentationMode.defaultMode;
    FlowPresentationMode fullScreen = FlowPresentationMode.modalFullScreen;
    passed(result);
  }

  void _checkPresentPaywall(Offering? offering) async {
    Future<PaywallResult> f1 = RevenueCatUI.presentPaywall();
    Future<PaywallResult> f2 = RevenueCatUI.presentPaywall(offering: offering);
    Future<PaywallResult> f3 =
        RevenueCatUI.presentPaywall(displayCloseButton: true);
    Future<PaywallResult> f4 = RevenueCatUI.presentPaywall(
        offering: offering, displayCloseButton: true);
    Future<PaywallResult> f5 = RevenueCatUI.presentPaywall(
      presentationConfiguration: const PaywallPresentationConfiguration(
        ios: IOSPaywallPresentationStyle.fullScreen,
      ),
    );

    Future<PaywallResult> f6 = RevenueCatUI.presentPaywallIfNeeded("test");
    Future<PaywallResult> f7 =
        RevenueCatUI.presentPaywallIfNeeded("test", displayCloseButton: true);
    Future<PaywallResult> f8 =
        RevenueCatUI.presentPaywallIfNeeded("test", offering: offering);
    Future<PaywallResult> f9 = RevenueCatUI.presentPaywallIfNeeded("test",
        offering: offering, displayCloseButton: true);
    Future<PaywallResult> f10 = RevenueCatUI.presentPaywallIfNeeded(
      "test",
      presentationConfiguration: const PaywallPresentationConfiguration(
        ios: IOSPaywallPresentationStyle.fullScreen,
      ),
    );
  }

  void _checkPresentPaywallWithListeners() async {
    Future<PaywallResult> f1 = RevenueCatUI.presentPaywall(
      onPurchaseStarted: (Package rcPackage) {},
      onPurchaseCompleted:
          (CustomerInfo customerInfo, StoreTransaction storeTransaction) {},
      onPurchaseCancelled: () {},
      onPurchaseError: (PurchasesError error) {},
      onRestoreCompleted: (CustomerInfo customerInfo) {},
      onRestoreError: (PurchasesError error) {},
      onWebCheckoutOpened: () {},
      onUrlOpened: (String url) {},
      onInteraction: (Map<String, dynamic> event) {},
    );
    Future<PaywallResult> f2 = RevenueCatUI.presentPaywallIfNeeded(
      "test",
      onPurchaseStarted: (Package rcPackage) {},
      onPurchaseCompleted:
          (CustomerInfo customerInfo, StoreTransaction storeTransaction) {},
      onPurchaseCancelled: () {},
      onPurchaseError: (PurchasesError error) {},
      onRestoreCompleted: (CustomerInfo customerInfo) {},
      onRestoreError: (PurchasesError error) {},
      onWebCheckoutOpened: () {},
      onUrlOpened: (String url) {},
      onInteraction: (Map<String, dynamic> event) {},
    );
  }

  void _checkPresentPaywallWithCustomVariables(Offering? offering) async {
    Future<PaywallResult> f1 = RevenueCatUI.presentPaywall(
      customVariables: {
        'player_name': const CustomVariableValue.string('John')
      },
    );
    Future<PaywallResult> f2 = RevenueCatUI.presentPaywall(
      offering: offering,
      customVariables: {
        'player_name': const CustomVariableValue.string('John'),
        'level': const CustomVariableValue.number(5),
        'is_premium': const CustomVariableValue.boolean(true),
      },
    );
    Future<PaywallResult> f3 = RevenueCatUI.presentPaywallIfNeeded(
      "test",
      customVariables: {
        'player_name': const CustomVariableValue.string('John')
      },
    );
  }

  Widget _checkPaywallViewWithCustomVariables(Offering offering) {
    return PaywallView(
      offering: offering,
      customVariables: {
        'player_name': const CustomVariableValue.string('John'),
        'level': const CustomVariableValue.number(42),
        'is_premium': const CustomVariableValue.boolean(true),
      },
    );
  }

  void _checkPaywallPresentationConfiguration() {
    const config1 = PaywallPresentationConfiguration();
    PaywallPresentationConfiguration? nullableConfig;
    const config2 = PaywallPresentationConfiguration(
      ios: IOSPaywallPresentationStyle.fullScreen,
    );
    const config3 = PaywallPresentationConfiguration(
      ios: IOSPaywallPresentationStyle.sheet,
    );
    const config4 = PaywallPresentationConfiguration(
      android: AndroidPaywallPresentationStyle.fullScreen,
    );
    const config5 = PaywallPresentationConfiguration(
      ios: IOSPaywallPresentationStyle.fullScreen,
      android: AndroidPaywallPresentationStyle.fullScreen,
    );

    IOSPaywallPresentationStyle? iosStyle = config2.ios;
    AndroidPaywallPresentationStyle? androidStyle = config4.android;

    bool isFullScreen = iosStyle == IOSPaywallPresentationStyle.fullScreen;
    bool isSheet = iosStyle == IOSPaywallPresentationStyle.sheet;
  }

  void _checkCustomVariableValue() {
    // Create custom variable values of each type
    CustomVariableValue stringValue = const CustomVariableValue.string('test');
    CustomVariableValue numberValue = const CustomVariableValue.number(42);
    CustomVariableValue booleanValue = const CustomVariableValue.boolean(true);

    // Access the string representation
    String value = stringValue.stringValue;
    String numStr = numberValue.stringValue;
    String boolStr = booleanValue.stringValue;

    // StringCustomVariableValue
    StringCustomVariableValue stringVariable =
        const StringCustomVariableValue('test');
    String directValue = stringVariable.value;
    String stringValueFromSubtype = stringVariable.stringValue;

    // NumberCustomVariableValue
    NumberCustomVariableValue numberVariable =
        const NumberCustomVariableValue(42);
    double numDirectValue = numberVariable.value;
    String numStringValue = numberVariable.stringValue;

    // BooleanCustomVariableValue
    BooleanCustomVariableValue booleanVariable =
        const BooleanCustomVariableValue(true);
    bool boolDirectValue = booleanVariable.value;
    String boolStringValue = booleanVariable.stringValue;
  }

  void _checkPaywallResult(PaywallResult result) {
    switch (result) {
      case PaywallResult.notPresented:
      case PaywallResult.cancelled:
      case PaywallResult.error:
      case PaywallResult.purchased:
      case PaywallResult.restored:
        break;
    }
  }

  Widget _checkPaywallView() {
    return const Scaffold(
      body: Center(
        child: PaywallView(
          androidPlatformViewMode:
              AndroidPlatformViewMode.textureLayerHybridComposition,
        ),
      ),
    );
  }

  Widget _checkPaywallViewWithOffering(Offering offering) {
    return Scaffold(
      body: Center(
        child: PaywallView(
          offering: offering,
        ),
      ),
    );
  }

  Widget _checkPaywallViewWithListeners(
    Offering offering,
    bool displayCloseButton,
  ) {
    return Scaffold(
      body: Center(
        child: PaywallView(
          offering: offering,
          displayCloseButton: displayCloseButton,
          onPurchaseStarted: (Package rcPackage) {},
          onPurchaseCompleted:
              (CustomerInfo customerInfo, StoreTransaction storeTransaction) {},
          onPurchaseCancelled: () {},
          onPurchaseError: (PurchasesError error) {},
          onRestoreCompleted: (CustomerInfo customerInfo) {},
          onRestoreError: (PurchasesError error) {},
          onDismiss: () {},
          onWebCheckoutOpened: () {},
          onUrlOpened: (String url) {},
          onInteraction: (Map<String, dynamic> event) {},
        ),
      ),
    );
  }

  Widget _checkOriginalTemplatePaywallFooterView() {
    return Scaffold(
      body: Center(
        child: OriginalTemplatePaywallFooterView(
          androidPlatformViewMode: AndroidPlatformViewMode.hybridComposition,
          contentCreator: (double bottomPadding) {
            return Container();
          },
        ),
      ),
    );
  }

  Widget _checkPaywallFooterView() {
    return Scaffold(
      body: Center(
        child: PaywallFooterView(
          androidPlatformViewMode: AndroidPlatformViewMode.hybridComposition,
          contentCreator: (double bottomPadding) {
            return Container();
          },
        ),
      ),
    );
  }

  Widget _checkOriginalTemplatePaywallFooterViewWithOffering(
    Offering offering,
  ) {
    return Scaffold(
      body: Center(
        child: OriginalTemplatePaywallFooterView(
          offering: offering,
          contentCreator: (double bottomPadding) {
            return Container();
          },
        ),
      ),
    );
  }

  Widget _checkPaywallFooterViewWithOffering(Offering offering) {
    return Scaffold(
      body: Center(
        child: PaywallFooterView(
          offering: offering,
          contentCreator: (double bottomPadding) {
            return Container();
          },
        ),
      ),
    );
  }

  Widget _checkOriginalTemplatePaywallFooterViewWithListeners(
    Offering offering,
  ) {
    return Scaffold(
      body: Center(
        child: OriginalTemplatePaywallFooterView(
          onPurchaseStarted: (Package rcPackage) {},
          onPurchaseCompleted:
              (CustomerInfo customerInfo, StoreTransaction storeTransaction) {},
          onPurchaseCancelled: () {},
          onPurchaseError: (PurchasesError error) {},
          onRestoreCompleted: (CustomerInfo customerInfo) {},
          onRestoreError: (PurchasesError error) {},
          onDismiss: () {},
          contentCreator: (double bottomPadding) {
            return Container();
          },
        ),
      ),
    );
  }

  Widget _checkPaywallFooterViewWithListeners(Offering offering) {
    return Scaffold(
      body: Center(
        child: PaywallFooterView(
          onPurchaseStarted: (Package rcPackage) {},
          onPurchaseCompleted:
              (CustomerInfo customerInfo, StoreTransaction storeTransaction) {},
          onPurchaseCancelled: () {},
          onPurchaseError: (PurchasesError error) {},
          onRestoreCompleted: (CustomerInfo customerInfo) {},
          onRestoreError: (PurchasesError error) {},
          onDismiss: () {},
          contentCreator: (double bottomPadding) {
            return Container();
          },
        ),
      ),
    );
  }

  void _checkPurchaseLogicResult(PurchaseLogicResult result) {
    switch (result) {
      case PurchaseLogicResult.success:
      case PurchaseLogicResult.cancellation:
      case PurchaseLogicResult.error:
        break;
    }
  }

  void _checkAndroidPlatformViewMode(AndroidPlatformViewMode mode) {
    switch (mode) {
      case AndroidPlatformViewMode.textureLayerHybridComposition:
      case AndroidPlatformViewMode.hybridComposition:
        break;
    }
  }

  Widget _checkPaywallViewWithPurchaseLogic(PaywallPurchaseLogic logic) {
    return Scaffold(
      body: Center(
        child: PaywallView(
          purchaseLogic: logic,
        ),
      ),
    );
  }

  void _checkPresentCustomerCenter() async {
    Future<void> f1 = RevenueCatUI.presentCustomerCenter();
    Future<void> f2 = RevenueCatUI.presentCustomerCenter(
      onRestoreStarted: () {},
    );
  }

  void _checkPresentCustomerCenterWithCallbacks() async {
    Future<void> f1 = RevenueCatUI.presentCustomerCenter(
      onRestoreStarted: () {},
      onRestoreCompleted: (CustomerInfo customerInfo) {},
      onRestoreFailed: (PurchasesError error) {},
      onShowingManageSubscriptions: () {},
      onRefundRequestStarted: (String productIdentifier) {},
      onRefundRequestCompleted: (String productIdentifier, String status) {},
      onFeedbackSurveyCompleted: (String optionIdentifier) {},
      onManagementOptionSelected: (String optionIdentifier, String? url) {},
      onCustomActionSelected:
          (String actionIdentifier, String? purchaseIdentifier) {},
      onPromotionalOfferSucceeded: (CustomerInfo customerInfo,
          StoreTransaction transaction, String offerId) {},
    );
  }

  Widget _checkCustomerCenterView() {
    return const Scaffold(
      body: Center(
        child: CustomerCenterView(
          androidPlatformViewMode: AndroidPlatformViewMode.hybridComposition,
        ),
      ),
    );
  }

  Widget _checkCustomerCenterViewWithCallbacks() {
    return Scaffold(
      body: Center(
        child: CustomerCenterView(
          onDismiss: () {},
          onRestoreStarted: () {},
          onRestoreCompleted: (CustomerInfo customerInfo) {},
          onRestoreFailed: (PurchasesError error) {},
          onShowingManageSubscriptions: () {},
          onRefundRequestStarted: (String productIdentifier) {},
          onRefundRequestCompleted:
              (String productIdentifier, String status) {},
          onFeedbackSurveyCompleted: (String optionIdentifier) {},
          onManagementOptionSelected: (String optionIdentifier, String? url) {},
          onCustomActionSelected:
              (String actionIdentifier, String? purchaseIdentifier) {},
          onPromotionalOfferSucceeded: (CustomerInfo customerInfo,
              StoreTransaction transaction, String offerId) {},
        ),
      ),
    );
  }
}
