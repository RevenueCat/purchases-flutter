import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/models/customer_info_wrapper.dart';
import 'package:purchases_flutter/models/offering_wrapper.dart';
import 'package:purchases_flutter/models/package_wrapper.dart';
import 'package:purchases_flutter/models/purchases_error.dart';
import 'package:purchases_flutter/models/store_transaction.dart';

import 'checkpoint.dart';
import 'checkpoint_method_handler.dart';
import 'custom_variable_value.dart';
import 'paywall_presentation_configuration.dart';
import 'paywall_result.dart';
import 'views/customer_center_view_method_handler.dart';
import 'views/paywall_view_method_handler.dart';

export 'android_platform_view_mode.dart';
export 'checkpoint.dart';
export 'custom_variable_value.dart';
export 'paywall_presentation_configuration.dart';
export 'paywall_result.dart';
export 'purchase_logic.dart';
export 'views/customer_center_view.dart';
export 'views/paywall_footer_view.dart';
export 'views/paywall_view.dart';

class RevenueCatUI {
  static const _methodChannel = MethodChannel('purchases_ui_flutter');

  // Native modals outlive a hot restart, so ids must not restart at 0. Kept
  // below 2^31: the Android side decodes the id as an Int.
  static int _nextPresentationId = Random().nextInt(1 << 30);

  static CustomerCenterRestoreStarted? _customerCenterOnRestoreStarted;
  static CustomerCenterRestoreCompleted? _customerCenterOnRestoreCompleted;
  static CustomerCenterRestoreFailed? _customerCenterOnRestoreFailed;
  static CustomerCenterManageSubscriptions?
      _customerCenterOnShowingManageSubscriptions;
  static CustomerCenterRefundRequestStarted?
      _customerCenterOnRefundRequestStarted;
  static CustomerCenterRefundRequestCompleted?
      _customerCenterOnRefundRequestCompleted;
  static CustomerCenterFeedbackSurveyCompleted?
      _customerCenterOnFeedbackSurveyCompleted;
  static CustomerCenterManagementOptionSelected?
      _customerCenterOnManagementOptionSelected;
  static CustomerCenterCustomActionSelected?
      _customerCenterOnCustomActionSelected;
  static CustomerCenterPromotionalOfferSucceeded?
      _customerCenterOnPromotionalOfferSucceeded;
  static bool _methodChannelHandlerSet = false;

  /// Presents the paywall as an activity on android or a modal in iOS.
  /// Returns a [PaywallResult] indicating the result of the paywall presentation.
  /// @param [offering] If set, will present the paywall associated to the given Offering.
  /// @param [displayCloseButton] Optionally present the paywall with a close button. Only available for original template paywalls. Ignored for V2 Paywalls.
  /// @param [customVariables] A map of custom variable names to their values. These values can be used for text substitution in paywalls using the `{{ custom.variable_name }}` syntax.
  /// @param [presentationConfiguration] Optional configuration for how the paywall is presented on each platform.
  /// @param [onPurchaseStarted] Called when a purchase is started.
  /// @param [onPurchaseCompleted] Called when a purchase is completed.
  /// @param [onPurchaseCancelled] Called when a purchase is cancelled.
  /// @param [onPurchaseError] Called when a purchase fails.
  /// @param [onRestoreCompleted] Called when a restore completes, even if no entitlements were granted.
  /// @param [onRestoreError] Called when a restore fails.
  /// @param [onWebCheckoutOpened] Called when the user leaves the app for web checkout.
  /// @param [onUrlOpened] Called when the paywall opens a URL. Not called for web checkout URLs.
  /// @param [onInteraction] Called when the user interacts with a paywall control (tab, package,
  /// purchase button, ...), with the `paywall_component_interacted` event as a map of snake_case
  /// keys; keys that do not apply are absent.
  static Future<PaywallResult> presentPaywall({
    Offering? offering,
    bool displayCloseButton = false,
    Map<String, CustomVariableValue>? customVariables,
    PaywallPresentationConfiguration? presentationConfiguration,
    Function(Package rcPackage)? onPurchaseStarted,
    Function(CustomerInfo customerInfo, StoreTransaction storeTransaction)?
        onPurchaseCompleted,
    Function()? onPurchaseCancelled,
    Function(PurchasesError)? onPurchaseError,
    Function(CustomerInfo customerInfo)? onRestoreCompleted,
    Function(PurchasesError)? onRestoreError,
    Function()? onWebCheckoutOpened,
    Function(String url)? onUrlOpened,
    Function(Map<String, dynamic> event)? onInteraction,
  }) async {
    final presentedOfferingContext = offering?.availablePackages
        .elementAtOrNull(0)
        ?.presentedOfferingContext;
    final handler = PaywallViewMethodHandler(
      onPurchaseStarted,
      onPurchaseCompleted,
      onPurchaseCancelled,
      onPurchaseError,
      onRestoreCompleted,
      onRestoreError,
      null,
      onWebCheckoutOpened: onWebCheckoutOpened,
      onUrlOpened: onUrlOpened,
      onInteraction: onInteraction,
    );
    return _presentPaywall(
      'presentPaywall',
      {
        'offeringIdentifier': offering?.identifier,
        'presentedOfferingContext': presentedOfferingContext?.toJson(),
        'displayCloseButton': displayCloseButton,
        'customVariables': convertCustomVariablesToNative(customVariables),
        // Only send when fullScreen is explicitly requested; omitting the key
        // lets the native SDK use its default (sheet). This avoids ambiguity
        // between "key absent" and "key present with false".
        if (presentationConfiguration?.ios ==
            IOSPaywallPresentationStyle.fullScreen)
          'useFullScreenPresentation': true,
      },
      handler,
    );
  }

