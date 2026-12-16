/// Internal: the Galaxy Store settings that the purchases_store_galaxy_flutter
/// add-on attaches to a `PurchasesConfiguration`, through
/// [galaxyStoreSetup]. Not exported: the Galaxy Store can only be configured
/// through the add-on's `GalaxyConfiguration`.
class GalaxyStoreSetup {
  const GalaxyStoreSetup({required this.galaxyBillingMode});

  final String galaxyBillingMode;
}

/// Evaluated when `Purchases.configure` is called.
///
/// This is an [Expando] rather than a `GalaxyStoreSetup?` field on
/// `PurchasesConfiguration` because Dart has no package-private members: a
/// field would be public API that any app could read or clear, and removing it
/// later would be a breaking change. The Expando keeps it out of
/// `PurchasesConfiguration`'s API entirely.
///
/// It holds a function rather than a `GalaxyStoreSetup` so that a billing mode
/// set after `GalaxyConfiguration` is constructed is still sent.
final galaxyStoreSetup = Expando<GalaxyStoreSetup Function()>();
