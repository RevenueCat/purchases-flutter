import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:web/web.dart';

import '../purchases_flutter.dart';

class PurchasesFlutterPlugin {
  static final _unknownErrorCode = '${PurchasesErrorCode.unknownError.index}';
  static final _configurationErrorCode = '${PurchasesErrorCode.configurationError.index}';
  static const _platformName = 'flutter';
  static const _pluginVersion = '12.6.1';
  static const _purchasesHybridMappingsAssetKey =
      'packages/purchases_flutter/assets/web/purchases_js_hybrid_mappings.js';

  @visibleForTesting
  static ui_web.AssetManager assetManager = ui_web.assetManager;

  static Completer<void>? _initCompleter;

  static void _loadHybridMappingsIfNeeded() {
    if (_initCompleter != null) {
      return;
    }
    final completer = Completer<void>();
    _initCompleter = completer;

    final head = document.head;
    if (head == null) {
      completer.completeError(
        StateError(
          "The current document doesn't have a head element which is "
          'required to insert a script.',
        ),
      );
      return;
    }

    // Load the vendored bundle through an external <script src> resolved by
    // Flutter's asset manager. The default same-origin asset remains compatible
    // with strict Content Security Policies such as Chrome Extension Manifest
    // V3. The UMD bundle registers `window.PurchasesHybridMappings` when it runs.
    final purchasesHybridMappingsAssetUrl =
        assetManager.getAssetUrl(_purchasesHybridMappingsAssetKey);
    final script = HTMLScriptElement()
      ..type = 'text/javascript'
      ..src = purchasesHybridMappingsAssetUrl
      ..addEventListener(
        'load',
        (Event _) {
          // Browsers have been seen to deliver a second `load` for this
          // script, and completing twice throws a "Future already
          // completed" StateError out of the event listener.
          if (!completer.isCompleted) completer.complete();
        }.toJS,
      )
      ..addEventListener(
        'error',
        (Event _) {
          if (completer.isCompleted) return;
          completer.completeError(
            StateError(
              'Failed to load the RevenueCat web SDK from '
              '$purchasesHybridMappingsAssetUrl',
            ),
          );
        }.toJS,
      );

    head.append(script);
  }

  static void registerWith(Registrar registrar) {
    if (!kIsWeb) return;

    final channel = MethodChannel(
      'purchases_flutter',
      const StandardMethodCodec(),
      registrar,
    );

    final instance = PurchasesFlutterPlugin();
    channel.setMethodCallHandler(instance.handleMethodCall);

    _loadHybridMappingsIfNeeded();
  }

