// ignore_for_file: deprecated_consistency, deprecated_member_use_from_same_package

import 'google_product_change.dart';
import 'package_wrapper.dart';
import 'promotional_offer.dart';
import 'store_product_change.dart';
import 'store_product_wrapper.dart';
import 'subscription_option_wrapper.dart';
import 'web_billing_product_change.dart';
import 'win_back_offer.dart';

/// Parameters for making a purchase.
class PurchaseParams {
  final Package? package;
  final StoreProduct? product;
  final SubscriptionOption? subscriptionOption;
  final StoreProductChangeInfo? productChangeInfo;
  @Deprecated('Use productChangeInfo')
  final GoogleProductChangeInfo? googleProductChangeInfo;
  final bool? googleIsPersonalizedPrice;
  final PromotionalOffer? promotionalOffer;
  final WinBackOffer? winBackOffer;
  final String? customerEmail;
  final WebBillingProductChangeInfo? webProductChangeInfo;

  const PurchaseParams._(
    this.package,
    this.product,
    this.subscriptionOption,
    this.productChangeInfo,
    this.googleProductChangeInfo,
    this.googleIsPersonalizedPrice,
    this.promotionalOffer,
    this.winBackOffer,
    this.customerEmail,
    this.webProductChangeInfo,
  );

  /// Creates purchase parameters for a package.
  ///
  /// [package] The package to purchase.
  ///
  /// [productChangeInfo] Android and store-specific only. Optional [StoreProductChangeInfo] you wish to
  /// change from containing the oldProductIdentifier and the optional replacementMode.
  ///
  /// [googleProductChangeInfo] Android and Google Play only. Optional [GoogleProductChangeInfo] you wish to
  /// change from containing the googleOldProductIdentifier and the optional prorationMode.
  ///
  /// [googleIsPersonalizedPrice] Android and Google Play only. Optional boolean indicates
  /// personalized pricing on products available for purchase in the EU.
  /// For compliance with EU regulations. User will see "This price has been
  /// customized for you" in the purchase dialog when true.
  /// See https://developer.android.com/google/play/billing/integrate#personalized-price
  /// for more info.
  ///
  /// [promotionalOffer] iOS only. Promotional offer that will be applied to the product.
  /// Retrieve this offer using [Purchases.getPromotionalOffer].
  /// Ignored if [winBackOffer] is provided or in Android and web platforms.
  ///
  /// [winBackOffer] iOS only. Win-back offer that will be applied to the product.
  /// Retrieve this offer using [Purchases.getEligibleWinBackOffersForPackage]. If both a promotional offer
  /// and a win-back offer are provided, the promotional offer will be ignored.
  ///
  /// [customerEmail] Web only. The email of the user. If undefined, RevenueCat
  /// will ask the customer for their email.
  ///
  /// [webProductChangeInfo] Web Billing only. Changes the customer's current
  /// Web Billing or Stripe subscription to this package. Ignored on other
  /// platforms. Play [productChangeInfo] is not used for this.
  ///
  const PurchaseParams.package(
    Package package, {
    StoreProductChangeInfo? productChangeInfo,
    @Deprecated('Use productChangeInfo')
    GoogleProductChangeInfo? googleProductChangeInfo,
    bool? googleIsPersonalizedPrice,
    PromotionalOffer? promotionalOffer,
    WinBackOffer? winBackOffer,
    String? customerEmail,
    WebBillingProductChangeInfo? webProductChangeInfo,
  }) : this._(
          package,
          null,
          null,
          productChangeInfo,
          googleProductChangeInfo,
          googleIsPersonalizedPrice,
          promotionalOffer,
          winBackOffer,
          customerEmail,
          webProductChangeInfo,
        );

