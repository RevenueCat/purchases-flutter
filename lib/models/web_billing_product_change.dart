/// Web Billing details for changing the customer's current subscription.
///
/// Pass this to [PurchaseParams.package] on Flutter web. purchases-js then
/// starts a product change instead of a second subscription. Whether the
/// change is applied now or at the end of the period comes from the product
/// change path configured in the RevenueCat dashboard.
///
/// When the customer can hold more than one subscription, set [subscriptionId]
/// or [productIdentifier]. [subscriberToken] is the short-lived token minted
/// by your backend. Omit it only when the SDK was configured with one.
class WebBillingProductChangeInfo {
  /// RevenueCat subscription id (`sub…`) of the subscription to change.
  final String? subscriptionId;

  /// Product identifier of the subscription to change.
  ///
  /// This is the identifier on `CustomerInfo.activeSubscriptions`.
  final String? productIdentifier;

  /// Short-lived subscriber token for this purchase.
  final String? subscriberToken;

  const WebBillingProductChangeInfo({
    this.subscriptionId,
    this.productIdentifier,
    this.subscriberToken,
  });

  /// Map sent across the web method channel. Blank fields are left out.
  Map<String, String> toChannelMap() {
    final info = <String, String>{};
    void add(String key, String? value) {
      if (value == null) {
        return;
      }
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        return;
      }
      info[key] = trimmed;
    }

    add('subscriptionId', subscriptionId);
    add('productIdentifier', productIdentifier);
    add('subscriberToken', subscriberToken);
    return info;
  }
}
