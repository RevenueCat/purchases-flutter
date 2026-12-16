import '../purchases_flutter.dart';
import '../src/explicit_automatic_device_identifier_collection_enabled.dart';

/// Used when calling [configure] to configure the RevenueCat plugin
class PurchasesConfiguration {
  /// RevenueCat API Key.
  final String apiKey;

  PurchasesConfiguration(this.apiKey);

  /// An optional locale identifier to override the device's current locale
  /// for purchases and offerings.
  /// If not set, the device's locale will be used.
  /// Both "es-ES" and "es_ES" formats are supported.
  String? preferredUILocaleOverride;

  /// An optional unique id for identifying the user.
  String? appUserID;

  /// Set this to PurchasesAreCompletedByMyApp and provide a StoreKitVersion
  /// if you have your own IAP implementation and want to only use RevenueCat's
  /// backend. Defaults to PurchasesAreCompletedByRevenueCat.
  ///
  /// If you are on Android and setting this to PurchasesAreCompletedByMyApp, you will have to
  /// acknowledge the purchases yourself.
  /// If your app is only on Android, you may specify any StoreKitVersion,
  /// as it is ignored by the native Android SDK.
  PurchasesAreCompletedBy? purchasesAreCompletedBy;

  /// iOS-only, will be ignored for Android.
  /// Set this if you would like the RevenueCat SDK to store its preferences in
  /// a different NSUserDefaults suite, otherwise it will use
  /// standardUserDefaults. Default is null, which will make the SDK
  /// use standardUserDefaults.
  String? userDefaultsSuiteName;

  /// iOS-only, will be ignored for Android.
  /// By providing StoreKitVersion.defaultVersion, RevenueCat will automatically select the most appropriate StoreKit version
  /// for the app's runtime environment.
  ///
  /// - Warning: Make sure you have an In-App Purchase Key configured in your app.
  /// Please see https://rev.cat/in-app-purchase-key-configuration for more info.
  ///
  /// - Note: StoreKit 2 is only available on iOS 16+. StoreKit 1 will be used for previous iOS versions
  /// regardless of this setting.
  StoreKitVersion? storeKitVersion;

  /// Whether we should show store in-app messages automatically. Both Google Play and the App Store provide in-app
  /// messages for some situations like billing issues. By default, those messages will be shown automatically.
  /// This allows to disable that behavior, so you can display those messages at your convenience. For more information,
  /// check: https://rev.cat/storekit-message and https://rev.cat/googleplayinappmessaging
  bool shouldShowInAppMessagesAutomatically = true;

  /// Required to configure the plugin to be used in the Amazon Appstore.
  /// Values other than [Store.amazon] and [Store.galaxy] don't have any
  /// effect. To use the Galaxy Store, configure with `GalaxyConfiguration`
  /// from the purchases_store_galaxy_flutter package: [Purchases.configure]
  /// throws a `PlatformException` if [Store.galaxy] is set without
  /// using `GalaxyConfiguration`.
  Store? store;

  /// Verification strictness levels for [EntitlementInfo].
  /// When null, the native SDK default applies ([EntitlementVerificationMode.informational]).
  /// See https://rev.cat/trusted-entitlements for more info.
  EntitlementVerificationMode? entitlementVerificationMode;

  /// Enable this setting if you want to allow pending purchases for prepaid subscriptions (only supported
  /// in Google Play). Note that entitlements are not granted until payment is done.
  /// Disabled by default.
  bool pendingTransactionsForPrepaidPlansEnabled = false;

  /// Enable this setting to allow the collection of identifiers when setting the identifier for an
  /// attribution network. For example, when calling [Purchases.setAdjustID] or [Purchases.setAppsflyerID],
  /// the SDK would collect device identifiers, if available, and send them
  /// to RevenueCat. This is required by some attribution networks to attribute installs and re-installs.
  ///
  /// Enabling this setting does NOT mean we will always collect the identifiers. We will only do so when
  /// setting an attribution network ID AND the user has not limited ad tracking on their device.
  ///
  /// Default is enabled.
  @Deprecated('Use deviceIdentifierCollectionMode')
  bool get automaticDeviceIdentifierCollectionEnabled {
    final mode = deviceIdentifierCollectionMode;
    if (mode != null) return mode == DeviceIdentifierCollectionMode.automatic;
    return explicitAutomaticDeviceIdentifierCollectionEnabled[this] ?? true;
  }

  @Deprecated('Use deviceIdentifierCollectionMode')
  set automaticDeviceIdentifierCollectionEnabled(bool enabled) =>
      explicitAutomaticDeviceIdentifierCollectionEnabled[this] = enabled;

  /// Which device identifiers the SDK collects and sends to RevenueCat on its own.
  /// When null, the native SDK default applies ([DeviceIdentifierCollectionMode.automatic]).
  /// Takes precedence over [automaticDeviceIdentifierCollectionEnabled].
  DeviceIdentifierCollectionMode? deviceIdentifierCollectionMode;

  /// Enabling diagnostics will send some performance and debugging information from the SDK to our servers.
  /// Examples of this information include response times, cache hits or error codes.
  /// No personal identifiable information will be collected.
  /// The default value is false.
  bool diagnosticsEnabled = false;

  /// **Experimental**: This API is experimental and may be changed or removed
  /// in a future update.
  ///
  /// iOS-only, will be ignored for Android.
  /// Whether a web purchase button that opens its link in the external browser goes through Apple's
  /// external purchase custom link flow: the customer is shown Apple's disclosure notice, and the
  /// purchase is reported to Apple.
  ///
  /// Disabled by default. Enabling it requires the app to carry Apple's external purchase link
  /// entitlement, otherwise no purchase can be made outside the App Store.
  bool useExternalPurchaseCustomLinks = false;

  /// **Experimental**: This API is experimental and may be changed or removed
  /// in a future update.
  ///
  /// iOS-only, will be ignored for Android.
  /// Whether the simulator offers external purchases in any storefront. When disabled, the simulator
  /// behaves as a device does for a customer who is not eligible.
  ///
  /// Enabled by default. Has no effect on a physical device, nor while
  /// [useExternalPurchaseCustomLinks] is disabled.
  bool enableExternalPurchasesInSimulator = true;

  /// **Experimental**: This API is experimental and may be changed or removed
  /// in a future update.
  ///
  /// Whether the SDK prefers token-based (IAM) user sessions. Required for
  /// [Purchases.logInWithIdentity] and the authentication listeners.
  ///
  /// Disabled by default.
  bool iamEnabled = false;

  /// **Experimental**: This API is experimental and may be changed or removed
  /// in a future update.
  ///
  /// iOS-only, will be ignored for Android.
  /// The keychain access group IAM tokens are stored in, to share them with
  /// app extensions. Ignored unless [iamEnabled] is true.
  String? keychainAccessGroup;
}

/// A [PurchasesConfiguration] convenience object that
/// sets [PurchasesConfiguration.store] to [Store.amazon]
class AmazonConfiguration extends PurchasesConfiguration {
  AmazonConfiguration(String apiKey) : super(apiKey) {
    store = Store.amazon;
  }
}