  /// Creates purchase parameters for a store product.
  ///
  /// [storeProduct] The store product to purchase.
  ///
  /// [productChangeInfo] Android and store-specific only. Optional [StoreProductChangeInfo] you wish to
  /// change from containing the oldProductIdentifier and the optional replacementMode.
  ///
  /// [googleProductChangeInfo] Android and Google Play only. Optional [GoogleProductChangeInfo] you wish to
  /// change from containing the googleOldProductIdentifier and the optional prorationMode.
  ///
  /// [googleIsPersonalizedPrice] Android and Google Play only. Optional boolean indicates
  /// personalized pricing on products available for purchase in the EU.
  /// For compliance with EU regulations. User will see "This price has been
  /// customized for you" in the purchase dialog when true.
  /// See https://developer.android.com/google/play/billing/integrate#personalized-price
  /// for more info.
  ///
  /// [promotionalOffer] iOS only. Promotional offer that will be applied to the product.
  /// Retrieve this offer using [Purchases.getPromotionalOffer].
  /// Ignored if [winBackOffer] is provided or in Android and web platforms.
  ///
  /// [winBackOffer] iOS only. Win-back offer that will be applied to the product.
  /// Retrieve this offer using [Purchases.getEligibleWinBackOffersForProduct].
  /// If both a promotional offer and a win-back offer are provided,
  /// the promotional offer will be ignored.
  ///
  /// [customerEmail] Web only. The email of the user. If undefined, RevenueCat
  /// will ask the customer for their email.
  ///
  /// [webProductChangeInfo] Web Billing only. Store product purchases are not
  /// supported on web, so this value is ignored.
  ///
  const PurchaseParams.storeProduct(
    StoreProduct storeProduct, {
    StoreProductChangeInfo? productChangeInfo,
    @Deprecated('Use productChangeInfo')
    GoogleProductChangeInfo? googleProductChangeInfo,
    bool? googleIsPersonalizedPrice,
    PromotionalOffer? promotionalOffer,
    WinBackOffer? winBackOffer,
    String? customerEmail,
    WebBillingProductChangeInfo? webProductChangeInfo,
  }) : this._(
          null,
          storeProduct,
          null,
          productChangeInfo,
          googleProductChangeInfo,
          googleIsPersonalizedPrice,
          promotionalOffer,
          winBackOffer,
          customerEmail,
          webProductChangeInfo,
        );

  /// Creates purchase parameters for a subscription option. Google Play-only.
  ///
  /// [subscriptionOption] The subscription option to purchase.
  ///
  /// [productChangeInfo] Android and store-specific only. Optional [StoreProductChangeInfo] you wish to
  /// change from containing the oldProductIdentifier and the optional replacementMode.
  ///
  /// [googleProductChangeInfo] Android and Google Play only. Optional [GoogleProductChangeInfo] you wish to
  /// change from containing the googleOldProductIdentifier and the optional prorationMode.
  ///
  /// [googleIsPersonalizedPrice] Android and Google Play only. Optional boolean indicates
  /// personalized pricing on products available for purchase in the EU.
  /// For compliance with EU regulations. User will see "This price has been
  /// customized for you" in the purchase dialog when true.
  /// See https://developer.android.com/google/play/billing/integrate#personalized-price
  /// for more info.
  ///
  /// [customerEmail] Web only. The email of the user. If undefined, RevenueCat
  /// will ask the customer for their email.
  ///
  /// [webProductChangeInfo] Web Billing only. Subscription options are
  /// Google Play purchases, so this value is ignored.
  ///
  const PurchaseParams.subscriptionOption(
    SubscriptionOption subscriptionOption, {
    StoreProductChangeInfo? productChangeInfo,
    @Deprecated('Use productChangeInfo')
    GoogleProductChangeInfo? googleProductChangeInfo,
    bool? googleIsPersonalizedPrice,
    String? customerEmail,
    WebBillingProductChangeInfo? webProductChangeInfo,
  }) : this._(
          null,
          null,
          subscriptionOption,
          productChangeInfo,
          googleProductChangeInfo,
          googleIsPersonalizedPrice,
          null,
          null,
          customerEmail,
          webProductChangeInfo,
        );
}
