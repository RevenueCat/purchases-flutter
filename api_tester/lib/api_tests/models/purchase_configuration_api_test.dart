import 'package:purchases_flutter/object_wrappers.dart';

// ignore_for_file: unused_element
// ignore_for_file: unused_local_variable
// ignore_for_file: deprecated_member_use
class _PurchaseConfigurationApiTest {
  void _checkConstructor() {
    PurchasesConfiguration configuration = PurchasesConfiguration("fakeApiKey");
  }

  void _checkProperties(PurchasesConfiguration configuration) {
    String? appUserId = configuration.appUserID;
    String? userDefaultsSuiteName = configuration.userDefaultsSuiteName;
    Store? store = configuration.store;
    PurchasesAreCompletedBy? purchasesAreCompletedBy =
        configuration.purchasesAreCompletedBy;
    StoreKitVersion? storeKitVersion = configuration.storeKitVersion;
    configuration.appUserID = null;
    configuration.appUserID = "fakeUserId";
    configuration.purchasesAreCompletedBy = purchasesAreCompletedBy;
    configuration.userDefaultsSuiteName = null;
    configuration.userDefaultsSuiteName = "fakeSuiteName";
    configuration.store = null;
    configuration.store = Store.playStore;
    configuration.storeKitVersion = storeKitVersion;
    configuration.automaticDeviceIdentifierCollectionEnabled = true;
    bool automaticDeviceIdentifierCollectionEnabled =
        configuration.automaticDeviceIdentifierCollectionEnabled;
    DeviceIdentifierCollectionMode? deviceIdentifierCollectionMode =
        configuration.deviceIdentifierCollectionMode;
    configuration.deviceIdentifierCollectionMode = null;
    configuration.deviceIdentifierCollectionMode =
        DeviceIdentifierCollectionMode.automatic;
    configuration.deviceIdentifierCollectionMode =
        DeviceIdentifierCollectionMode.functional;
    configuration.deviceIdentifierCollectionMode =
        DeviceIdentifierCollectionMode.manualOnly;
    String value = DeviceIdentifierCollectionMode.automatic.value;
    configuration.diagnosticsEnabled = true;
    bool useExternalPurchaseCustomLinks =
        configuration.useExternalPurchaseCustomLinks;
    configuration.useExternalPurchaseCustomLinks = true;
    bool enableExternalPurchasesInSimulator =
        configuration.enableExternalPurchasesInSimulator;
    configuration.enableExternalPurchasesInSimulator = false;

    // deprecated, but we still need to check that the API hasn't been removed.
    configuration.pendingTransactionsForPrepaidPlansEnabled = true;
  }

  void _checkAmazonConfigurationConstructor() {
    AmazonConfiguration configuration = AmazonConfiguration("fakeApiKey");
  }

  void _checkAmazonConfigurationProperties(AmazonConfiguration configuration) {
    String? appUserId = configuration.appUserID;
    PurchasesAreCompletedBy? purchasesAreCompletedBy =
        configuration.purchasesAreCompletedBy;
    String? userDefaultsSuiteName = configuration.userDefaultsSuiteName;
    Store? store = configuration.store;
    StoreKitVersion? storeKitVersion = configuration.storeKitVersion;
    configuration.appUserID = null;
    configuration.appUserID = "fakeUserId";
    configuration.purchasesAreCompletedBy = purchasesAreCompletedBy;
    configuration.userDefaultsSuiteName = null;
    configuration.userDefaultsSuiteName = "fakeSuiteName";
    configuration.store = null;
    configuration.store = Store.playStore;
    configuration.storeKitVersion = storeKitVersion;
    configuration.automaticDeviceIdentifierCollectionEnabled = true;
    configuration.diagnosticsEnabled = true;
    configuration.iamEnabled = true;
    bool iamEnabled = configuration.iamEnabled;
    configuration.keychainAccessGroup = "group.fake";
    String? keychainAccessGroup = configuration.keychainAccessGroup;
  }
}