  /// Presents the paywall as an activity on android or a modal in iOS as long
  /// as the user does not have the given entitlement identifier active.
  /// Returns a [PaywallResult] indicating the result of the paywall presentation.
  ///
  /// @param [requiredEntitlementIdentifier] Entitlement identifier to check if the user has access to before presenting the paywall.
  /// @param [offering] If set, will present the paywall associated to the given Offering.
  /// @param [displayCloseButton] Optionally present the paywall with a close button. Only available for original template paywalls. Ignored for V2 Paywalls.
  /// @param [customVariables] A map of custom variable names to their values. These values can be used for text substitution in paywalls using the `{{ custom.variable_name }}` syntax.
  /// @param [presentationConfiguration] Optional configuration for how the paywall is presented on each platform.
  /// @param [onPurchaseStarted] Called when a purchase is started.
  /// @param [onPurchaseCompleted] Called when a purchase is completed.
  /// @param [onPurchaseCancelled] Called when a purchase is cancelled.
  /// @param [onPurchaseError] Called when a purchase fails.
  /// @param [onRestoreCompleted] Called when a restore completes, even if no entitlements were granted.
  /// @param [onRestoreError] Called when a restore fails.
  /// @param [onWebCheckoutOpened] Called when the user leaves the app for web checkout.
  /// @param [onUrlOpened] Called when the paywall opens a URL. Not called for web checkout URLs.
  /// @param [onInteraction] Called when the user interacts with a paywall control (tab, package,
  /// purchase button, ...), with the `paywall_component_interacted` event as a map of snake_case
  /// keys; keys that do not apply are absent.
  static Future<PaywallResult> presentPaywallIfNeeded(
    String requiredEntitlementIdentifier, {
    Offering? offering,
    bool displayCloseButton = false,
    Map<String, CustomVariableValue>? customVariables,
    PaywallPresentationConfiguration? presentationConfiguration,
    Function(Package rcPackage)? onPurchaseStarted,
    Function(CustomerInfo customerInfo, StoreTransaction storeTransaction)?
        onPurchaseCompleted,
    Function()? onPurchaseCancelled,
    Function(PurchasesError)? onPurchaseError,
    Function(CustomerInfo customerInfo)? onRestoreCompleted,
    Function(PurchasesError)? onRestoreError,
    Function()? onWebCheckoutOpened,
    Function(String url)? onUrlOpened,
    Function(Map<String, dynamic> event)? onInteraction,
  }) async {
    final presentedOfferingContext = offering?.availablePackages
        .elementAtOrNull(0)
        ?.presentedOfferingContext;
    final handler = PaywallViewMethodHandler(
      onPurchaseStarted,
      onPurchaseCompleted,
      onPurchaseCancelled,
      onPurchaseError,
      onRestoreCompleted,
      onRestoreError,
      null,
      onWebCheckoutOpened: onWebCheckoutOpened,
      onUrlOpened: onUrlOpened,
      onInteraction: onInteraction,
    );
    return _presentPaywall(
      'presentPaywallIfNeeded',
      {
        'requiredEntitlementIdentifier': requiredEntitlementIdentifier,
        'offeringIdentifier': offering?.identifier,
        'presentedOfferingContext': presentedOfferingContext?.toJson(),
        'displayCloseButton': displayCloseButton,
        'customVariables': convertCustomVariablesToNative(customVariables),
        // Only send when fullScreen is explicitly requested; omitting the key
        // lets the native SDK use its default (sheet). This avoids ambiguity
        // between "key absent" and "key present with false".
        if (presentationConfiguration?.ios ==
            IOSPaywallPresentationStyle.fullScreen)
          'useFullScreenPresentation': true,
      },
      handler,
    );
  }