  Future<dynamic> handleMethodCall(MethodCall call) async {
    if (_initCompleter == null) {
      throw PlatformException(
          code: _unknownErrorCode,
          message: 'Purchases SDK not loaded on method call: ${call.method}',
      );
    }
    await _initCompleter?.future;
    try {
      switch (call.method) {
        case 'setupPurchases':
          return await _setupPurchases(call.arguments);
        case 'setLogLevel':
          return _setLogLevel(call.arguments);
        case 'getCustomerInfo':
          return _getCustomerInfo();
        case 'getOfferings':
          return _getOfferings(call.arguments);
        case 'getCurrentOfferingForPlacement':
          return _getCurrentOfferingForPlacement(call.arguments);
        case 'getAppUserID':
          return _getAppUserID();
        case 'logIn':
          return _logIn(call.arguments);
        case 'logOut':
          return _logOut();
        case 'purchasePackage':
          return _purchasePackage(call.arguments);
        case 'restorePurchases':
          return _restorePurchases();
        case 'close':
          return _close();
        case 'isAnonymous':
          return _isAnonymous();
        case 'isSandbox':
          return _isSandbox();
        case 'isConfigured':
          return _isConfigured();
        case 'checkTrialOrIntroductoryPriceEligibility':
          return _checkTrialOrIntroductoryPriceEligibility(call.arguments);
        case 'setProxyURLString':
          return _setProxyURL(call.arguments);
        case 'canMakePayments':
          return Future.value(true);
        case 'isWebPurchaseRedemptionURL':
          return Future.value(false);

        case 'setAttributes':
          return _setAttributes(call.arguments);
        case 'setEmail':
          return _setEmail(call.arguments);
        case 'setPhoneNumber':
          return _setPhoneNumber(call.arguments);
        case 'setDisplayName':
          return _setDisplayName(call.arguments);
        case 'getVirtualCurrencies':
          return _getVirtualCurrencies();
        case 'invalidateVirtualCurrenciesCache':
          return _invalidateVirtualCurrenciesCache();
        case 'getCachedVirtualCurrencies':
          return _getCachedVirtualCurrencies();

        case 'syncPurchases':
        case 'collectDeviceIdentifiers':
        case 'invalidateCustomerInfoCache':
        case 'showInAppMessages':
        case 'enableAdServicesAttributionTokenCollection':
        case 'setSimulatesAskToBuyInSandbox':
        case 'setAllowSharingStoreAccount':
        case 'trackAdDisplayed':
        case 'trackAdOpened':
        case 'trackAdLoaded':
        case 'trackAdRevenue':
        case 'trackAdFailedToLoad':
        case 'trackAdRewardEarnedUnverified':
        case 'trackRewardedAdPromptShown':
        case 'trackRewardedAdPromptAccepted':
          // No-op on web
          return Future.value();

        case 'purchase':
        case 'purchaseProduct':
        case 'recordPurchase':
        case 'getPromotionalOffer':
        case 'purchaseDiscountedPackage':
        case 'purchaseDiscountedProduct':
        case 'purchaseSubscriptionOption':
        case 'presentCodeRedemptionSheet':
        case 'beginRefundRequestForEntitlement':
        case 'beginRefundRequestForProduct':
        case 'beginRefundRequestForActiveEntitlement':
        case 'purchasePackageWithWinBackOffer':
        case 'purchaseProductWithWinBackOffer':
        case 'getEligibleWinBackOffersForProduct':
        case 'redeemWebPurchase':
        case 'getAdRewards':
        case 'generateRewardVerificationToken':
        case 'pollRewardVerification':
        case 'syncPurchasesForResult':
        case 'logInWithIdentity':
        case 'getCurrentAccessToken':
          throw UnsupportedPlatformException();

        default:
          throw UnsupportedError(
            '${call.method} not implemented on web platform.',
          );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _setupPurchases(dynamic arguments) async {
    final apiKey = arguments['apiKey'] as String?;
    if (apiKey == null) {
      throw PlatformException(
        code: _configurationErrorCode,
        message: 'API key is required',
      );
    }

    final options = {
      'apiKey': apiKey,
      'flavor': _platformName,
      'flavorVersion': _pluginVersion,
    };
    final appUserId = arguments['appUserId'] as String?;

    if(appUserId != null && appUserId.isNotEmpty) {
      options['appUserId'] = appUserId;
    }

    _callStaticMethod('configure', [options]);
  }

  Future<void> _setLogLevel(dynamic arguments) async {
    final logLevel = arguments['level'] as String;
    final jsLogLevel = _convertLogLevel(logLevel);
    _callStaticMethod('setLogLevel', [jsLogLevel]);
  }

  String _convertLogLevel(String logLevel) => switch (logLevel.toLowerCase()) {
    'verbose' => 'VERBOSE',
    'debug' => 'DEBUG',
    'info' => 'INFO',
    'warn' => 'WARN',
    'error' => 'ERROR',
    _ => 'SILENT',
  };

  bool _isConfigured() => _callStaticMethod('isConfigured', []) as bool;

  Future<Map<String, dynamic>> _getCustomerInfo() async =>
      await _getMapFromInstanceMethod('getCustomerInfo', []);

  Future<Map<String, dynamic>> _getOfferings(dynamic arguments) async =>
      await _getMapFromInstanceMethod('getOfferings', [
        if (arguments != null) Map<String, dynamic>.from(arguments),
      ]);

  Future<Map<String, dynamic>?> _getCurrentOfferingForPlacement(
    dynamic arguments,
  ) async {
    final placementIdentifier = arguments['placementIdentifier'] as String;
    return await _getNullableMapFromInstanceMethod(
        'getCurrentOfferingForPlacement',
        [placementIdentifier],
    );
  }

  Future<String> _getAppUserID() async {
    final purchases = _getInstance();
    return purchases.callMethod('getAppUserId'.toJS).dartify().toString();
  }

  Future<Map<String, dynamic>> _logIn(dynamic arguments) async {
    final appUserId = arguments['appUserID'] as String;
    final result = await _getMapFromInstanceMethod('logIn', [appUserId]);
    return result;
  }

  Future<Map<String, dynamic>> _logOut() async =>
      await _getMapFromInstanceMethod('logOut', []);

  Future<Map<String, dynamic>> _purchasePackage(dynamic arguments) async {
    final packageIdentifier = arguments['packageIdentifier'] as String;
    final options = <String, dynamic>{
      'packageIdentifier': packageIdentifier,
      'currency': arguments['currency'],
      'presentedOfferingContext': arguments['presentedOfferingContext'],
      'customerEmail': arguments['customerEmail'],
    };
    final productChangeInfo = _webProductChangeInfo(arguments);
    if (productChangeInfo != null) {
      options['productChangeInfo'] = productChangeInfo;
    }
    return await _getMapFromInstanceMethod('purchasePackage', [options]);
  }

  Map<String, dynamic>? _webProductChangeInfo(dynamic arguments) {
    if (arguments is! Map || !arguments.containsKey('webProductChangeInfo')) {
      return null;
    }
    final raw = arguments['webProductChangeInfo'];
    if (raw is! Map) {
      return <String, dynamic>{};
    }
    return Map<String, dynamic>.from(raw);
  }

  Future<Map<String, dynamic>> _restorePurchases() async =>
    // Web SDK doesn't support restore purchases, but returns current customer info
    // to match behavior with other platforms
    await _getCustomerInfo();

  Future<void> _close() async {
    _getInstance().callMethod('close'.toJS);
  }

  Future<bool> _isAnonymous() async {
    final purchases = _getInstance();
    return purchases.callMethod('isAnonymous'.toJS).dartify() as bool;
  }

  Future<bool> _isSandbox() async {
    final purchases = _getInstance();
    return purchases.callMethod('isSandbox'.toJS).dartify() as bool;
  }

  Future<Map<String, dynamic>> _checkTrialOrIntroductoryPriceEligibility(
    dynamic arguments,
  ) async {
    // Web SDK doesn't support trial/intro eligibility checking
    // Return unknown status for all products
    final productIdentifiers =
        List<String>.from(arguments['productIdentifiers']);
    return Map.fromEntries(
      productIdentifiers.map(
        (id) => MapEntry(
          id,
          {
            'status': 0, // introEligibilityStatusUnknown
            'description':
                'Trial or intro price eligibility checking not supported on web',
          },
        ),
      ),
    );
  }

  Future<void> _setProxyURL(dynamic arguments) async {
    final proxyURL = arguments['proxyURLString'] as String?;
    if (proxyURL == null) {
      throw PlatformException(
        code: '${PurchasesErrorCode.configurationError.index}',
        message: 'Proxy URL is required',
      );
    }
    _callStaticMethod('setProxyUrl', [proxyURL]);
  }

  Future<void> _setAttributes(dynamic arguments) async {
    final attributes = Map<String, dynamic>.from(arguments['attributes']);
    _callInstanceMethod('setAttributes', [attributes]);
  }

  Future<void> _setEmail(dynamic arguments) async {
    final email = arguments['email'] as String?;
    _callInstanceMethod('setEmail', [email]);
  }

  Future<void> _setPhoneNumber(dynamic arguments) async {
    final phoneNumber = arguments['phoneNumber'] as String?;
    _callInstanceMethod('setPhoneNumber', [phoneNumber]);
  }

  Future<void> _setDisplayName(dynamic arguments) async {
    final displayName = arguments['displayName'] as String?;
    _callInstanceMethod('setDisplayName', [displayName]);
  }

  Future<Map<String, dynamic>> _getVirtualCurrencies() async =>
    await _getMapFromInstanceMethod('getVirtualCurrencies', []);

  Future<void> _invalidateVirtualCurrenciesCache() async {
    _getInstance().callMethod('invalidateVirtualCurrenciesCache'.toJS);
  }

  Future<Map<String, dynamic>?> _getCachedVirtualCurrencies() async =>
      _getNullableMapFromInstanceSyncMethod('getCachedVirtualCurrencies');
    
  // Helper functions to handle JS interop

  Object? _callStaticMethod(
    String methodName,
    List<dynamic> args,
  ) {
    final purchasesStatic = _getStaticPurchasesCommon();
    final processedArgs = _processArgs(args);

    try {
      return purchasesStatic.callMethodVarArgs(
          methodName.toJS,
          processedArgs,
      ).dartify();
    } catch (e) {
      throw PlatformException(
        code: _unknownErrorCode,
        message: 'Error calling static method $methodName: $e',
      );
    }
  }

  JSObject _callInstanceMethod(
      String methodName,
      List<dynamic> args,
  ) {
    final purchases = _getInstance();
    final jsArgs = _processArgs(args);
    return purchases.callMethodVarArgs(methodName.toJS, jsArgs);
  }

  JSObject _getInstance() {
    final purchases = _getStaticPurchasesCommon();

    if (!_isConfigured()) {
      throw PlatformException(
        code: _configurationErrorCode,
        message: 'Purchases SDK not configured. Call configure first.',
      );
    }

    return purchases.callMethod('getInstance'.toJS);
  }

  JSObject _getStaticPurchasesCommon() {
    final purchasesHybridMappings = globalContext['PurchasesHybridMappings'] as JSObject;
    JSObject? purchasesCommon;
    if (purchasesHybridMappings.has('PurchasesCommon')) {
      purchasesCommon = purchasesHybridMappings['PurchasesCommon'] as JSObject;
    }
    if (purchasesCommon == null) {
      throw PlatformException(
        code: _configurationErrorCode,
        message: 'Purchases SDK not found on window object after loading.',
      );
    }
    return purchasesCommon;
  }

  Future<Map<String, dynamic>> _getMapFromInstanceMethod(
      String methodName,
      List<dynamic> args,
  ) async {
    final promise = _callInstanceMethod(methodName, args) as JSPromise;

    return promise.toDart
        .then(_convertJsRecordToMap)
        .catchError((error) => throw _processError(error));
  }

  Future<Map<String, dynamic>?> _getNullableMapFromInstanceMethod(
      String methodName,
      List<dynamic> args,
  ) async {
    final promise = _callInstanceMethod(methodName, args) as JSPromise;

    return promise.toDart
        .then((value) {
          if (value == null) {
            return null;
          }
          return _convertJsRecordToMap(value);
        })
        .catchError((error) => throw _processError(error));
  }

  /// Calls a synchronous instance method on PurchasesCommon and converts 
  /// the result to a nullable Dart map.
  ///
  /// Returns null if the JS method returns null, otherwise returns the converted map.
  Map<String, dynamic>? _getNullableMapFromInstanceSyncMethod(
      String methodName,
  ) {
    final result = _getInstance().callMethod(methodName.toJS);
    if (result == null) {
      return null;
    }
    return _convertJsRecordToMap(result);
  }

  List<JSAny?> _processArgs(List<dynamic> args) => <JSAny?>[
    for (final arg in args)
      switch (arg) {
        final Map<String, dynamic> arg => arg.jsify(),
        final List arg => arg.jsify(),
        final String arg => arg.toJS,
        final int arg => arg.toJS,
        final bool arg => arg.toJS,
        null => null,
        _ => throw ArgumentError(
          'Unsupported argument type: ${arg.runtimeType}',
        ),
      },
  ];

  PlatformException _processError(dynamic error) {
    // Under dart2wasm, `error` may be a Dart exception or an opaque
    // _JavaScriptError—neither is a subtype of JSAny, so the cast throws
    // a TypeError. Catching it lets us fall through to the generic branch.
    JSAny? jsAny;
    try {
      jsAny = error as JSAny?;
    } on TypeError catch (e) {
      debugPrint('Warning: error in _processError is not a JS interop type: $e');
    }
    if (jsAny != null && jsAny.isA<JSObject>()) {
      final jsObject = jsAny as JSObject;
      if (jsObject.has('code')) {
        final errorMap = _convertJsRecordToMap(jsObject);
        final code = errorMap['code'];
        final message = errorMap['message'];
        final underlyingErrorMessage = errorMap['underlyingErrorMessage'];
        final finalMessage = '$message. $underlyingErrorMessage';
        return PlatformException(
          code: '$code',
          message: finalMessage,
          details: errorMap,
        );
      }
    }
    return PlatformException(
      code: _unknownErrorCode,
      message: error.toString(),
    );
  }

  Map<String, dynamic> _convertJsRecordToMap(JSAny? jsRecord) {
    if (jsRecord == null) {
      throw ArgumentError('returned result cannot be null');
    } else {
      return Map<String, dynamic>.from(
          jsRecord.dartify() as Map<dynamic, dynamic>,
      );
    }
  }
}
