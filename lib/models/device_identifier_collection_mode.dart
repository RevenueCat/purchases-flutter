/// Which device identifiers the SDK collects and sends to RevenueCat on its own.
class DeviceIdentifierCollectionMode {
  final String value;

  const DeviceIdentifierCollectionMode._(this.value);

  /// When setting the identifier for an attribution network, for example with
  /// [Purchases.setAdjustID] or [Purchases.setAppsflyerID], the SDK also
  /// collects device identifiers like the IDFA, IDFV, Android advertising ID
  /// or IP, if available, and sends them to RevenueCat. Some attribution
  /// networks need them to attribute installs and re-installs. On iOS, the SDK
  /// also sends the IDFV in the `X-Apple-Device-Identifier` header of its
  /// requests.
  ///
  /// This is the default.
  static const automatic = DeviceIdentifierCollectionMode._('AUTOMATIC');

  /// iOS only: the SDK only sends the IDFV in the `X-Apple-Device-Identifier`
  /// header of its requests, and only collects device identifiers when calling
  /// [Purchases.collectDeviceIdentifiers]. Same as [manualOnly] on Android.
  static const functional = DeviceIdentifierCollectionMode._('FUNCTIONAL');

  /// The SDK sends no device identifiers on its own, and only collects them
  /// when calling [Purchases.collectDeviceIdentifiers].
  ///
  /// On iOS, StoreKit 1 purchases made with a StoreKit Configuration file fail
  /// in this mode: RevenueCat needs the `X-Apple-Device-Identifier` header to
  /// validate those receipts. Use [functional] to keep sending it.
  static const manualOnly = DeviceIdentifierCollectionMode._('MANUAL_ONLY');

  @override
  bool operator ==(Object other) =>
      other is DeviceIdentifierCollectionMode && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