  static Future<PaywallResult> _presentPaywall(
    String method,
    Map<String, dynamic> arguments,
    PaywallViewMethodHandler handler,
  ) async {
    if (!handler.hasCallbacks) {
      final result = await _methodChannel.invokeMethod(method, arguments);
      return _parseStringToResult(result);
    }

    final presentationId = _nextPresentationId++;
    final channel = MethodChannel(
      'com.revenuecat.purchasesui/PresentedPaywall/$presentationId',
    )..setMethodCallHandler(handler.handleMethodCall);
    try {
      final result = await _methodChannel.invokeMethod(method, {
        ...arguments,
        'presentationId': presentationId,
      });
      return _parseStringToResult(result);
    } finally {
      channel.setMethodCallHandler(null);
    }
  }

  /// **Experimental**: This API is experimental and may be changed or removed
  /// in a future update.
  ///
  /// Registers that [identifier] was hit. Depending on the checkpoint's
  /// targeting rules, this may present a flow built in the RevenueCat dashboard
  /// (often a paywall) with the native SDK's UI.
  ///
  /// [onPassed] is called at most once, only when the app can continue past the
  /// checkpoint. It is not called when the user backs out, when a blocking
  /// error occurs, or when another checkpoint already owns presentation. Treat
  /// a checkpoint as a callback rather than a pending operation to await. The
  /// SDK handles error presentation. Set the factory with
  /// [setErrorDialogFactory] or [CheckpointParams.errorDialogFactory]
  /// to customize the content, select the default dialog, or suppress it.
  ///
  /// Returns a function that removes the callback. Call it when the owning
  /// screen is disposed; removing the callback does not dismiss a flow that is
  /// already on screen. An app-owned paywall must still call its completion
  /// after dismissal. Pending error requests revert to default dialogs.
  ///
  /// Requires iOS 15+ or Android, and Purchases to be configured. On earlier
  /// iOS versions the native SDK reports a startup error asynchronously. Flutter
  /// logs that error and skips [onPassed]. On platforms other than iOS and
  /// Android, this method throws [UnsupportedError] synchronously.
  ///
  /// @param [identifier] The checkpoint identifier, as configured in the RevenueCat dashboard.
  /// @param [onPassed] Called with the [CheckpointResult] when the checkpoint passes.
  /// @param [params] Optional per-call parameters, such as custom variables and the presentation mode.
  static void Function() checkpoint(
    String identifier,
    CheckpointPassed onPassed, {
    CheckpointParams params = const CheckpointParams(),
  }) {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.iOS &&
            defaultTargetPlatform != TargetPlatform.android)) {
      throw UnsupportedError('Checkpoints require iOS 15+ or Android.');
    }

    return _checkpointHandler.checkpoint(identifier, onPassed, params);
  }

  static final _checkpointHandler = CheckpointMethodHandler(_methodChannel);

  /// **Experimental**: This API is experimental and may be changed or removed
  /// in a future update.
  ///
  /// Sets the default app-owned presenter for future checkpoints. Each call
  /// captures its presenter. Pass null to restore native presentation.
  /// A per-call presenter overrides this default for the selected offering.
  /// Requires iOS 15+ or Android when a checkpoint is called.
  static void setPaywallPresenter(PaywallPresenter? presenter) {
    _checkpointHandler.paywallPresenter = presenter;
  }

  /// **Experimental**: This API is experimental and may be changed or removed
  /// in a future update.
  ///
  /// Registers or replaces the default error dialog factory for future
  /// [checkpoint] calls. Pass null to clear it. Each call captures its factory,
  /// so replacing or clearing the default leaves calls in progress unaffected.
  /// A per-call [CheckpointParams.errorDialogFactory] overrides this factory.
  static void setErrorDialogFactory(
    CheckpointErrorDialogFactory? factory,
  ) {
    _checkpointHandler.errorDialogFactory = factory;
  }

  /// Presents the customer center modally using the native SDKs.
  ///
  /// Provide callback handlers to receive customer center lifecycle events.
  /// All handlers are optional.
  static Future<void> presentCustomerCenter({
    CustomerCenterRestoreStarted? onRestoreStarted,
    CustomerCenterRestoreCompleted? onRestoreCompleted,
    CustomerCenterRestoreFailed? onRestoreFailed,
    CustomerCenterManageSubscriptions? onShowingManageSubscriptions,
    CustomerCenterRefundRequestStarted? onRefundRequestStarted,
    CustomerCenterRefundRequestCompleted? onRefundRequestCompleted,
    CustomerCenterFeedbackSurveyCompleted? onFeedbackSurveyCompleted,
    CustomerCenterManagementOptionSelected? onManagementOptionSelected,
    CustomerCenterCustomActionSelected? onCustomActionSelected,
    CustomerCenterPromotionalOfferSucceeded? onPromotionalOfferSucceeded,
  }) async {
    _setMethodChannelHandlerIfNeeded();
    final hasCallbacks = onRestoreStarted != null ||
        onRestoreCompleted != null ||
        onRestoreFailed != null ||
        onShowingManageSubscriptions != null ||
        onRefundRequestStarted != null ||
        onRefundRequestCompleted != null ||
        onFeedbackSurveyCompleted != null ||
        onManagementOptionSelected != null ||
        onCustomActionSelected != null ||
        onPromotionalOfferSucceeded != null;

    await _clearCustomerCenterCallbacks();

    if (hasCallbacks) {
      await _registerCustomerCenterCallbacks(
        onRestoreStarted: onRestoreStarted,
        onRestoreCompleted: onRestoreCompleted,
        onRestoreFailed: onRestoreFailed,
        onShowingManageSubscriptions: onShowingManageSubscriptions,
        onRefundRequestStarted: onRefundRequestStarted,
        onRefundRequestCompleted: onRefundRequestCompleted,
        onFeedbackSurveyCompleted: onFeedbackSurveyCompleted,
        onManagementOptionSelected: onManagementOptionSelected,
        onCustomActionSelected: onCustomActionSelected,
        onPromotionalOfferSucceeded: onPromotionalOfferSucceeded,
      );
    }
    await _methodChannel.invokeMethod('presentCustomerCenter');
  }

  static void _setMethodChannelHandlerIfNeeded() {
    if (!_methodChannelHandlerSet) {
      _methodChannel.setMethodCallHandler((call) async {
        try {
          await _handleCustomerCenterMethodCall(call);
        } catch (e) {
          debugPrint(
            'RevenueCatUI: Error handling method call ${call.method}: $e',
          );
        }
      });
      _methodChannelHandlerSet = true;
    }
  }

  static PaywallResult _parseStringToResult(String paywallResultString) {
    switch (paywallResultString) {
      case 'NOT_PRESENTED':
        return PaywallResult.notPresented;
      case 'CANCELLED':
        return PaywallResult.cancelled;
      case 'ERROR':
        return PaywallResult.error;
      case 'PURCHASED':
        return PaywallResult.purchased;
      case 'RESTORED':
        return PaywallResult.restored;
      default:
        return PaywallResult.error;
    }
  }

  static Future<void> _registerCustomerCenterCallbacks({
    CustomerCenterRestoreStarted? onRestoreStarted,
    CustomerCenterRestoreCompleted? onRestoreCompleted,
    CustomerCenterRestoreFailed? onRestoreFailed,
    CustomerCenterManageSubscriptions? onShowingManageSubscriptions,
    CustomerCenterRefundRequestStarted? onRefundRequestStarted,
    CustomerCenterRefundRequestCompleted? onRefundRequestCompleted,
    CustomerCenterFeedbackSurveyCompleted? onFeedbackSurveyCompleted,
    CustomerCenterManagementOptionSelected? onManagementOptionSelected,
    CustomerCenterCustomActionSelected? onCustomActionSelected,
    CustomerCenterPromotionalOfferSucceeded? onPromotionalOfferSucceeded,
  }) async {
    _setMethodChannelHandlerIfNeeded();
    _customerCenterOnRestoreStarted = onRestoreStarted;
    _customerCenterOnRestoreCompleted = onRestoreCompleted;
    _customerCenterOnRestoreFailed = onRestoreFailed;
    _customerCenterOnShowingManageSubscriptions = onShowingManageSubscriptions;
    _customerCenterOnRefundRequestStarted = onRefundRequestStarted;
    _customerCenterOnRefundRequestCompleted = onRefundRequestCompleted;
    _customerCenterOnFeedbackSurveyCompleted = onFeedbackSurveyCompleted;
    _customerCenterOnManagementOptionSelected = onManagementOptionSelected;
    _customerCenterOnCustomActionSelected = onCustomActionSelected;
    _customerCenterOnPromotionalOfferSucceeded = onPromotionalOfferSucceeded;
    await _methodChannel.invokeMethod('setCustomerCenterCallbacks');
  }

  static Future<void> _clearCustomerCenterCallbacks() async {
    _setMethodChannelHandlerIfNeeded();
    _customerCenterOnRestoreStarted = null;
    _customerCenterOnRestoreCompleted = null;
    _customerCenterOnRestoreFailed = null;
    _customerCenterOnShowingManageSubscriptions = null;
    _customerCenterOnRefundRequestStarted = null;
    _customerCenterOnRefundRequestCompleted = null;
    _customerCenterOnFeedbackSurveyCompleted = null;
    _customerCenterOnManagementOptionSelected = null;
    _customerCenterOnCustomActionSelected = null;
    _customerCenterOnPromotionalOfferSucceeded = null;
    await _methodChannel.invokeMethod('clearCustomerCenterCallbacks');
  }

  static Future<void> _handleCustomerCenterDismissed() async {
    await _clearCustomerCenterCallbacks();
  }

  static Future<void> _handleCustomerCenterMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onDismiss':
        await _handleCustomerCenterDismissed();
        break;
      case 'onRestoreStarted':
        _customerCenterOnRestoreStarted?.call();
        break;
      case 'onRestoreCompleted':
        final rawArguments = call.arguments;
        if (rawArguments is! Map) {
          debugPrint(
            'RevenueCatUI: Error - onRestoreCompleted called with invalid arguments: $rawArguments',
          );
          return;
        }
        final arguments = Map<String, dynamic>.from(rawArguments);
        try {
          final customerInfo = CustomerInfo.fromJson(arguments);
          _customerCenterOnRestoreCompleted?.call(customerInfo);
        } catch (e) {
          debugPrint(
            'RevenueCatUI: Error parsing CustomerInfo in onRestoreCompleted: $e',
          );
        }
        break;
      case 'onRestoreFailed':
        final rawArguments = call.arguments;
        if (rawArguments is! Map) {
          debugPrint(
            'RevenueCatUI: Error - onRestoreFailed called with invalid arguments: $rawArguments',
          );
          return;
        }
        final arguments = Map<String, dynamic>.from(rawArguments);
        try {
          final error = PurchasesError.fromJson(arguments);
          _customerCenterOnRestoreFailed?.call(error);
        } catch (e) {
          debugPrint(
            'RevenueCatUI: Error parsing PurchasesError in onRestoreFailed: $e',
          );
        }
        break;
      case 'onShowingManageSubscriptions':
        _customerCenterOnShowingManageSubscriptions?.call();
        break;
      case 'onRefundRequestStarted':
        final rawArguments = call.arguments;
        if (rawArguments is! Map) {
          debugPrint(
            'RevenueCatUI: Error - onRefundRequestStarted called with invalid arguments: $rawArguments',
          );
          return;
        }
        final arguments = Map<String, dynamic>.from(rawArguments);
        final productIdentifier = arguments['productId'];
        if (productIdentifier is! String || productIdentifier.isEmpty) {
          debugPrint(
            'RevenueCatUI: Error - onRefundRequestStarted called without a valid productId: $productIdentifier',
          );
          return;
        }
        _customerCenterOnRefundRequestStarted?.call(productIdentifier);
        break;
      case 'onRefundRequestCompleted':
        final rawArguments = call.arguments;
        if (rawArguments is! Map) {
          debugPrint(
            'RevenueCatUI: Error - onRefundRequestCompleted called with invalid arguments: $rawArguments',
          );
          return;
        }
        final arguments = Map<String, dynamic>.from(rawArguments);
        final productIdentifier = arguments['productId'];
        final status = arguments['status'];
        if (productIdentifier is! String || productIdentifier.isEmpty) {
          debugPrint(
            'RevenueCatUI: Error - onRefundRequestCompleted called without a valid productId: $productIdentifier',
          );
          return;
        }
        if (status is! String || status.isEmpty) {
          debugPrint(
            'RevenueCatUI: Error - onRefundRequestCompleted called without a valid status: $status',
          );
          return;
        }
        _customerCenterOnRefundRequestCompleted?.call(
          productIdentifier,
          status,
        );
        break;
      case 'onFeedbackSurveyCompleted':
        final rawArguments = call.arguments;
        if (rawArguments is! Map) {
          debugPrint(
            'RevenueCatUI: Error - onFeedbackSurveyCompleted called with invalid arguments: $rawArguments',
          );
          return;
        }
        final arguments = Map<String, dynamic>.from(rawArguments);
        final optionIdentifier = arguments['optionId'];
        if (optionIdentifier is! String || optionIdentifier.isEmpty) {
          debugPrint(
            'RevenueCatUI: Error - onFeedbackSurveyCompleted called without a valid optionId: $optionIdentifier',
          );
          return;
        }
        _customerCenterOnFeedbackSurveyCompleted?.call(optionIdentifier);
        break;
      case 'onManagementOptionSelected':
        final rawArguments = call.arguments;
        if (rawArguments is! Map) {
          debugPrint(
            'RevenueCatUI: Error - onManagementOptionSelected called with invalid arguments: $rawArguments',
          );
          return;
        }
        final arguments = Map<String, dynamic>.from(rawArguments);
        final optionIdentifier = arguments['optionId'];
        if (optionIdentifier is! String || optionIdentifier.isEmpty) {
          debugPrint(
            'RevenueCatUI: Error - onManagementOptionSelected called without a valid optionId: $optionIdentifier',
          );
          return;
        }
        final url = arguments['url'];
        if (url != null && url is! String) {
          debugPrint(
            'RevenueCatUI: Error - onManagementOptionSelected called with invalid url: $url',
          );
          return;
        }
        _customerCenterOnManagementOptionSelected?.call(
          optionIdentifier,
          url as String?,
        );
        break;
      case 'onCustomActionSelected':
        final rawArguments = call.arguments;
        if (rawArguments is! Map) {
          debugPrint(
            'RevenueCatUI: Error - onCustomActionSelected called with invalid arguments: $rawArguments',
          );
          return;
        }
        final arguments = Map<String, dynamic>.from(rawArguments);
        final actionIdentifier = arguments['actionId'];
        if (actionIdentifier is! String || actionIdentifier.isEmpty) {
          debugPrint(
            'RevenueCatUI: Error - onCustomActionSelected called without a valid actionId: $actionIdentifier',
          );
          return;
        }
        final purchaseIdentifier = arguments['purchaseIdentifier'];
        if (purchaseIdentifier != null && purchaseIdentifier is! String) {
          debugPrint(
            'RevenueCatUI: Error - onCustomActionSelected called with invalid purchaseIdentifier: $purchaseIdentifier',
          );
          return;
        }
        _customerCenterOnCustomActionSelected?.call(
          actionIdentifier,
          purchaseIdentifier as String?,
        );
        break;
      case 'onPromotionalOfferSucceeded':
        final rawArguments = call.arguments;
        if (rawArguments is! Map) {
          debugPrint(
            'RevenueCatUI: Error - onPromotionalOfferSucceeded called with invalid arguments: $rawArguments',
          );
          return;
        }
        final arguments = Map<String, dynamic>.from(rawArguments);
        final customerInfoMap = arguments['customerInfo'];
        final transactionMap = arguments['transaction'];
        final offerId = arguments['offerId'];
        if (customerInfoMap is! Map ||
            transactionMap is! Map ||
            offerId is! String) {
          debugPrint(
            'RevenueCatUI: Error - onPromotionalOfferSucceeded called with missing or invalid data',
          );
          return;
        }
        try {
          final customerInfo = CustomerInfo.fromJson(
            Map<String, dynamic>.from(customerInfoMap),
          );
          final transaction = StoreTransaction.fromJson(
            Map<String, dynamic>.from(transactionMap),
          );
          _customerCenterOnPromotionalOfferSucceeded?.call(
            customerInfo,
            transaction,
            offerId,
          );
        } catch (e) {
          debugPrint(
            'RevenueCatUI: Error parsing onPromotionalOfferSucceeded data: $e',
          );
        }
        break;
    }
  }
}
