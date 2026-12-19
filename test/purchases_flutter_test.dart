import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_flutter/src/galaxy_store_setup.dart';

// ignore_for_file: deprecated_member_use_from_same_package

/// Testing utility that allows you to emit messages as if they were coming directly from the native SDKs.
/// This is useful to test the Flutter response for listeners set on the native SDKs.
/// Make sure you don't mock the MethodChannel when using this.
/// To mock a call from the native SDKs to Flutter, just pass the method name that Flutter
/// expects, then the parameters the SDK would send to Flutter on that call.
void _performDartSideChannelMethodCall(String methodName, dynamic params) {
  final methodCall = MethodCall(methodName, params);
  ServicesBinding.instance.channelBuffers.push(
    'purchases_flutter',
    const StandardMethodCodec().encodeMethodCall(methodCall),
    (ByteData? data) {},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('purchases_flutter');
  final log = <MethodCall>[];
  dynamic response;
  final randomGenerator = Random(DateTime.now().microsecondsSinceEpoch);
  final mockCustomerInfoResponse = {
    'originalAppUserId': 'pepe',
    'entitlements': {'all': {}, 'active': {}, 'verification': 'NOT_REQUESTED'},
    'activeSubscriptions': [],
    'latestExpirationDate': '2021-04-09T14:48:00.000Z',
    'allExpirationDates': {},
    'allPurchasedProductIdentifiers': [],
    'firstSeen': '2021-01-09T14:48:00.000Z',
    'requestDate': '2021-04-09T14:48:00.000Z',
    'allPurchaseDates': {},
    'originalApplicationVersion': '1.2.3',
    'nonSubscriptionTransactions': [],
  };

  final mockStoreTransaction = {
    'transactionIdentifier': 'mock_transaction_id',
    'productIdentifier': 'mock_product_id',
    'purchaseDate': '2025-01-01T01:20:11.000Z',
  };

  final mockVirtualCurrenciesResponse = {
    'all': {
      'GLD': {
        'balance': 100,
        'name': 'Gold',
        'code': 'GLD',
        'serverDescription': 'It\'s gold',
      },
      'GEM': {
        'balance': 100,
        'name': 'Gem',
        'code': 'GEM',
        'serverDescription': null,
      },
    }
  };

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      log.add(call);
      return response;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    log.clear();
    response = null;
  });

  test('setupPurchases', () async {
    await Purchases.setup(
      'api_key',
      appUserId: 'cesar',
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'cesar',
            'purchasesAreCompletedBy': 'REVENUECAT',
            'userDefaultsSuiteName': null,
            'useAmazon': false,
            'store': 'PLAY_STORE',
            'galaxyBillingMode': null,
            'storeKitVersion': 'DEFAULT',
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('setupPurchases with purchasesAreCompletedBy', () async {
    await Purchases.setup(
      'api_key',
      appUserId: 'cesar',
      purchasesAreCompletedBy: PurchasesAreCompletedByMyApp(
        storeKitVersion: StoreKitVersion.storeKit2,
      ),
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'cesar',
            'purchasesAreCompletedBy': 'MY_APP',
            'userDefaultsSuiteName': null,
            'useAmazon': false,
            'store': 'PLAY_STORE',
            'galaxyBillingMode': null,
            'storeKitVersion': 'STOREKIT_2',
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('getOfferings passes currency through the method channel', () async {
    response = {'all': <String, dynamic>{}, 'current': null};

    await Purchases.getOfferings(currency: 'EUR');

    expect(
      log,
      <Matcher>[
        isMethodCall(
          'getOfferings',
          arguments: <String, dynamic>{'currency': 'EUR'},
        ),
      ],
    );
  });

  test('setupPurchases with storeKitVersion', () async {
    await Purchases.setup(
      'api_key',
      appUserId: 'will',
      storeKitVersion: StoreKitVersion.storeKit1,
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'will',
            'purchasesAreCompletedBy': 'REVENUECAT',
            'userDefaultsSuiteName': null,
            'useAmazon': false,
            'store': 'PLAY_STORE',
            'galaxyBillingMode': null,
            'storeKitVersion': 'STOREKIT_1',
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('setupPurchases with conflicting storeKitVersions', () async {
    await Purchases.setup(
      'api_key',
      appUserId: 'will',
      purchasesAreCompletedBy: PurchasesAreCompletedByMyApp(
        storeKitVersion: StoreKitVersion.storeKit2,
      ),
      storeKitVersion: StoreKitVersion.storeKit1,
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'will',
            'purchasesAreCompletedBy': 'MY_APP',
            'userDefaultsSuiteName': null,
            'useAmazon': false,
            'store': 'PLAY_STORE',
            'galaxyBillingMode': null,
            'storeKitVersion': 'STOREKIT_2',
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test(
      'addCustomerInfoUpdateListener does not call listener if it does not have one',
      () async {
    Purchases.addCustomerInfoUpdateListener((customerInfo) {
      fail(
        'listener should not be called if previous customer info was not set',
      );
    });
    expect(log, <Matcher>[]);
  });

  test(
      'addCustomerInfoUpdateListener calls each listener immediately if it has an existing customer info',
      () async {
    /// Making sure we don't mock the MethodChannel before mocking native to Flutter calls.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    _performDartSideChannelMethodCall(
      'Purchases-CustomerInfoUpdated',
      mockCustomerInfoResponse,
    );
    var listener1Called = false;
    Purchases.addCustomerInfoUpdateListener((customerInfo) {
      expect(customerInfo.originalAppUserId, 'pepe');
      listener1Called = true;
    });
    var listener2Called = false;
    Purchases.addCustomerInfoUpdateListener((customerInfo) {
      expect(customerInfo.originalAppUserId, 'pepe');
      listener2Called = true;
    });
    expect(listener1Called, true);
    expect(listener2Called, true);
  });

  test(
      'addCustomerInfoUpdateListener calls each listener immediately with latest customer info',
      () async {
    /// Making sure we don't mock the MethodChannel before mocking native to Flutter calls.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    _performDartSideChannelMethodCall(
      'Purchases-CustomerInfoUpdated',
      mockCustomerInfoResponse,
    );
    var listener1Called = false;
    Purchases.addCustomerInfoUpdateListener((customerInfo) {
      expect(customerInfo.originalAppUserId, 'pepe');
      listener1Called = true;
    });
    final mockCustomerInfoResponse2 =
        Map<String, dynamic>.from(mockCustomerInfoResponse);
    mockCustomerInfoResponse2['originalAppUserId'] = 'pepe2';
    _performDartSideChannelMethodCall(
      'Purchases-CustomerInfoUpdated',
      mockCustomerInfoResponse2,
    );
    var listener2Called = false;
    Purchases.addCustomerInfoUpdateListener((customerInfo) {
      expect(customerInfo.originalAppUserId, 'pepe2');
      listener2Called = true;
    });
    expect(listener1Called, true);
    expect(listener2Called, true);
  });

  test('getProductsList returns list of products', () async {
    response = [
      {
        'identifier': 'monthly_intro_pricing_one_week',
        'description': 'Monthly Product Intro Pricing One Week',
        'title': 'Monthly Product Intro Pricing One Week (PurchasesSample)',
        'price': 4.99,
        'priceString': '\$4.99',
        'currencyCode': 'USD',
        'introPrice': {
          'price': 0,
          'priceString': '\$0.00',
          'period': 'P1W',
          'cycles': 1,
          'periodUnit': 'DAY',
          'periodNumberOfUnits': 7,
        },
        'discounts': null,
      }
    ];
    final list = await Purchases.getProducts(['sku_a']);
    expect(list.length, 1);
  });

  test('canMakePayments with no params calls successfully', () async {
    response = Random().nextBool();
    final receivedCanMakePayments = await Purchases.canMakePayments();

    expect(receivedCanMakePayments, response);
    expect(log, <Matcher>[
      isMethodCall('canMakePayments', arguments: {'features': []}),
    ]);
  });

  test('canMakePayments with empty list calls successfully', () async {
    response = Random().nextBool();
    final receivedCanMakePayments = await Purchases.canMakePayments([]);

    expect(receivedCanMakePayments, response);
    expect(log, <Matcher>[
      isMethodCall('canMakePayments', arguments: {'features': []}),
    ]);
  });

  test('canMakePayments with params calls successfully', () async {
    response = Random().nextBool();
    final receivedCanMakePayments =
        await Purchases.canMakePayments([BillingFeature.subscriptions]);

    expect(receivedCanMakePayments, response);
    expect(log, <Matcher>[
      isMethodCall(
        'canMakePayments',
        arguments: {
          'features': [0],
        },
      ),
    ]);
  });

  test('canMakePayments params mapped to ordinals successfully', () async {
    response = Random().nextBool();
    final receivedCanMakePayments = await Purchases.canMakePayments([
      BillingFeature.subscriptions,
      BillingFeature.priceChangeConfirmation,
      BillingFeature.subscriptionsOnVr,
      BillingFeature.subscriptionsUpdate,
      BillingFeature.inAppItemsOnVr,
    ]);

    expect(receivedCanMakePayments, response);
    expect(log, <Matcher>[
      isMethodCall(
        'canMakePayments',
        arguments: {
          'features': [0, 4, 3, 1, 2],
        },
      ),
    ]);
  });

  test('logIn calls successfully', () async {
    try {
      final mockCreated = randomGenerator.nextBool();
      response = {
        'created': mockCreated,
        'customerInfo': mockCustomerInfoResponse,
      };
      final logInResult = await Purchases.logIn('appUserID');
      expect(
        logInResult.customerInfo,
        CustomerInfo.fromJson(mockCustomerInfoResponse),
      );
      expect(logInResult.created, mockCreated);
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('configure passes IAM settings', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..iamEnabled = true
        ..keychainAccessGroup = 'group.com.revenuecat.test',
    );
    final arguments = log.single.arguments as Map;
    expect(log.single.method, 'setupPurchases');
    expect(arguments['iamEnabled'], true);
    expect(arguments['keychainAccessGroup'], 'group.com.revenuecat.test');
  });

  test('logInWithIdentity sends the identity and parses CustomerInfo',
      () async {
    response = mockCustomerInfoResponse;
    final customerInfo = await Purchases.logInWithIdentity(
      const IdentityCredential(
        source: IdentitySource.signInWithApple,
        token: 'id_token',
      ),
    );
    expect(customerInfo, CustomerInfo.fromJson(mockCustomerInfoResponse));
    expect(log, <Matcher>[
      isMethodCall(
        'logInWithIdentity',
        arguments: {
          'identity': {'source': 'apple', 'token': 'id_token'},
        },
      ),
    ]);
  });

  test('logInWithIdentity sends the Facebook email', () async {
    response = mockCustomerInfoResponse;
    await Purchases.logInWithIdentity(
      const IdentityCredential(
        source: IdentitySource.facebook,
        token: 'fb_token',
        email: 'user@example.com',
      ),
    );
    expect(log, <Matcher>[
      isMethodCall(
        'logInWithIdentity',
        arguments: {
          'identity': {
            'source': 'facebook',
            'token': 'fb_token',
            'email': 'user@example.com',
          },
        },
      ),
    ]);
  });

  test('logInWithIdentity throws when the native call fails', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: '11', message: 'Invalid credentials');
    });
    await expectLater(
      Purchases.logInWithIdentity(
        const IdentityCredential(source: IdentitySource.oidc, token: 't'),
      ),
      throwsA(isA<PlatformException>()),
    );
  });

  test('IdentitySource values match the native raw values', () {
    expect(IdentitySource.signInWithApple.value, 'apple');
    expect(IdentitySource.oidc.value, 'oidc');
    expect(IdentitySource.google.value, 'google');
    expect(IdentitySource.firebase.value, 'firebase');
    expect(IdentitySource.facebook.value, 'facebook');
  });

  test('getCurrentAccessToken returns the native token', () async {
    response = 'access_token';
    expect(await Purchases.getCurrentAccessToken(), 'access_token');
    expect(log, <Matcher>[
      isMethodCall('getCurrentAccessToken', arguments: null),
    ]);

    response = null;
    expect(await Purchases.getCurrentAccessToken(), isNull);
  });

  test('logOut calls successfully', () async {
    try {
      response = mockCustomerInfoResponse;
      final customerInfo = await Purchases.logOut();
      expect(
        customerInfo,
        CustomerInfo.fromJson(mockCustomerInfoResponse),
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('syncPurchases calls successfully', () async {
    // ignore: deprecated_member_use_from_same_package
    await Purchases.syncPurchases();
    expect(
      log,
      <Matcher>[isMethodCall('syncPurchases', arguments: null)],
    );
  });

  test('syncPurchasesForResult returns updated customer info', () async {
    response = mockCustomerInfoResponse;
    final result = await Purchases.syncPurchasesForResult();
    expect(
      log,
      <Matcher>[isMethodCall('syncPurchasesForResult', arguments: null)],
    );
    expect(
      result,
      SyncPurchasesResult(CustomerInfo.fromJson(mockCustomerInfoResponse)),
    );
  });

  test('syncPurchasesForResult propagates errors', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: '10', message: 'network error');
    });
    await expectLater(
      Purchases.syncPurchasesForResult(),
      throwsA(isA<PlatformException>()),
    );
  });

  test('recordPurchase sends productIdentifier and parses transaction',
      () async {
    response = mockStoreTransaction;
    final result = await Purchases.recordPurchase('mock_product_id');
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'recordPurchaseForProductID',
          arguments: {'productIdentifier': 'mock_product_id'},
        ),
      ],
    );
    expect(result, StoreTransaction.fromJson(mockStoreTransaction));
  });

  test('errors are mapped correctly', () {
    expect(PurchasesErrorCode.unknownError.index, 0);
    expect(PurchasesErrorCode.purchaseCancelledError.index, 1);
    expect(PurchasesErrorCode.storeProblemError.index, 2);
    expect(PurchasesErrorCode.purchaseNotAllowedError.index, 3);
    expect(PurchasesErrorCode.purchaseInvalidError.index, 4);
    expect(PurchasesErrorCode.productNotAvailableForPurchaseError.index, 5);
    expect(PurchasesErrorCode.productAlreadyPurchasedError.index, 6);
    expect(PurchasesErrorCode.receiptAlreadyInUseError.index, 7);
    expect(PurchasesErrorCode.invalidReceiptError.index, 8);
    expect(PurchasesErrorCode.missingReceiptFileError.index, 9);
    expect(PurchasesErrorCode.networkError.index, 10);
    expect(PurchasesErrorCode.invalidCredentialsError.index, 11);
    expect(PurchasesErrorCode.unexpectedBackendResponseError.index, 12);
    expect(PurchasesErrorCode.receiptInUseByOtherSubscriberError.index, 13);
    expect(PurchasesErrorCode.invalidAppUserIdError.index, 14);
    expect(PurchasesErrorCode.operationAlreadyInProgressError.index, 15);
    expect(PurchasesErrorCode.unknownBackendError.index, 16);
    expect(PurchasesErrorCode.invalidAppleSubscriptionKeyError.index, 17);
    expect(PurchasesErrorCode.ineligibleError.index, 18);
    expect(PurchasesErrorCode.insufficientPermissionsError.index, 19);
    expect(PurchasesErrorCode.paymentPendingError.index, 20);
    expect(PurchasesErrorCode.invalidSubscriberAttributesError.index, 21);
    expect(PurchasesErrorCode.logOutWithAnonymousUserError.index, 22);
    expect(PurchasesErrorCode.configurationError.index, 23);
    expect(PurchasesErrorCode.unsupportedError.index, 24);
    expect(PurchasesErrorCode.emptySubscriberAttributesError.index, 25);
    expect(PurchasesErrorCode.productDiscountMissingIdentifierError.index, 26);
    expect(PurchasesErrorCode.unknownNonNativeError.index, 27);
    expect(
      PurchasesErrorCode
          .productDiscountMissingSubscriptionGroupIdentifierError.index,
      28,
    );
    expect(PurchasesErrorCode.customerInfoError.index, 29);
    expect(PurchasesErrorCode.systemInfoError.index, 30);
    expect(PurchasesErrorCode.beginRefundRequestError.index, 31);
    expect(PurchasesErrorCode.productRequestTimeout.index, 32);
    expect(PurchasesErrorCode.apiEndpointBlocked.index, 33);
    expect(PurchasesErrorCode.invalidPromotionalOfferError.index, 34);
    expect(PurchasesErrorCode.offlineConnectionError.index, 35);
    expect(PurchasesErrorCode.featureNotAvailableInCustomEntitlementsComputationMode.index, 36);
    expect(PurchasesErrorCode.signatureVerificationFailed.index, 37);
    expect(PurchasesErrorCode.featureNotSupportedWithStoreKit1.index, 38);
    expect(PurchasesErrorCode.invalidWebPurchaseToken.index, 39);
    expect(PurchasesErrorCode.purchaseBelongsToOtherUser.index, 40);
    expect(PurchasesErrorCode.expiredWebPurchaseToken.index, 41);
    expect(PurchasesErrorCode.testStoreSimulatedPurchaseError.index, 42);
  });

  test('PurchasesErrorHelper maps errors correctly', () {
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '0')),
      PurchasesErrorCode.unknownError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '1')),
      PurchasesErrorCode.purchaseCancelledError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '2')),
      PurchasesErrorCode.storeProblemError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '3')),
      PurchasesErrorCode.purchaseNotAllowedError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '4')),
      PurchasesErrorCode.purchaseInvalidError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '5')),
      PurchasesErrorCode.productNotAvailableForPurchaseError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '6')),
      PurchasesErrorCode.productAlreadyPurchasedError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '7')),
      PurchasesErrorCode.receiptAlreadyInUseError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '8')),
      PurchasesErrorCode.invalidReceiptError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '9')),
      PurchasesErrorCode.missingReceiptFileError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '10')),
      PurchasesErrorCode.networkError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '11')),
      PurchasesErrorCode.invalidCredentialsError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '12')),
      PurchasesErrorCode.unexpectedBackendResponseError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '13')),
      PurchasesErrorCode.receiptInUseByOtherSubscriberError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '14')),
      PurchasesErrorCode.invalidAppUserIdError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '15')),
      PurchasesErrorCode.operationAlreadyInProgressError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '16')),
      PurchasesErrorCode.unknownBackendError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '17')),
      PurchasesErrorCode.invalidAppleSubscriptionKeyError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '18')),
      PurchasesErrorCode.ineligibleError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '19')),
      PurchasesErrorCode.insufficientPermissionsError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '20')),
      PurchasesErrorCode.paymentPendingError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '21')),
      PurchasesErrorCode.invalidSubscriberAttributesError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '22')),
      PurchasesErrorCode.logOutWithAnonymousUserError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '23')),
      PurchasesErrorCode.configurationError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '24')),
      PurchasesErrorCode.unsupportedError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '25')),
      PurchasesErrorCode.emptySubscriberAttributesError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '26')),
      PurchasesErrorCode.productDiscountMissingIdentifierError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '27')),
      PurchasesErrorCode.unknownNonNativeError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '28')),
      PurchasesErrorCode.productDiscountMissingSubscriptionGroupIdentifierError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '29')),
      PurchasesErrorCode.customerInfoError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '30')),
      PurchasesErrorCode.systemInfoError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '31')),
      PurchasesErrorCode.beginRefundRequestError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '32')),
      PurchasesErrorCode.productRequestTimeout,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '33')),
      PurchasesErrorCode.apiEndpointBlocked,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '34')),
      PurchasesErrorCode.invalidPromotionalOfferError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '35')),
      PurchasesErrorCode.offlineConnectionError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '36')),
      PurchasesErrorCode.featureNotAvailableInCustomEntitlementsComputationMode,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '37')),
      PurchasesErrorCode.signatureVerificationFailed,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '38')),
      PurchasesErrorCode.featureNotSupportedWithStoreKit1,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '39')),
      PurchasesErrorCode.invalidWebPurchaseToken,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '40')),
      PurchasesErrorCode.purchaseBelongsToOtherUser,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '41')),
      PurchasesErrorCode.expiredWebPurchaseToken,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '42')),
      PurchasesErrorCode.testStoreSimulatedPurchaseError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '43')),
      PurchasesErrorCode.itemNotPurchasedError,
    );
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: '9999')),
      PurchasesErrorCode.unknownError,
    );
  });

  test('PurchasesErrorHelper maps non-numeric codes to unknownError', () {
    expect(
      PurchasesErrorHelper.getErrorCode(PlatformException(code: 'invalidArgs')),
      PurchasesErrorCode.unknownError,
    );
  });

  test('purchase calls successfully with package and all params', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
      );
      const mockPackage = Package(
        '\$rc_lifetime',
        PackageType.lifetime,
        mockStoreProduct,
        PresentedOfferingContext('main', null, null),
      );
      const promotionalOffer = PromotionalOffer(
          'identifier',
          'keyIdentifier',
          'nonce',
          'signature',
          1234567890,
      );
      final purchaseParams = PurchaseParams.package(
        mockPackage,
        googleProductChangeInfo: GoogleProductChangeInfo(
          'old_product_id',
          prorationMode: GoogleProrationMode.immediateAndChargeFullPrice,
        ),
        googleIsPersonalizedPrice: true,
        promotionalOffer: promotionalOffer,
        customerEmail: 'testemail@revenuecat.com',
      );
      final purchasePackageResult =
      await Purchases.purchase(purchaseParams);
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchasePackage',
            arguments: <String, dynamic>{
              'packageIdentifier': '\$rc_lifetime',
              'currency': 'USD',
              'presentedOfferingContext': <String, dynamic>{
                'offeringIdentifier': 'main',
                'placementIdentifier': null,
                'targetingContext': null,
              },
              'googleOldProductIdentifier': 'old_product_id',
              'storeReplacementMode': 'CHARGE_FULL_PRICE',
              'googleIsPersonalizedPrice': true,
              'signedDiscountTimestamp': '1234567890',
              'winBackOfferIdentifier': null,
              'customerEmail': 'testemail@revenuecat.com',
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchase with win-back offer calls successfully', () async {
    try {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
      );
      const mockPackage = Package(
        '\$rc_lifetime',
        PackageType.lifetime,
        mockStoreProduct,
        PresentedOfferingContext('main', null, null),
      );
      const winBackOffer = WinBackOffer(
        'win_back_identifier',
        4.99,
        'USD4.99',
        0,
        'P1M',
        'month',
        1,
      );
      const purchaseParams = PurchaseParams.package(
        mockPackage,
        winBackOffer: winBackOffer,
      );
      final purchasePackageResult =
      await Purchases.purchase(purchaseParams);
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchasePackageWithWinBackOffer',
            arguments: <String, dynamic>{
              'packageIdentifier': '\$rc_lifetime',
              'currency': 'USD',
              'presentedOfferingContext': <String, dynamic>{
                'offeringIdentifier': 'main',
                'placementIdentifier': null,
                'targetingContext': null,
              },
              'googleOldProductIdentifier': null,
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
              'signedDiscountTimestamp': null,
              'winBackOfferIdentifier': 'win_back_identifier',
              'customerEmail': null,
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test(
      'purchase with StoreProductChangeInfo without replacementMode does not fallback to GoogleProductChangeInfo',
      () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
      );
      const mockPackage = Package(
        '\$rc_lifetime',
        PackageType.lifetime,
        mockStoreProduct,
        PresentedOfferingContext('main', null, null),
      );
      const storeProductChangeInfo = StoreProductChangeInfo(
        'old_product_id',
        replacementMode: null,
      );
      final googleProductChangeInfo = GoogleProductChangeInfo(
        'google_old_product_id',
        prorationMode: GoogleProrationMode.immediateAndChargeFullPrice,
      );
      final purchaseParams = PurchaseParams.package(
        mockPackage,
        productChangeInfo: storeProductChangeInfo,
        googleProductChangeInfo: googleProductChangeInfo,
      );
      final purchasePackageResult = await Purchases.purchase(purchaseParams);
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchasePackage',
            arguments: <String, dynamic>{
              'packageIdentifier': '\$rc_lifetime',
              'currency': 'USD',
              'presentedOfferingContext': <String, dynamic>{
                'offeringIdentifier': 'main',
                'placementIdentifier': null,
                'targetingContext': null,
              },
              'googleOldProductIdentifier': 'old_product_id',
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
              'signedDiscountTimestamp': null,
              'winBackOfferIdentifier': null,
              'customerEmail': null,
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchase on mobile does not send web product change info', () async {
    response = {
      'productIdentifier': 'product.identifier',
      'customerInfo': mockCustomerInfoResponse,
      'transaction': mockStoreTransaction,
    };
    const mockStoreProduct = StoreProduct(
      'com.revenuecat.lifetime',
      'description',
      'lifetime (PurchasesSample)',
      199.99,
      '\$199.99',
      'USD',
    );
    const mockPackage = Package(
      '\$rc_lifetime',
      PackageType.lifetime,
      mockStoreProduct,
      PresentedOfferingContext('main', null, null),
    );
    await Purchases.purchase(
      PurchaseParams.package(
        mockPackage,
        productChangeInfo: const StoreProductChangeInfo('old_product_id'),
        webProductChangeInfo: const WebBillingProductChangeInfo(
          subscriptionId: 'sub_monthly',
          subscriberToken: 'subscriber-token',
        ),
      ),
    );

    expect(log.single.arguments.containsKey('webProductChangeInfo'), isFalse);
    expect(log.single.arguments['googleOldProductIdentifier'], 'old_product_id');
  });

  test('purchase calls successfully with package and minimum params', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
      );
      const mockPackage = Package(
        '\$rc_lifetime',
        PackageType.lifetime,
        mockStoreProduct,
        PresentedOfferingContext('main', null, null),
      );
      const purchaseParams = PurchaseParams.package(
          mockPackage,
      );
      final purchasePackageResult =
      await Purchases.purchase(purchaseParams);
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchasePackage',
            arguments: <String, dynamic>{
              'packageIdentifier': '\$rc_lifetime',
              'currency': 'USD',
              'presentedOfferingContext': <String, dynamic>{
                'offeringIdentifier': 'main',
                'placementIdentifier': null,
                'targetingContext': null,
              },
              'googleOldProductIdentifier': null,
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
              'signedDiscountTimestamp': null,
              'winBackOfferIdentifier': null,
              'customerEmail': null,
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchase calls successfully with store product and all params', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const presentedOfferingContext = PresentedOfferingContext('main', null, null);
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
        productCategory: ProductCategory.nonSubscription,
        presentedOfferingContext: presentedOfferingContext,
      );
      const promotionalOffer = PromotionalOffer(
        'identifier',
        'keyIdentifier',
        'nonce',
        'signature',
        1234567890,
      );
      final purchaseParams = PurchaseParams.storeProduct(
          mockStoreProduct,
          googleProductChangeInfo: GoogleProductChangeInfo(
            'old_product_id',
            prorationMode: GoogleProrationMode.immediateAndChargeFullPrice,
          ),
          googleIsPersonalizedPrice: true,
          promotionalOffer: promotionalOffer,
          customerEmail: 'testemail@revenuecat.com',
      );
      final purchaseProductResult =
      await Purchases.purchase(purchaseParams);
      expect(
        purchaseProductResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseProduct',
            arguments: <String, dynamic>{
              'productIdentifier': 'com.revenuecat.lifetime',
              'type': 'nonSubscription',
              'presentedOfferingContext': <String, dynamic>{
                'offeringIdentifier': 'main',
                'placementIdentifier': null,
                'targetingContext': null,
              },
              'googleOldProductIdentifier': 'old_product_id',
              'storeReplacementMode': 'CHARGE_FULL_PRICE',
              'googleIsPersonalizedPrice': true,
              'signedDiscountTimestamp': '1234567890',
              'winBackOfferIdentifier': null,
              'customerEmail': 'testemail@revenuecat.com'
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchase calls successfully with store product and win back offer', () async {
    try {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const presentedOfferingContext = PresentedOfferingContext('main', null, null);
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
        productCategory: ProductCategory.nonSubscription,
        presentedOfferingContext: presentedOfferingContext,
      );
      const winBackOffer = WinBackOffer(
        'win_back_identifier',
        4.99,
        'USD4.99',
        0,
        'P1M',
        'month',
        1,
      );
      const purchaseParams = PurchaseParams.storeProduct(
        mockStoreProduct,
        winBackOffer: winBackOffer,
      );
      final purchaseProductResult =
      await Purchases.purchase(purchaseParams);
      expect(
        purchaseProductResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseProductWithWinBackOffer',
            arguments: <String, dynamic>{
              'productIdentifier': 'com.revenuecat.lifetime',
              'type': 'nonSubscription',
              'presentedOfferingContext': <String, dynamic>{
                'offeringIdentifier': 'main',
                'placementIdentifier': null,
                'targetingContext': null,
              },
              'googleOldProductIdentifier': null,
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
              'signedDiscountTimestamp': null,
              'winBackOfferIdentifier': 'win_back_identifier',
              'customerEmail': null,
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('purchase calls successfully with store product and minimum params', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
        productCategory: ProductCategory.nonSubscription,
      );
      const purchaseParams = PurchaseParams.storeProduct(
          mockStoreProduct,
      );
      final purchaseProductResult =
      await Purchases.purchase(purchaseParams);
      expect(
        purchaseProductResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseProduct',
            arguments: <String, dynamic>{
              'productIdentifier': 'com.revenuecat.lifetime',
              'type': 'nonSubscription',
              'presentedOfferingContext': null,
              'googleOldProductIdentifier': null,
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
              'signedDiscountTimestamp': null,
              'winBackOfferIdentifier': null,
              'customerEmail': null,
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchase calls successfully with subscription option and all params', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const presentedOfferingContext = PresentedOfferingContext('main', null, null);
      const mockSubscriptionOption = SubscriptionOption(
        'subscription_option_id',
        'com.revenuecat.monthly',
        'com.revenuecat.monthly',
        [],
        [],
        false,
        Period(PeriodUnit.month, 1, 'P1M'),
        false,
        null,
        null,
        null,
        presentedOfferingContext,
        null,
      );
      final purchaseParams = PurchaseParams.subscriptionOption(
          mockSubscriptionOption,
          googleProductChangeInfo: GoogleProductChangeInfo(
            'old_product_id',
            prorationMode: GoogleProrationMode.immediateAndChargeFullPrice,
          ),
          googleIsPersonalizedPrice: true,
          customerEmail: 'testemail@revenuecat.com',
      );
      final purchaseSubscriptionOptionResult =
      await Purchases.purchase(purchaseParams);
      expect(
        purchaseSubscriptionOptionResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseSubscriptionOption',
            arguments: <String, dynamic>{
              'productIdentifier': 'com.revenuecat.monthly',
              'optionIdentifier': 'subscription_option_id',
              'presentedOfferingContext': <String, dynamic>{
                'offeringIdentifier': 'main',
                'placementIdentifier': null,
                'targetingContext': null,
              },
              'googleOldProductIdentifier': 'old_product_id',
              'storeReplacementMode': 'CHARGE_FULL_PRICE',
              'googleIsPersonalizedPrice': true,
              'signedDiscountTimestamp': null,
              'winBackOfferIdentifier': null,
              'customerEmail': 'testemail@revenuecat.com',
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchase calls successfully with subscription option and minimum params', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockSubscriptionOption = SubscriptionOption(
        'subscription_option_id',
        'com.revenuecat.monthly',
        'com.revenuecat.monthly',
        [],
        [],
        false,
        Period(PeriodUnit.month, 1, 'P1M'),
        false,
        null,
        null,
        null,
        null,
        null,
      );
      const purchaseParams = PurchaseParams.subscriptionOption(
          mockSubscriptionOption,
      );
      final purchaseSubscriptionOptionResult =
      await Purchases.purchase(purchaseParams);
      expect(
        purchaseSubscriptionOptionResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseSubscriptionOption',
            arguments: <String, dynamic>{
              'productIdentifier': 'com.revenuecat.monthly',
              'optionIdentifier': 'subscription_option_id',
              'presentedOfferingContext': null,
              'googleOldProductIdentifier': null,
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
              'signedDiscountTimestamp': null,
              'winBackOfferIdentifier': null,
              'customerEmail': null,
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchasePackage calls successfully', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
      );
      const mockPackage = Package(
        '\$rc_lifetime',
        PackageType.lifetime,
        mockStoreProduct,
        PresentedOfferingContext('main', null, null),
      );
      final purchasePackageResult =
          await Purchases.purchasePackage(mockPackage);
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchasePackage',
            arguments: <String, dynamic>{
              'packageIdentifier': '\$rc_lifetime',
              'currency': 'USD',
              'presentedOfferingContext': <String, dynamic>{
                'offeringIdentifier': 'main',
                'placementIdentifier': null,
                'targetingContext': null,
              },
              'googleOldProductIdentifier': null,
              'googleProrationMode': null,
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test(
      'purchasePackage with GoogleProductChangeInfo and googleIsPersonalizedPrice calls successfully',
      () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
      );
      const mockPackage = Package(
        '\$rc_lifetime',
        PackageType.lifetime,
        mockStoreProduct,
        PresentedOfferingContext('main', null, null),
      );
      final googleProductChangeInfo = GoogleProductChangeInfo(
        'com.revenuecat.weekly',
        prorationMode: GoogleProrationMode.immediateWithTimeProration,
      );
      final purchasePackageResult = await Purchases.purchasePackage(
        mockPackage,
        googleProductChangeInfo: googleProductChangeInfo,
        googleIsPersonalizedPrice: true,
      );
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchasePackage',
            arguments: <String, dynamic>{
              'packageIdentifier': '\$rc_lifetime',
              'currency': 'USD',
              'presentedOfferingContext': <String, dynamic>{
                'offeringIdentifier': 'main',
                'placementIdentifier': null,
                'targetingContext': null,
              },
              'googleOldProductIdentifier': 'com.revenuecat.weekly',
              'googleProrationMode': null,
              'storeReplacementMode': 'WITH_TIME_PRORATION',
              'googleIsPersonalizedPrice': true,
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchaseDiscountedPackage calls successfully', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
      );
      const mockPackage = Package(
        '\$rc_lifetime',
        PackageType.lifetime,
        mockStoreProduct,
        PresentedOfferingContext('main', null, null),
      );
      const mockPaymentDiscount = PromotionalOffer(
        'aIdentifier',
        'aKeyIdentifier',
        'aNonce',
        'aSignature',
        123456,
      );
      final purchasePackageResult = await Purchases.purchaseDiscountedPackage(
        mockPackage,
        mockPaymentDiscount,
      );
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchaseProduct calls successfully', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
      );
      final purchasePackageResult = await Purchases.purchaseProduct(
        mockStoreProduct.identifier,
      );
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseProduct',
            arguments: <String, dynamic>{
              'productIdentifier': 'com.revenuecat.lifetime',
              'type': 'subs',
              'googleOldProductIdentifier': null,
              'googleProrationMode': null,
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
              'presentedOfferingIdentifier': null,
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test(
      'purchaseProduct with the deprecated PurchaseType.inapp calls successfully',
      () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
      );
      final purchasePackageResult = await Purchases.purchaseProduct(
        mockStoreProduct.identifier,
        type: PurchaseType.inapp,
      );
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseProduct',
            arguments: <String, dynamic>{
              'productIdentifier': 'com.revenuecat.lifetime',
              'type': 'inapp',
              'googleOldProductIdentifier': null,
              'googleProrationMode': null,
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
              'presentedOfferingIdentifier': null,
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchaseStoreProduct calls successfully', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
        productCategory: ProductCategory.subscription,
        presentedOfferingContext:
            PresentedOfferingContext('my-offer', null, null),
      );
      final purchasePackageResult =
          await Purchases.purchaseStoreProduct(mockStoreProduct);
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseProduct',
            arguments: <String, dynamic>{
              'productIdentifier': 'com.revenuecat.lifetime',
              'type': 'subscription',
              'googleOldProductIdentifier': null,
              'googleProrationMode': null,
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
              'presentedOfferingIdentifier': 'my-offer',
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchaseDiscountedProduct calls successfully', () async {
    try {
      response = {
        'productIdentifier': 'product.identifier',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const mockStoreProduct = StoreProduct(
        'com.revenuecat.lifetime',
        'description',
        'lifetime (PurchasesSample)',
        199.99,
        '\$199.99',
        'USD',
        presentedOfferingContext:
            PresentedOfferingContext('my-offer', null, null),
      );
      const mockPaymentDiscount = PromotionalOffer(
        'aIdentifier',
        'aKeyIdentifier',
        'aNonce',
        'aSignature',
        123456,
      );
      final purchasePackageResult = await Purchases.purchaseDiscountedProduct(
        mockStoreProduct,
        mockPaymentDiscount,
      );
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseProduct',
            arguments: <String, dynamic>{
              'productIdentifier': 'com.revenuecat.lifetime',
              'signedDiscountTimestamp': '123456',
              'presentedOfferingIdentifier': 'my-offer',
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchaseSubscriptionOption calls successfully on Android', () async {
    try {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      response = {
        'productIdentifier': 'gold:monthly',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const phase = PricingPhase(
        Period(PeriodUnit.month, 1, 'P1M'),
        RecurrenceMode.infiniteRecurring,
        1,
        Price('4.99', 4990000, 'USD'),
        null,
      );
      const mockSubscriptionOption = SubscriptionOption(
        'monthly',
        'gold:monthly',
        'gold',
        [phase],
        [],
        true,
        Period(PeriodUnit.month, 1, 'P1M'),
        false,
        phase,
        null,
        null,
        PresentedOfferingContext('my-offer', null, null),
        null,
      );
      final purchasePackageResult =
          await Purchases.purchaseSubscriptionOption(mockSubscriptionOption);
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseSubscriptionOption',
            arguments: <String, dynamic>{
              'productIdentifier': 'gold',
              'optionIdentifier': 'monthly',
              'googleOldProductIdentifier': null,
              'googleProrationMode': null,
              'storeReplacementMode': null,
              'googleIsPersonalizedPrice': null,
              'presentedOfferingIdentifier': 'my-offer',
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test(
      'purchaseSubscriptionOption with GoogleProductChangeInfo and googleIsPersonalizedPrice calls successfully on Android',
      () async {
    try {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      response = {
        'productIdentifier': 'gold:monthly',
        'customerInfo': mockCustomerInfoResponse,
        'transaction': mockStoreTransaction,
      };
      const phase = PricingPhase(
        Period(PeriodUnit.month, 1, 'P1M'),
        RecurrenceMode.infiniteRecurring,
        1,
        Price('4.99', 4990000, 'USD'),
        null,
      );
      const mockSubscriptionOption = SubscriptionOption(
        'monthly',
        'gold:monthly',
        'gold',
        [phase],
        [],
        true,
        Period(PeriodUnit.month, 1, 'P1M'),
        false,
        phase,
        null,
        null,
        PresentedOfferingContext('my-offer', null, null),
        null,
      );
      final googleProductChangeInfo = GoogleProductChangeInfo(
        'silver',
        prorationMode: GoogleProrationMode.immediateWithoutProration,
      );
      final purchasePackageResult = await Purchases.purchaseSubscriptionOption(
        mockSubscriptionOption,
        googleProductChangeInfo: googleProductChangeInfo,
        googleIsPersonalizedPrice: true,
      );
      expect(
        purchasePackageResult,
        PurchaseResult.fromJson(response),
      );

      expect(
        log,
        <Matcher>[
          isMethodCall(
            'purchaseSubscriptionOption',
            arguments: <String, dynamic>{
              'productIdentifier': 'gold',
              'optionIdentifier': 'monthly',
              'googleOldProductIdentifier': 'silver',
              'googleProrationMode': null,
              'storeReplacementMode': 'WITHOUT_PRORATION',
              'googleIsPersonalizedPrice': true,
              'presentedOfferingIdentifier': 'my-offer',
            },
          ),
        ],
      );
    } on PlatformException catch (e) {
      fail('there was an exception $e');
    }
  });

  test('purchaseSubscriptionOption throws error on iOS', () async {
    var catchCalled = false;
    try {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

      const phase = PricingPhase(
        Period(PeriodUnit.month, 1, 'P1M'),
        RecurrenceMode.infiniteRecurring,
        1,
        Price('4.99', 4990000, 'USD'),
        null,
      );
      const mockSubscriptionOption = SubscriptionOption(
        'monthly',
        'gold:monthly',
        'gold',
        [phase],
        [],
        true,
        Period(PeriodUnit.month, 1, 'P1M'),
        false,
        phase,
        null,
        null,
        null,
        null,
      );
      await Purchases.purchaseSubscriptionOption(mockSubscriptionOption);

      fail('an exception should have been thrown');
    } on UnsupportedPlatformException catch (_) {
      catchCalled = true;
    }

    expect(catchCalled, true);
  });

  test('setupPurchases with amazon', () async {
    await Purchases.setup(
      'api_key',
      appUserId: 'cesar',
      purchasesAreCompletedBy: PurchasesAreCompletedByMyApp(
        storeKitVersion: StoreKitVersion.storeKit2,
      ),
      useAmazon: true,
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'cesar',
            'purchasesAreCompletedBy': 'MY_APP',
            'userDefaultsSuiteName': null,
            'storeKitVersion': 'STOREKIT_2',
            'useAmazon': true,
            'store': 'AMAZON',
            'galaxyBillingMode': null,
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('configure with amazon', () async {
    await Purchases.configure(
      AmazonConfiguration('api_key')
        ..appUserID = 'cesar'
        ..purchasesAreCompletedBy = const PurchasesAreCompletedByRevenueCat()
        ..pendingTransactionsForPrepaidPlansEnabled = true,
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'cesar',
            'purchasesAreCompletedBy': 'REVENUECAT',
            'userDefaultsSuiteName': null,
            'useAmazon': true,
            'store': 'AMAZON',
            'galaxyBillingMode': null,
            'storeKitVersion': 'DEFAULT',
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': true,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('configure with base configuration', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..appUserID = 'cesar'
        ..purchasesAreCompletedBy = PurchasesAreCompletedByMyApp(
          storeKitVersion: StoreKitVersion.defaultVersion,
        ),
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'cesar',
            'purchasesAreCompletedBy': 'MY_APP',
            'userDefaultsSuiteName': null,
            'storeKitVersion': 'DEFAULT',
            'useAmazon': false,
            'store': 'PLAY_STORE',
            'galaxyBillingMode': null,
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('configure sends an explicit entitlementVerificationMode', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..entitlementVerificationMode = EntitlementVerificationMode.disabled,
    );
    expect(
      log.single.arguments['entitlementVerificationMode'],
      'DISABLED',
    );
  });

  test('entitlementVerificationMode is unset by default', () {
    expect(
      PurchasesConfiguration('api_key').entitlementVerificationMode,
      isNull,
    );
  });

  test('configure with base configuration and using amazon', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..appUserID = 'cesar'
        ..purchasesAreCompletedBy = PurchasesAreCompletedByMyApp(
          storeKitVersion: StoreKitVersion.defaultVersion,
        )
        ..store = Store.amazon,
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'cesar',
            'purchasesAreCompletedBy': 'MY_APP',
            'userDefaultsSuiteName': null,
            'storeKitVersion': 'DEFAULT',
            'useAmazon': true,
            'store': 'AMAZON',
            'galaxyBillingMode': null,
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('configure throws for Store.galaxy on a base configuration', () async {
    await expectLater(
      Purchases.configure(
        PurchasesConfiguration('api_key')..store = Store.galaxy,
      ),
      throwsA(
        isA<PlatformException>().having(
          PurchasesErrorHelper.getErrorCode,
          'error code',
          PurchasesErrorCode.configurationError,
        ),
      ),
    );
    expect(log, isEmpty);
  });

  test('configure sends the Galaxy store setup attached by the add-on', () async {
    final configuration = PurchasesConfiguration('api_key');
    var billingMode = 'TEST';
    galaxyStoreSetup[configuration] =
        () => GalaxyStoreSetup(galaxyBillingMode: billingMode);
    billingMode = 'ALWAYS_FAIL';

    await Purchases.configure(configuration);

    final arguments = log.single.arguments as Map;
    expect(arguments['store'], 'GALAXY');
    expect(arguments['galaxyBillingMode'], 'ALWAYS_FAIL');
  });

  test('configure with automaticDeviceIdentifierCollectionEnabled false', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..appUserID = 'cesar'
        ..automaticDeviceIdentifierCollectionEnabled = false,
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'cesar',
            'purchasesAreCompletedBy': 'REVENUECAT',
            'userDefaultsSuiteName': null,
            'storeKitVersion': 'DEFAULT',
            'useAmazon': false,
            'store': 'PLAY_STORE',
            'galaxyBillingMode': null,
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': false,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('configure with automaticDeviceIdentifierCollectionEnabled true', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..automaticDeviceIdentifierCollectionEnabled = true,
    );
    expect(
      log.single.arguments['automaticDeviceIdentifierCollectionEnabled'],
      true,
    );
  });

  test('automaticDeviceIdentifierCollectionEnabled is true by default', () {
    expect(
      PurchasesConfiguration('api_key')
          .automaticDeviceIdentifierCollectionEnabled,
      true,
    );
  });

  test('configure sends null device identifier collection values by default',
      () async {
    await Purchases.configure(PurchasesConfiguration('api_key'));
    final arguments = log.single.arguments as Map;
    expect(arguments['automaticDeviceIdentifierCollectionEnabled'], isNull);
    expect(arguments['deviceIdentifierCollectionMode'], isNull);
  });

  test('automaticDeviceIdentifierCollectionEnabled follows the mode when set',
      () {
    expect(
      (PurchasesConfiguration('api_key')
            ..deviceIdentifierCollectionMode =
                DeviceIdentifierCollectionMode.functional)
          .automaticDeviceIdentifierCollectionEnabled,
      false,
    );
    expect(
      (PurchasesConfiguration('api_key')
            ..deviceIdentifierCollectionMode =
                DeviceIdentifierCollectionMode.manualOnly)
          .automaticDeviceIdentifierCollectionEnabled,
      false,
    );
    expect(
      (PurchasesConfiguration('api_key')
            ..automaticDeviceIdentifierCollectionEnabled = false
            ..deviceIdentifierCollectionMode =
                DeviceIdentifierCollectionMode.automatic)
          .automaticDeviceIdentifierCollectionEnabled,
      true,
    );
    expect(
      (PurchasesConfiguration('api_key')
            ..automaticDeviceIdentifierCollectionEnabled = false)
          .automaticDeviceIdentifierCollectionEnabled,
      false,
    );
  });

  test('configure sends the explicit bool, not the value derived from the mode',
      () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..automaticDeviceIdentifierCollectionEnabled = false
        ..deviceIdentifierCollectionMode =
            DeviceIdentifierCollectionMode.automatic,
    );
    final arguments = log.single.arguments as Map;
    expect(arguments['automaticDeviceIdentifierCollectionEnabled'], false);
    expect(arguments['deviceIdentifierCollectionMode'], 'AUTOMATIC');
  });

  test('deviceIdentifierCollectionMode is unset by default', () {
    expect(
      PurchasesConfiguration('api_key').deviceIdentifierCollectionMode,
      isNull,
    );
  });

  test('configure with deviceIdentifierCollectionMode automatic', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..deviceIdentifierCollectionMode =
            DeviceIdentifierCollectionMode.automatic,
    );
    expect(
      log.single.arguments['deviceIdentifierCollectionMode'],
      'AUTOMATIC',
    );
  });

  test('configure with deviceIdentifierCollectionMode functional', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..deviceIdentifierCollectionMode =
            DeviceIdentifierCollectionMode.functional,
    );
    expect(
      log.single.arguments['deviceIdentifierCollectionMode'],
      'FUNCTIONAL',
    );
  });

  test('configure with deviceIdentifierCollectionMode manualOnly', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..deviceIdentifierCollectionMode =
            DeviceIdentifierCollectionMode.manualOnly,
    );
    expect(
      log.single.arguments['deviceIdentifierCollectionMode'],
      'MANUAL_ONLY',
    );
  });

  test('configure with preferredUILocaleOverride', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..appUserID = 'cesar'
        ..preferredUILocaleOverride = 'de_DE',
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'cesar',
            'purchasesAreCompletedBy': 'REVENUECAT',
            'userDefaultsSuiteName': null,
            'storeKitVersion': 'DEFAULT',
            'useAmazon': false,
            'store': 'PLAY_STORE',
            'galaxyBillingMode': null,
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': 'de_DE',
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('configure with diagnosticsEnabled', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..appUserID = 'cesar'
        ..diagnosticsEnabled = true,
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'cesar',
            'purchasesAreCompletedBy': 'REVENUECAT',
            'userDefaultsSuiteName': null,
            'storeKitVersion': 'DEFAULT',
            'useAmazon': false,
            'store': 'PLAY_STORE',
            'galaxyBillingMode': null,
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': true,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': false,
            'enableExternalPurchasesInSimulator': true,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('configure with useExternalPurchaseCustomLinks', () async {
    await Purchases.configure(
      PurchasesConfiguration('api_key')
        ..appUserID = 'cesar'
        ..useExternalPurchaseCustomLinks = true
        ..enableExternalPurchasesInSimulator = false,
    );
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'setupPurchases',
          arguments: <String, dynamic>{
            'apiKey': 'api_key',
            'appUserId': 'cesar',
            'purchasesAreCompletedBy': 'REVENUECAT',
            'userDefaultsSuiteName': null,
            'storeKitVersion': 'DEFAULT',
            'useAmazon': false,
            'store': 'PLAY_STORE',
            'galaxyBillingMode': null,
            'shouldShowInAppMessagesAutomatically': true,
            'entitlementVerificationMode': null,
            'pendingTransactionsForPrepaidPlansEnabled': false,
            'automaticDeviceIdentifierCollectionEnabled': null,
            'deviceIdentifierCollectionMode': null,
            'diagnosticsEnabled': false,
            'preferredUILocaleOverride': null,
            'useExternalPurchaseCustomLinks': true,
            'enableExternalPurchasesInSimulator': false,
            'iamEnabled': false,
            'keychainAccessGroup': null,
          },
        ),
      ],
    );
  });

  test('overridePreferredUILocale', () async {
    await Purchases.overridePreferredUILocale('es-ES');
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'overridePreferredUILocale',
          arguments: <String, dynamic>{
            'locale': 'es-ES',
          },
        ),
      ],
    );
  });

  test('overridePreferredUILocale with null reverts to system default', () async {
    await Purchases.overridePreferredUILocale(null);
    expect(
      log,
      <Matcher>[
        isMethodCall(
          'overridePreferredUILocale',
          arguments: <String, dynamic>{
            'locale': null,
          },
        ),
      ],
    );
  });

  test(
      'beginRefundRequestForActiveEntitlement calls channel correctly for success',
      () async {
    response = 0; // Success code
    final refundRequestStatus =
        await Purchases.beginRefundRequestForActiveEntitlement();

    expect(refundRequestStatus, RefundRequestStatus.success);
    expect(log, <Matcher>[
      isMethodCall(
        'beginRefundRequestForActiveEntitlement',
        arguments: null,
      ),
    ]);
  });

  test(
      'beginRefundRequestForActiveEntitlement calls channel correctly for user cancelled',
      () async {
    response = 1; // User cancelled code
    final refundRequestStatus =
        await Purchases.beginRefundRequestForActiveEntitlement();

    expect(refundRequestStatus, RefundRequestStatus.userCancelled);
    expect(log, <Matcher>[
      isMethodCall(
        'beginRefundRequestForActiveEntitlement',
        arguments: null,
      ),
    ]);
  });

  test(
      'beginRefundRequestForActiveEntitlement calls channel correctly for error',
      () async {
    response = 2; // Error code
    final refundRequestStatus =
        await Purchases.beginRefundRequestForActiveEntitlement();

    expect(refundRequestStatus, RefundRequestStatus.error);
    expect(log, <Matcher>[
      isMethodCall(
        'beginRefundRequestForActiveEntitlement',
        arguments: null,
      ),
    ]);
  });

  test(
      'beginRefundRequestForActiveEntitlement throws UnsupportedPlatformException',
      () async {
    response = null;
    try {
      await Purchases.beginRefundRequestForActiveEntitlement();
      fail('Should have thrown an exception');
    } on UnsupportedPlatformException {
      // Success
    }
  });

  test('beginRefundRequestForProduct calls channel correctly', () async {
    response = 0; // Success

    const mockStoreProduct = StoreProduct(
      'com.revenuecat.lifetime',
      'description',
      'lifetime (PurchasesSample)',
      199.99,
      '\$199.99',
      'USD',
    );

    final refundRequestStatus =
        await Purchases.beginRefundRequestForProduct(mockStoreProduct);

    expect(refundRequestStatus, RefundRequestStatus.success);
    expect(log, <Matcher>[
      isMethodCall(
        'beginRefundRequestForProduct',
        arguments: {'productIdentifier': 'com.revenuecat.lifetime'},
      ),
    ]);
  });

  test('beginRefundRequestForEntitlement calls channel correctly', () async {
    response = 0; // Success

    final entitlementInfoJson = {
      'identifier': 'almost_pro',
      'isActive': true,
      'willRenew': true,
      'periodType': 'NORMAL',
      'latestPurchaseDateMillis': 1.58759855E9,
      'latestPurchaseDate': '2020-04-22T23:35:50.000Z',
      'originalPurchaseDateMillis': 1.591725245E9,
      'originalPurchaseDate': '2020-06-09T17:54:05.000Z',
      'expirationDateMillis': null,
      'expirationDate': null,
      'productIdentifier': 'consumable',
      'isSandbox': true,
      'unsubscribeDetectedAt': null,
      'unsubscribeDetectedAtMillis': null,
      'billingIssueDetectedAt': null,
      'billingIssueDetectedAtMillis': null,
      'store': Store.appStore,
    };
    final entitlementInfo = EntitlementInfo.fromJson(entitlementInfoJson);

    final refundRequestStatus =
        await Purchases.beginRefundRequestForEntitlement(entitlementInfo);

    expect(refundRequestStatus, RefundRequestStatus.success);
    expect(log, <Matcher>[
      isMethodCall(
        'beginRefundRequestForEntitlement',
        arguments: {'entitlementIdentifier': 'almost_pro'},
      ),
    ]);
  });

  test('setLogHandler works correctly', () async {
    LogLevel? receivedLogLevel;
    const expectedMessage = 'A log sent';
    await Purchases.setLogHandler((logLevel, message) {
      expect(message, expectedMessage);
      receivedLogLevel = logLevel;
    });
    for (final logLevel in LogLevel.values) {
      _performDartSideChannelMethodCall(
        'Purchases-LogHandlerEvent',
        {
          'logLevel': logLevel.name.toUpperCase(),
          'message': expectedMessage,
        },
      );
      expect(receivedLogLevel, logLevel);
    }
  });

  test('setLogHandler logs as info if log level not found', () async {
    LogLevel? receivedLogLevel;
    await Purchases.setLogHandler((logLevel, message) {
      receivedLogLevel = logLevel;
    });
    _performDartSideChannelMethodCall(
      'Purchases-LogHandlerEvent',
      {
        'logLevel': 'wrong',
        'message': 'A log sent',
      },
    );
    expect(receivedLogLevel, LogLevel.info);
  });

  test('syncAmazonPurchase calls channel correctly', () async {
    await Purchases.syncAmazonPurchase(
      'productID_test',
      'receiptID_test',
      'amazonUserID_test',
      'isoCurrencyCode_test',
      3.4,
      1700000000000,
    );
    expect(log, <Matcher>[
      isMethodCall(
        'syncAmazonPurchase',
        arguments: {
          'productID': 'productID_test',
          'receiptID': 'receiptID_test',
          'amazonUserID': 'amazonUserID_test',
          'isoCurrencyCode': 'isoCurrencyCode_test',
          'price': 3.4,
          'purchaseTime': 1700000000000,
        },
      ),
    ]);
  });

  test(
      'syncAmazonPurchase calls channel correctly with null price and isoCurrencyCode',
      () async {
    await Purchases.syncAmazonPurchase(
      'productID_test',
      'receiptID_test',
      'amazonUserID_test',
      null,
      null,
      1700000000000,
    );
    expect(log, <Matcher>[
      isMethodCall(
        'syncAmazonPurchase',
        arguments: {
          'productID': 'productID_test',
          'receiptID': 'receiptID_test',
          'amazonUserID': 'amazonUserID_test',
          'isoCurrencyCode': null,
          'price': null,
          'purchaseTime': 1700000000000,
        },
      ),
    ]);
  });

  test('syncObserverModeAmazonPurchase calls channel correctly', () async {
    await Purchases.syncObserverModeAmazonPurchase(
      'productID_test',
      'receiptID_test',
      'amazonUserID_test',
      'isoCurrencyCode_test',
      3.4,
    );
    expect(log, <Matcher>[
      isMethodCall(
        'syncObserverModeAmazonPurchase',
        arguments: {
          'productID': 'productID_test',
          'receiptID': 'receiptID_test',
          'amazonUserID': 'amazonUserID_test',
          'isoCurrencyCode': 'isoCurrencyCode_test',
          'price': 3.4,
        },
      ),
    ]);
  });

  test(
      'syncObserverModeAmazonPurchase calls channel correctly with null price and isoCurrencyCode',
      () async {
    await Purchases.syncObserverModeAmazonPurchase(
      'productID_test',
      'receiptID_test',
      'amazonUserID_test',
      null,
      null,
    );
    expect(log, <Matcher>[
      isMethodCall(
        'syncObserverModeAmazonPurchase',
        arguments: {
          'productID': 'productID_test',
          'receiptID': 'receiptID_test',
          'amazonUserID': 'amazonUserID_test',
          'isoCurrencyCode': null,
          'price': null,
        },
      ),
    ]);
  });

  test('showInAppMessages works correctly when passing arguments', () async {
    await Purchases.showInAppMessages(
      types: {
        InAppMessageType.billingIssue,
        InAppMessageType.priceIncreaseConsent,
        InAppMessageType.generic,
      },
    );
    expect(log, <Matcher>[
      isMethodCall(
        'showInAppMessages',
        arguments: {
          'types': [0, 1, 2],
        },
      ),
    ]);
  });

  test('showInAppMessages works correctly when not passing arguments',
      () async {
    await Purchases.showInAppMessages();
    expect(log, <Matcher>[
      isMethodCall(
        'showInAppMessages',
        arguments: {
          'types': null,
        },
      ),
    ]);
  });

  test('parseAsWebPurchaseRedemption works correctly', () async {
    const link = 'custom-scheme://redeem_web_purchase?redemption_token=1234';
    response = true;
    final webPurchaseRedemption =
        await Purchases.parseAsWebPurchaseRedemption(link);
    expect(log, <Matcher>[
      isMethodCall(
        'isWebPurchaseRedemptionURL',
        arguments: {
          'urlString': link,
        },
      ),
    ]);
    expect(webPurchaseRedemption, isNotNull);
  });

  test('redeemWebPurchase works correctly', () async {
    const link = 'custom-scheme://redeem_web_purchase?redemption_token=1234';
    const webPurchaseRedemption = WebPurchaseRedemption(link);
    response = {
      'result': 'SUCCESS',
      'customerInfo': mockCustomerInfoResponse,
    };
    final webPurchaseRedemptionResult =
        await Purchases.redeemWebPurchase(webPurchaseRedemption);
    expect(log, <Matcher>[
      isMethodCall(
        'redeemWebPurchase',
        arguments: {
          'redemptionLink': link,
        },
      ),
    ]);
    WebPurchaseRedemptionSuccess? expiredOrNull;
    switch (webPurchaseRedemptionResult) {
      case WebPurchaseRedemptionSuccess(:final customerInfo):
        expect(customerInfo, CustomerInfo.fromJson(mockCustomerInfoResponse));
        expiredOrNull = webPurchaseRedemptionResult;
      case _:
        break;
    }
    expect(expiredOrNull, isNotNull);
  });

  test('getVirtualCurrencies works correctly', () async {
    response = mockVirtualCurrenciesResponse;

    final virtualCurrencies = await Purchases.getVirtualCurrencies();

    expect(log, <Matcher>[
      isMethodCall(
        'getVirtualCurrencies',
        arguments: null,
      ),
    ]);

    expect(virtualCurrencies, isNotNull);
    final gold = virtualCurrencies.all['GLD'];
    expect(gold, isNotNull);
    expect(gold!.balance, 100);
    expect(gold.name, 'Gold');
    expect(gold.code, 'GLD');
    expect(gold.serverDescription, 'It\'s gold');

    final gem = virtualCurrencies.all['GEM'];
    expect(gem, isNotNull);
    expect(gem!.balance, 100);
    expect(gem.name, 'Gem');
    expect(gem.code, 'GEM');
    expect(gem.serverDescription, null);
  });

  test('invalidateVirtualCurrenciesCache works correctly', () async {
    await Purchases.invalidateVirtualCurrenciesCache();
    expect(log, <Matcher>[
      isMethodCall(
        'invalidateVirtualCurrenciesCache',
        arguments: null,
      ),
    ]);
  });

  test(
      'getCachedVirtualCurrencies works correctly for cached virtual currencies',
      () async {
    response = mockVirtualCurrenciesResponse;
    final virtualCurrencies = await Purchases.getCachedVirtualCurrencies();

    expect(log, <Matcher>[
      isMethodCall(
        'getCachedVirtualCurrencies',
        arguments: null,
      ),
    ]);

    expect(virtualCurrencies, isNotNull);
    final gold = virtualCurrencies!.all['GLD'];
    expect(gold, isNotNull);
    expect(gold!.balance, 100);
    expect(gold.name, 'Gold');
    expect(gold.code, 'GLD');
    expect(gold.serverDescription, 'It\'s gold');

    final gem = virtualCurrencies.all['GEM'];
    expect(gem, isNotNull);
    expect(gem!.balance, 100);
    expect(gem.name, 'Gem');
    expect(gem.code, 'GEM');
    expect(gem.serverDescription, null);
  });

  test(
      'getCachedVirtualCurrencies works correctly for no cached virtual currencies',
      () async {
    response = null;
    final virtualCurrencies = await Purchases.getCachedVirtualCurrencies();

    expect(log, <Matcher>[
      isMethodCall(
        'getCachedVirtualCurrencies',
        arguments: null,
      ),
    ]);

    expect(virtualCurrencies, isNull);
  });

  const customPaywallPresentedOfferingContext = PresentedOfferingContext(
    'my-offering',
    'onboarding',
    PresentedOfferingTargetingContext(7, 'rule_1'),
  );
  const customPaywallStoreProduct = StoreProduct(
    'com.revenuecat.monthly',
    'description',
    'monthly (PurchasesSample)',
    9.99,
    '\$9.99',
    'USD',
  );
  const customPaywallPackage = Package(
    '\$rc_monthly',
    PackageType.monthly,
    customPaywallStoreProduct,
    customPaywallPresentedOfferingContext,
  );
  const customPaywallOffering = Offering(
    'my-offering',
    'Custom paywall offering',
    <String, Object>{},
    <Package>[customPaywallPackage],
  );
  const customPaywallOfferingWithoutPackages = Offering(
    'empty-offering',
    'Custom paywall offering without packages',
    <String, Object>{},
    <Package>[],
  );
  const customPaywallPresentedOfferingContextJson = <String, dynamic>{
    'offeringIdentifier': 'my-offering',
    'placementIdentifier': 'onboarding',
    'targetingContext': <String, dynamic>{
      'revision': 7,
      'ruleId': 'rule_1',
    },
  };

  test('trackCustomPaywallImpression works correctly with params', () async {
    await Purchases.trackCustomPaywallImpression(
      params: const CustomPaywallImpressionParams(paywallId: 'my-paywall'),
    );
    expect(log, <Matcher>[
      isMethodCall(
        'trackCustomPaywallImpression',
        arguments: {
          'paywallId': 'my-paywall',
        },
      ),
    ]);
  });

  test('trackCustomPaywallImpression works correctly without params',
      () async {
    await Purchases.trackCustomPaywallImpression();
    expect(log, <Matcher>[
      isMethodCall(
        'trackCustomPaywallImpression',
        arguments: {},
      ),
    ]);
  });

  test('trackCustomPaywallImpression works correctly with null params',
      () async {
    await Purchases.trackCustomPaywallImpression(params: null);
    expect(log, <Matcher>[
      isMethodCall(
        'trackCustomPaywallImpression',
        arguments: {},
      ),
    ]);
  });

  test('trackCustomPaywallImpression does not send null ids',
      () async {
    await Purchases.trackCustomPaywallImpression(
      params: const CustomPaywallImpressionParams(
        paywallId: null,
        offeringId: null,
      ),
    );
    expect(log, <Matcher>[
      isMethodCall(
        'trackCustomPaywallImpression',
        arguments: {},
      ),
    ]);
  });

  test('trackCustomPaywallImpression sends empty string ids', () async {
    await Purchases.trackCustomPaywallImpression(
      params: CustomPaywallImpressionParams(
        paywallId: '',
        offeringId: '',
      ),
    );
    expect(log, <Matcher>[
      isMethodCall(
        'trackCustomPaywallImpression',
        arguments: {
          'paywallId': '',
          'offeringId': '',
        },
      ),
    ]);
  });

  test('trackCustomPaywallImpression works correctly with offeringId only',
      () async {
    await Purchases.trackCustomPaywallImpression(
      params: CustomPaywallImpressionParams(offeringId: 'my-offering'),
    );
    expect(log, <Matcher>[
      isMethodCall(
        'trackCustomPaywallImpression',
        arguments: {
          'offeringId': 'my-offering',
        },
      ),
    ]);
  });

  test('trackCustomPaywallImpression derives context from offering', () async {
    await Purchases.trackCustomPaywallImpression(
      params: const CustomPaywallImpressionParams(
        paywallId: 'my-paywall',
        offering: customPaywallOffering,
      ),
    );
    expect(log, <Matcher>[
      isMethodCall(
        'trackCustomPaywallImpression',
        arguments: {
          'paywallId': 'my-paywall',
          'offeringId': 'my-offering',
          'presentedOfferingContext': customPaywallPresentedOfferingContextJson,
        },
      ),
    ]);
  });

  test('trackCustomPaywallImpression prefers offering over offeringId',
      () async {
    await Purchases.trackCustomPaywallImpression(
      params: const CustomPaywallImpressionParams(
        paywallId: 'my-paywall',
        offering: customPaywallOffering,
        offeringId: 'legacy-offering',
      ),
    );
    expect(log, <Matcher>[
      isMethodCall(
        'trackCustomPaywallImpression',
        arguments: {
          'paywallId': 'my-paywall',
          'offeringId': 'my-offering',
          'presentedOfferingContext': customPaywallPresentedOfferingContextJson,
        },
      ),
    ]);
  });

  test(
      'trackCustomPaywallImpression sends offeringId for offering without packages',
      () async {
    await Purchases.trackCustomPaywallImpression(
      params: const CustomPaywallImpressionParams(
        offering: customPaywallOfferingWithoutPackages,
      ),
    );
    expect(log, <Matcher>[
      isMethodCall(
        'trackCustomPaywallImpression',
        arguments: {
          'offeringId': 'empty-offering',
        },
      ),
    ]);
  });

  test('trackCustomPaywallImpression works correctly with both params',
      () async {
    await Purchases.trackCustomPaywallImpression(
      params: const CustomPaywallImpressionParams(
        paywallId: 'my-paywall',
        offeringId: 'my-offering',
      ),
    );
    expect(log, <Matcher>[
      isMethodCall(
        'trackCustomPaywallImpression',
        arguments: {
          'paywallId': 'my-paywall',
          'offeringId': 'my-offering',
        },
      ),
    ]);
  });

  test('trackAdDisplayed sends correct method and arguments', () async {
    await Purchases.adTracker.trackAdDisplayed(AdDisplayedData(
      mediatorName: AdMediatorName.adMob,
      adFormat: AdFormat.interstitial,
      adUnitId: 'unit-1',
      impressionId: 'imp-1',
    ));
    expect(log, <Matcher>[
      isMethodCall('trackAdDisplayed', arguments: {
        'networkName': null,
        'mediatorName': 'AdMob',
        'adFormat': 'interstitial',
        'placement': null,
        'adUnitId': 'unit-1',
        'impressionId': 'imp-1',
      }),
    ]);
  });

  test('trackAdDisplayed includes optional fields when set', () async {
    await Purchases.adTracker.trackAdDisplayed(AdDisplayedData(
      networkName: 'SomeNetwork',
      mediatorName: AdMediatorName.adMob,
      adFormat: AdFormat.banner,
      placement: 'home',
      adUnitId: 'unit-2',
      impressionId: 'imp-2',
    ));
    expect(log, <Matcher>[
      isMethodCall('trackAdDisplayed', arguments: {
        'networkName': 'SomeNetwork',
        'mediatorName': 'AdMob',
        'adFormat': 'banner',
        'placement': 'home',
        'adUnitId': 'unit-2',
        'impressionId': 'imp-2',
      }),
    ]);
  });

  test('trackAdOpened sends correct method and arguments', () async {
    await Purchases.adTracker.trackAdOpened(AdOpenedData(
      mediatorName: AdMediatorName.appLovin,
      adFormat: AdFormat.rewarded,
      adUnitId: 'unit-3',
      impressionId: 'imp-3',
    ));
    expect(log, <Matcher>[
      isMethodCall('trackAdOpened', arguments: {
        'networkName': null,
        'mediatorName': 'AppLovin',
        'adFormat': 'rewarded',
        'placement': null,
        'adUnitId': 'unit-3',
        'impressionId': 'imp-3',
      }),
    ]);
  });

  test('trackAdLoaded sends correct method and arguments', () async {
    await Purchases.adTracker.trackAdLoaded(AdLoadedData(
      mediatorName: AdMediatorName.adMob,
      adFormat: AdFormat.nativeAd,
      adUnitId: 'unit-4',
      impressionId: 'imp-4',
    ));
    expect(log, <Matcher>[
      isMethodCall('trackAdLoaded', arguments: {
        'networkName': null,
        'mediatorName': 'AdMob',
        'adFormat': 'native',
        'placement': null,
        'adUnitId': 'unit-4',
        'impressionId': 'imp-4',
      }),
    ]);
  });

  test('trackAdRevenue sends correct method and arguments', () async {
    await Purchases.adTracker.trackAdRevenue(AdRevenueData(
      mediatorName: AdMediatorName.adMob,
      adFormat: AdFormat.interstitial,
      adUnitId: 'unit-5',
      impressionId: 'imp-5',
      revenueMicros: 1000000,
      currency: 'USD',
      precision: AdRevenuePrecision.exact,
    ));
    expect(log, <Matcher>[
      isMethodCall('trackAdRevenue', arguments: {
        'networkName': null,
        'mediatorName': 'AdMob',
        'adFormat': 'interstitial',
        'placement': null,
        'adUnitId': 'unit-5',
        'impressionId': 'imp-5',
        'revenueMicros': 1000000,
        'currency': 'USD',
        'precision': 'exact',
      }),
    ]);
  });

  test('trackAdFailedToLoad sends correct method and arguments', () async {
    await Purchases.adTracker.trackAdFailedToLoad(AdFailedToLoadData(
      mediatorName: AdMediatorName.adMob,
      adFormat: AdFormat.banner,
      adUnitId: 'unit-6',
    ));
    expect(log, <Matcher>[
      isMethodCall('trackAdFailedToLoad', arguments: {
        'mediatorName': 'AdMob',
        'adFormat': 'banner',
        'placement': null,
        'adUnitId': 'unit-6',
        'mediatorErrorCode': null,
      }),
    ]);
  });

  test('trackAdFailedToLoad includes optional fields when set', () async {
    await Purchases.adTracker.trackAdFailedToLoad(AdFailedToLoadData(
      mediatorName: AdMediatorName.adMob,
      adFormat: AdFormat.banner,
      placement: 'footer',
      adUnitId: 'unit-6',
      mediatorErrorCode: 42,
    ));
    expect(log, <Matcher>[
      isMethodCall('trackAdFailedToLoad', arguments: {
        'mediatorName': 'AdMob',
        'adFormat': 'banner',
        'placement': 'footer',
        'adUnitId': 'unit-6',
        'mediatorErrorCode': 42,
      }),
    ]);
  });

  test('trackAdRewardEarnedUnverified sends correct method and arguments',
      () async {
    await Purchases.adTracker.trackAdRewardEarnedUnverified(
      AdRewardEarnedUnverifiedData(
        mediatorName: AdMediatorName.adMob,
        adFormat: AdFormat.rewarded,
        adUnitId: 'unit-7',
        impressionId: 'imp-7',
      ),
    );
    expect(log, <Matcher>[
      isMethodCall('trackAdRewardEarnedUnverified', arguments: {
        'networkName': null,
        'mediatorName': 'AdMob',
        'adFormat': 'rewarded',
        'placement': null,
        'adUnitId': 'unit-7',
        'impressionId': 'imp-7',
      }),
    ]);
  });

  test('trackAdRewardEarnedUnverified includes optional fields when set',
      () async {
    await Purchases.adTracker.trackAdRewardEarnedUnverified(
      AdRewardEarnedUnverifiedData(
        networkName: 'SomeNetwork',
        mediatorName: AdMediatorName.appLovin,
        adFormat: AdFormat.rewardedInterstitial,
        placement: 'footer',
        adUnitId: 'unit-7',
        impressionId: 'imp-7',
      ),
    );
    expect(log, <Matcher>[
      isMethodCall('trackAdRewardEarnedUnverified', arguments: {
        'networkName': 'SomeNetwork',
        'mediatorName': 'AppLovin',
        'adFormat': 'rewarded_interstitial',
        'placement': 'footer',
        'adUnitId': 'unit-7',
        'impressionId': 'imp-7',
      }),
    ]);
  });

  test('trackRewardedAdPromptShown sends correct method and arguments',
      () async {
    await Purchases.adTracker.trackRewardedAdPromptShown(AdRewardPromptShownData(
      mediatorName: AdMediatorName.adMob,
      adUnitId: 'unit-7',
    ));
    expect(log, <Matcher>[
      isMethodCall('trackRewardedAdPromptShown', arguments: {
        'mediatorName': 'AdMob',
        'placement': null,
        'adUnitId': 'unit-7',
      }),
    ]);
  });

  test('trackRewardedAdPromptShown includes optional fields when set',
      () async {
    await Purchases.adTracker.trackRewardedAdPromptShown(AdRewardPromptShownData(
      mediatorName: AdMediatorName.adMob,
      placement: 'footer',
      adUnitId: 'unit-7',
    ));
    expect(log, <Matcher>[
      isMethodCall('trackRewardedAdPromptShown', arguments: {
        'mediatorName': 'AdMob',
        'placement': 'footer',
        'adUnitId': 'unit-7',
      }),
    ]);
  });

  test('trackRewardedAdPromptAccepted sends correct method and arguments',
      () async {
    await Purchases.adTracker
        .trackRewardedAdPromptAccepted(AdRewardPromptAcceptedData(
      mediatorName: AdMediatorName.adMob,
      adUnitId: 'unit-8',
    ));
    expect(log, <Matcher>[
      isMethodCall('trackRewardedAdPromptAccepted', arguments: {
        'mediatorName': 'AdMob',
        'placement': null,
        'adUnitId': 'unit-8',
      }),
    ]);
  });

  test('trackRewardedAdPromptAccepted includes optional fields when set',
      () async {
    await Purchases.adTracker
        .trackRewardedAdPromptAccepted(AdRewardPromptAcceptedData(
      mediatorName: AdMediatorName.adMob,
      placement: 'footer',
      adUnitId: 'unit-8',
    ));
    expect(log, <Matcher>[
      isMethodCall('trackRewardedAdPromptAccepted', arguments: {
        'mediatorName': 'AdMob',
        'placement': 'footer',
        'adUnitId': 'unit-8',
      }),
    ]);
  });

  test('setOnesignalUserID sends correct method and arguments', () async {
    await Purchases.setOnesignalUserID('onesignal-user-id');
    expect(log, <Matcher>[
      isMethodCall('setOnesignalUserID', arguments: {
        'onesignalUserID': 'onesignal-user-id',
      }),
    ]);
  });
}
