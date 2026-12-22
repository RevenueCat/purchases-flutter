package com.revenuecat.purchases_flutter;

import android.app.Activity;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import com.revenuecat.purchases.DangerousSettings;
import com.revenuecat.purchases.Purchases;
import com.revenuecat.purchases.PurchasesErrorCode;
import com.revenuecat.purchases.Store;
import com.revenuecat.purchases.common.PlatformInfo;
import com.revenuecat.purchases.hybridcommon.AuthenticationKt;
import com.revenuecat.purchases.hybridcommon.CommonKt;
import com.revenuecat.purchases.hybridcommon.ErrorContainer;
import com.revenuecat.purchases.hybridcommon.OnNullableResult;
import com.revenuecat.purchases.hybridcommon.OnResult;
import com.revenuecat.purchases.hybridcommon.OnResultAny;
import com.revenuecat.purchases.hybridcommon.OnResultList;
import com.revenuecat.purchases.hybridcommon.SubscriberAttributesKt;
import com.revenuecat.purchases.hybridcommon.mappers.CustomerInfoMapperKt;
import com.revenuecat.purchases.models.InAppMessageType;

import org.jetbrains.annotations.NotNull;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;
import kotlin.UninitializedPropertyAccessException;
import kotlin.Unit;
import kotlin.jvm.functions.Function1;

/**
 * PurchasesFlutterPlugin
 */
public class PurchasesFlutterPlugin implements FlutterPlugin, MethodCallHandler, ActivityAware {
    private static final String TAG = "PurchasesFlutter";
    private static final String INVALID_ARGS_ERROR_CODE =
            String.valueOf(PurchasesErrorCode.PurchaseInvalidError.getCode());

    private static final String CUSTOMER_INFO_UPDATED = "Purchases-CustomerInfoUpdated";
    protected static final String LOG_HANDLER_EVENT = "Purchases-LogHandlerEvent";
    private static final String AUTHENTICATION_ERROR = "Purchases-AuthenticationError";
    private static final String ACCESS_TOKEN_UPDATED = "Purchases-AccessTokenUpdated";

    @Nullable
    private Context applicationContext;
    @Nullable
    private MethodChannel channel;
    @Nullable
    private Activity activity;

    private final Handler handler = new Handler(Looper.getMainLooper());

    private static final String GALAXY_STORE = "GALAXY";
    // Plugin class of the purchases_store_galaxy_flutter add-on. It is only present when the add-on, which brings
    // in the native Galaxy Store dependency, is installed. Keep in sync with the add-on.
    private static final String GALAXY_ADD_ON_PLUGIN_CLASS =
            "com.revenuecat.purchases_store_galaxy_flutter.PurchasesStoreGalaxyFlutterPlugin";

    private static final String PLATFORM_NAME = "flutter";
    private static final String PLUGIN_VERSION = "12.6.0";

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        onAttachedToEngine(binding.getBinaryMessenger(), binding.getApplicationContext());
    }

    private void onAttachedToEngine(BinaryMessenger messenger, Context applicationContext) {
        this.channel = new MethodChannel(messenger, "purchases_flutter");
        this.applicationContext = applicationContext;
        this.channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        if (channel != null) {
            channel.setMethodCallHandler(null);
        }
        this.channel = null;
        this.applicationContext = null;
    }

    @Override
    public void onAttachedToActivity(@NonNull ActivityPluginBinding binding) {
        this.activity = binding.getActivity();
    }

    @Override
    public void onReattachedToActivityForConfigChanges(@NonNull ActivityPluginBinding binding) {
        onAttachedToActivity(binding);
    }

    @Override
    public void onDetachedFromActivity() {
        this.activity = null;
    }

    @Override
    public void onDetachedFromActivityForConfigChanges() {
        onDetachedFromActivity();
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull Result result) {
        switch (call.method) {
            case "setupPurchases":
                String apiKey = call.argument("apiKey");
                String appUserId = call.argument("appUserId");
                String purchasesAreCompletedBy = call.argument("purchasesAreCompletedBy");
                Boolean useAmazon = call.argument("useAmazon");
                // noinspection unused
                String userDefaultsSuiteName = call.argument("userDefaultsSuiteName"); // iOS-only, unused.
                // noinspection unused
                String storeKitVersion = call.argument("storeKitVersion"); // iOS-only, unused.
                Boolean shouldShowInAppMessagesAutomatically = call.argument("shouldShowInAppMessagesAutomatically");
                String verificationMode = call.argument("entitlementVerificationMode");
                Boolean pendingTransactionsForPrepaidPlansEnabled = call
                        .argument("pendingTransactionsForPrepaidPlansEnabled");
                Boolean automaticDeviceIdentifierCollectionEnabled = call
                        .argument("automaticDeviceIdentifierCollectionEnabled");
                Boolean diagnosticsEnabled = call.argument("diagnosticsEnabled");
                String preferredUILocaleOverride = call.argument("preferredUILocaleOverride");
                String deviceIdentifierCollectionMode = call.argument("deviceIdentifierCollectionMode");
                Boolean iamEnabled = call.argument("iamEnabled");
                String storeName = call.argument("store");
                String galaxyBillingMode = call.argument("galaxyBillingMode");
                setupPurchases(apiKey, appUserId, purchasesAreCompletedBy, useAmazon, storeName,
                        galaxyBillingMode, shouldShowInAppMessagesAutomatically, verificationMode,
                        pendingTransactionsForPrepaidPlansEnabled,
                        automaticDeviceIdentifierCollectionEnabled, diagnosticsEnabled,
                        preferredUILocaleOverride, deviceIdentifierCollectionMode, iamEnabled, result);
                break;
            case "setAllowSharingStoreAccount":
                Boolean allowSharing = call.argument("allowSharing");
                setAllowSharingAppStoreAccount(allowSharing, result);
                break;
            case "getOfferings":
                getOfferings(result);
                break;
            case "getCurrentOfferingForPlacement":
                String placementIdentifier = call.argument("placementIdentifier");
                getCurrentOfferingForPlacement(placementIdentifier, result);
                break;
            case "syncAttributesAndOfferingsIfNeeded":
                syncAttributesAndOfferingsIfNeeded(result);
                break;
            case "setAppstackAttributionParams":
                Map<String, Object> appstackData = call.argument("data");
                setAppstackAttributionParams(appstackData, result);
                break;
            case "getProductInfo":
                ArrayList<String> productIdentifiers = call.argument("productIdentifiers");
                String type = call.argument("type");
                getProductInfo(productIdentifiers, type, result);
                break;
            case "purchaseProduct":
                String productIdentifier = call.argument("productIdentifier");
                String googleOldProductIdentifer = call.argument("googleOldProductIdentifier");
                String storeReplacementMode = call.argument("storeReplacementMode");
                Boolean googleIsPersonalizedPrice = call.argument("googleIsPersonalizedPrice");
                type = call.argument("type");
                Map<String, Object> presentedOfferingContext = call.argument("presentedOfferingContext");
                purchaseProduct(productIdentifier, type, googleOldProductIdentifer, storeReplacementMode,
                        googleIsPersonalizedPrice, presentedOfferingContext, result);
                break;
            case "purchasePackage":
                String packageIdentifier = call.argument("packageIdentifier");
                presentedOfferingContext = call.argument("presentedOfferingContext");
                googleOldProductIdentifer = call.argument("googleOldProductIdentifier");
                storeReplacementMode = call.argument("storeReplacementMode");
                googleIsPersonalizedPrice = call.argument("googleIsPersonalizedPrice");
                purchasePackage(packageIdentifier, presentedOfferingContext, googleOldProductIdentifer,
                        storeReplacementMode, googleIsPersonalizedPrice, result);
                break;
            case "purchaseSubscriptionOption":
                productIdentifier = call.argument("productIdentifier");
                String optionIdentifier = call.argument("optionIdentifier");
                googleOldProductIdentifer = call.argument("googleOldProductIdentifier");
                storeReplacementMode = call.argument("storeReplacementMode");
                googleIsPersonalizedPrice = call.argument("googleIsPersonalizedPrice");
                presentedOfferingContext = call.argument("presentedOfferingContext");
                purchaseSubscriptionOption(productIdentifier, optionIdentifier, googleOldProductIdentifer,
                        storeReplacementMode, googleIsPersonalizedPrice, presentedOfferingContext, result);
                break;
            case "getAppUserID":
                getAppUserID(result);
                break;
            case "getStorefront":
                getStorefront(result);
                break;
            case "restorePurchases":
                restorePurchases(result);
                break;
            case "logIn":
                String appUserIDToLogIn = call.argument("appUserID");
                logIn(appUserIDToLogIn, result);
                break;
            case "logOut":
                logOut(result);
                break;
            case "logInWithIdentity":
                Map<String, Object> identity = call.argument("identity");
                logInWithIdentity(identity, result);
                break;
            case "getCurrentAccessToken":
                getCurrentAccessToken(result);
                break;
            case "setDebugLogsEnabled":
                boolean enabled = call.argument("enabled") != null && (boolean) call.argument("enabled");
                setDebugLogsEnabled(enabled, result);
                break;
            case "setLogLevel":
                String level = call.argument("level");
                setLogLevel(level, result);
                break;
            case "setProxyURLString":
                String proxyURLString = call.argument("proxyURLString");
                setProxyURLString(proxyURLString, result);
                break;
            case "overridePreferredUILocale":
                String locale = call.argument("locale");
                overridePreferredUILocale(locale, result);
                break;
            case "getCustomerInfo":
                getCustomerInfo(result);
                break;
            case "syncPurchases":
            case "syncPurchasesForResult":
                syncPurchases(result);
                break;
            case "isAnonymous":
                isAnonymous(result);
                break;
            case "isConfigured":
                isConfigured(result);
                break;
            case "checkTrialOrIntroductoryPriceEligibility":
                productIdentifiers = call.argument("productIdentifiers");
                checkTrialOrIntroductoryPriceEligibility(productIdentifiers, result);
                break;
            case "invalidateCustomerInfoCache":
                invalidateCustomerInfoCache(result);
                break;
            case "getPromotionalOffer":
            case "presentCodeRedemptionSheet":
            case "setSimulatesAskToBuyInSandbox":
            case "beginRefundRequestForActiveEntitlement":
            case "beginRefundRequestForProduct":
            case "beginRefundRequestForEntitlement":
            case "recordPurchaseForProductID":
            case "enableAdServicesAttributionTokenCollection":
            case "eligibleWinBackOffersForProduct":
            case "purchaseProductWithWinBackOffer":
            case "purchasePackageWithWinBackOffer":
                // NOOP
                result.success(null);
                break;
            case "setAttributes":
                Map<String, String> attributes = call.argument("attributes");
                setAttributes(attributes, result);
                break;
            case "setEmail":
                String email = call.argument("email");
                setEmail(email, result);
                break;
            case "setPhoneNumber":
                String phoneNumber = call.argument("phoneNumber");
                setPhoneNumber(phoneNumber, result);
                break;
            case "setDisplayName":
                String displayName = call.argument("displayName");
                setDisplayName(displayName, result);
                break;
            case "setPushToken":
                String pushToken = call.argument("pushToken");
                setPushToken(pushToken, result);
                break;
            case "setAdjustID":
                String adjustID = call.argument("adjustID");
                setAdjustID(adjustID, result);
                break;
            case "setAppsflyerID":
                String appsflyerID = call.argument("appsflyerID");
                setAppsflyerID(appsflyerID, result);
                break;
            case "setFBAnonymousID":
                String fbAnonymousID = call.argument("fbAnonymousID");
                setFBAnonymousID(fbAnonymousID, result);
                break;
            case "setMparticleID":
                String mparticleID = call.argument("mparticleID");
                setMparticleID(mparticleID, result);
                break;
            case "setCleverTapID":
                String cleverTapID = call.argument("cleverTapID");
                setCleverTapID(cleverTapID, result);
                break;
            case "setMixpanelDistinctID":
                String mixpanelDistinctID = call.argument("mixpanelDistinctID");
                setMixpanelDistinctID(mixpanelDistinctID, result);
                break;
            case "setFirebaseAppInstanceID":
                String firebaseAppInstanceID = call.argument("firebaseAppInstanceID");
                setFirebaseAppInstanceID(firebaseAppInstanceID, result);
                break;
            case "setTenjinAnalyticsInstallationID":
                String tenjinAnalyticsInstallationID = call.argument("tenjinAnalyticsInstallationID");
                setTenjinAnalyticsInstallationID(tenjinAnalyticsInstallationID, result);
                break;
            case "setOnesignalID":
                String onesignalID = call.argument("onesignalID");
                setOnesignalID(onesignalID, result);
                break;
            case "setOnesignalUserID":
                String onesignalUserID = call.argument("onesignalUserID");
                setOnesignalUserID(onesignalUserID, result);
                break;
            case "setSingularDeviceID":
                String singularDeviceID = call.argument("singularDeviceID");
                setSingularDeviceID(singularDeviceID, result);
                break;
            case "setAirshipChannelID":
                String airshipChannelID = call.argument("airshipChannelID");
                setAirshipChannelID(airshipChannelID, result);
                break;
            case "setPostHogUserID":
                String postHogUserID = call.argument("postHogUserID");
                setPostHogUserID(postHogUserID, result);
                break;
            case "setMediaSource":
                String mediaSource = call.argument("mediaSource");
                setMediaSource(mediaSource, result);
                break;
            case "setCampaign":
                String campaign = call.argument("campaign");
                setCampaign(campaign, result);
                break;
            case "setAdGroup":
                String adGroup = call.argument("adGroup");
                setAdGroup(adGroup, result);
                break;
            case "setAd":
                String ad = call.argument("ad");
                setAd(ad, result);
                break;
            case "setKeyword":
                String keyword = call.argument("keyword");
                setKeyword(keyword, result);
                break;
            case "setCreative":
                String creative = call.argument("creative");
                setCreative(creative, result);
                break;
            case "collectDeviceIdentifiers":
                collectDeviceIdentifiers(result);
                break;
            case "canMakePayments":
                List<Integer> features = call.argument("features");
                canMakePayments(features, result);
                break;
            case "close":
                close(result);
                break;
            case "setLogHandler":
                setLogHandler(result);
                break;
            case "showInAppMessages":
                ArrayList<Integer> types = call.argument("types");
                showInAppMessages(types, result);
                break;
            case "syncAmazonPurchase":
                String productID = call.argument("productID");
                String receiptID = call.argument("receiptID");
                String amazonUserID = call.argument("amazonUserID");
                String isoCurrencyCode = call.argument("isoCurrencyCode");
                Double price = call.argument("price");
                // Dart ints arrive as Integer or Long depending on magnitude, so read as Number.
                Number purchaseTime = call.argument("purchaseTime");
                syncAmazonPurchase(productID, receiptID, amazonUserID, isoCurrencyCode,
                        price, purchaseTime, result);
                break;
            case "syncObserverModeAmazonPurchase":
                syncObserverModeAmazonPurchase(
                        call.argument("productID"),
                        call.argument("receiptID"),
                        call.argument("amazonUserID"),
                        call.argument("isoCurrencyCode"),
                        call.argument("price"),
                        result);
                break;
            case "isWebPurchaseRedemptionURL":
                String urlString = call.argument("urlString");
                isWebPurchaseRedemptionURL(urlString, result);
                break;
            case "redeemWebPurchase":
                String redemptionLink = call.argument("redemptionLink");
                redeemWebPurchase(redemptionLink, result);
                break;
            case "getVirtualCurrencies":
                getVirtualCurrencies(result);
                break;
            case "invalidateVirtualCurrenciesCache":
                invalidateVirtualCurrenciesCache(result);
                break;
            case "getCachedVirtualCurrencies":
                getCachedVirtualCurrencies(result);
                break;
            case "trackCustomPaywallImpression": {
                Map<String, Object> arguments = call.arguments();
                trackCustomPaywallImpression(
                        arguments != null ? arguments : new HashMap<>(),
                        result);
                break;
            }
            case "trackAdDisplayed":
                trackAdDisplayed(call.arguments(), result);
                break;
            case "trackAdOpened":
                trackAdOpened(call.arguments(), result);
                break;
            case "trackAdLoaded":
                trackAdLoaded(call.arguments(), result);
                break;
            case "trackAdRevenue":
                trackAdRevenue(call.arguments(), result);
                break;
            case "trackAdFailedToLoad":
                trackAdFailedToLoad(call.arguments(), result);
                break;
            case "trackAdRewardEarnedUnverified":
                trackAdRewardEarnedUnverified(call.arguments(), result);
                break;
            case "trackRewardedAdPromptShown":
                trackRewardedAdPromptShown(call.arguments(), result);
                break;
            case "trackRewardedAdPromptAccepted":
                trackRewardedAdPromptAccepted(call.arguments(), result);
                break;
            case "getAdRewards":
                getAdRewards(call.argument("adUnitId"), result);
                break;
            case "generateRewardVerificationToken":
                generateRewardVerificationToken(call.arguments(), result);
                break;
            case "pollRewardVerification":
                pollRewardVerification(call.arguments(), result);
                break;
            default:
                result.notImplemented();
                break;
        }
    }

    private void setupPurchases(String apiKey, String appUserID,
            @Nullable String purchasesAreCompletedBy, @Nullable Boolean useAmazon,
            @Nullable String storeName, @Nullable String galaxyBillingMode,
            @Nullable Boolean shouldShowInAppMessagesAutomatically, @Nullable String verificationMode,
            @Nullable Boolean pendingTransactionsForPrepaidPlansEnabled,
            @Nullable Boolean automaticDeviceIdentifierCollectionEnabled,
            @Nullable Boolean diagnosticsEnabled,
            @Nullable String preferredUILocaleOverride,
            @Nullable String deviceIdentifierCollectionMode,
            @Nullable Boolean iamEnabled,
            final Result result) {
        if (this.applicationContext != null) {
            PlatformInfo platformInfo = new PlatformInfo(PLATFORM_NAME, PLUGIN_VERSION);
            Store store = Store.PLAY_STORE;
            if (GALAXY_STORE.equals(storeName)) {
                if (!isGalaxyAddOnInstalled()) {
                    result.error(
                            String.valueOf(PurchasesErrorCode.ConfigurationError.getCode()),
                            "The Galaxy Store requires the purchases_store_galaxy_flutter package. "
                                    + "Add it and configure with GalaxyConfiguration.",
                            null);
                    return;
                }
                store = Store.GALAXY;
            } else if (useAmazon != null && useAmazon) {
                store = Store.AMAZON;
            }

            CommonKt.configure(this.applicationContext,
                    apiKey,
                    appUserID,
                    purchasesAreCompletedBy,
                    platformInfo,
                    store,
                    new DangerousSettings(),
                    shouldShowInAppMessagesAutomatically,
                    verificationMode,
                    pendingTransactionsForPrepaidPlansEnabled,
                    diagnosticsEnabled,
                    automaticDeviceIdentifierCollectionEnabled,
                    preferredUILocaleOverride,
                    galaxyBillingMode,
                    iamEnabled,
                    deviceIdentifierCollectionMode);

            setUpdatedCustomerInfoListener();
            // Reconfiguring without IAM drops a listener left from an earlier configure.
            if (iamEnabled != null && iamEnabled) {
                setAuthenticationListener();
            } else {
                AuthenticationKt.removeAuthenticationListener();
            }
            result.success(null);
        } else {
            result.error(
                    String.valueOf(PurchasesErrorCode.UnknownError.getCode()),
                    "Purchases can't be setup. There is no Application context",
                    null);
        }
    }

    private static boolean isGalaxyAddOnInstalled() {
        try {
            Class.forName(GALAXY_ADD_ON_PLUGIN_CLASS);
            return true;
        } catch (ClassNotFoundException e) {
            return false;
        }
    }

    private void setUpdatedCustomerInfoListener() {
        Purchases.getSharedInstance().setUpdatedCustomerInfoListener(customerInfo -> {
            CustomerInfoMapperKt.mapAsync(
                    customerInfo,
                    map -> {
                        invokeChannelMethodOnUiThread(CUSTOMER_INFO_UPDATED, map);
                        return Unit.INSTANCE;
                    }
            );
        });
    }

    private void setAuthenticationListener() {
        AuthenticationKt.setAuthenticationListener(
                errorContainer -> {
                    invokeChannelMethodOnUiThread(AUTHENTICATION_ERROR, errorContainer.getInfo());
                    return Unit.INSTANCE;
                },
                accessToken -> {
                    Map<String, Object> arguments = new HashMap<>();
                    arguments.put("accessToken", accessToken);
                    invokeChannelMethodOnUiThread(ACCESS_TOKEN_UPDATED, arguments);
                    return Unit.INSTANCE;
                }
        );
    }

    @SuppressWarnings("deprecation")
    private void setAllowSharingAppStoreAccount(@Nullable Boolean allowSharingAppStoreAccount, Result result) {
        if (allowSharingAppStoreAccount != null) {
            CommonKt.setAllowSharingAppStoreAccount(allowSharingAppStoreAccount);
            result.success(null);
        } else {
            result.error(
                    INVALID_ARGS_ERROR_CODE,
                    "Missing allowSharing argument",
                    null);
        }
    }

    private void getOfferings(final Result result) {
        CommonKt.getOfferings(getOnResult(result));
    }

    private void getCurrentOfferingForPlacement(String placementIdentifier, final Result result) {
        CommonKt.getCurrentOfferingForPlacement(placementIdentifier, getOnNullableResult(result));
    }

    private void syncAttributesAndOfferingsIfNeeded(final Result result) {
        CommonKt.syncAttributesAndOfferingsIfNeeded(getOnResult(result));
    }

    private void setAppstackAttributionParams(Map<String, Object> data, final Result result) {
        HashMap<String, Object> filteredData = new HashMap<>();
        if (data != null) {
            for (Map.Entry<String, Object> entry : data.entrySet()) {
                if (entry.getValue() != null) {
                    filteredData.put(entry.getKey(), entry.getValue());
                }
            }
        }
        CommonKt.setAppstackAttributionParams(filteredData, getOnResult(result));
    }

    private void getProductInfo(ArrayList<String> productIDs, String type, final Result result) {
        CommonKt.getProductInfo(productIDs, type, new OnResultList() {
            @Override
            public void onReceived(List<Map<String, ?>> map) {
                result.success(map);
            }

            @Override
            public void onError(ErrorContainer errorContainer) {
                reject(errorContainer, result);
            }
        });
    }

    private void purchaseProduct(final String productIdentifier,
            final String type,
            final String googleOldProductId,
            @Nullable final String storeReplacementMode,
            @Nullable final Boolean googleIsPersonalizedPrice,
            @Nullable final Map<String, Object> presentedOfferingContext,
            final Result result) {
        CommonKt.purchaseProduct(
                activity,
                productIdentifier,              // productIdentifier
                type,                           // type
                null,                           // googleBasePlanId
                googleOldProductId,             // googleOldProductId
                null,                           // googleReplacementModeInt
                googleIsPersonalizedPrice,      // googleIsPersonalizedPrice
                presentedOfferingContext,       // presentedOfferingContext
                getOnResult(result),            // onResult
                null,                           // addOnStoreProducts
                null,                           // addOnSubscriptionOptions
                null,                           // addOnPackages
                storeReplacementMode);          // storeReplacementModeString
    }

    private void purchasePackage(final String packageIdentifier,
            final Map<String, Object> presentedOfferingContext,
            final String googleOldProductId,
            @Nullable final String storeReplacementMode,
            @Nullable final Boolean googleIsPersonalizedPrice,
            final Result result) {
        CommonKt.purchasePackage(
                activity,
                packageIdentifier,              // packageIdentifier
                presentedOfferingContext,       // presentedOfferingContext
                googleOldProductId,             // googleOldProductId
                null,                           // googleReplacementModeInt
                googleIsPersonalizedPrice,      // googleIsPersonalizedPrice
                getOnResult(result),            // onResult
                null,                           // addOnStoreProducts
                null,                           // addOnSubscriptionOptions
                null,                           // addOnPackages
                storeReplacementMode);          // storeReplacementModeString
    }

    private void purchaseSubscriptionOption(final String productIdentifier,
            final String optionIdentifier,
            final String googleOldProductId,
            @Nullable final String storeReplacementMode,
            @Nullable final Boolean googleIsPersonalizedPrice,
            @Nullable final Map<String, Object> presentedOfferingContext,
            final Result result) {
        CommonKt.purchaseSubscriptionOption(
                activity,
                productIdentifier,              // productIdentifier
                optionIdentifier,               // optionIdentifier
                googleOldProductId,             // googleOldProductId
                null,                           // googleReplacementModeInt
                googleIsPersonalizedPrice,      // googleIsPersonalizedPrice
                presentedOfferingContext,       // presentedOfferingContext
                getOnResult(result),            // onResult
                null,                           // addOnStoreProducts
                null,                           // addOnSubscriptionOptions
                null,                           // addOnPackages
                storeReplacementMode);          // storeReplacementModeString
    }

    private void getAppUserID(final Result result) {
        result.success(CommonKt.getAppUserID());
    }

    private void getStorefront(final Result result) {
        CommonKt.getStorefront(new Function1<Map<String, ? extends Object>, Unit>() {
            @Override
            public Unit invoke(Map<String, ?> storefrontMap) {
                result.success(storefrontMap);
                return null;
            }
        });
    }

    private void restorePurchases(final Result result) {
        CommonKt.restorePurchases(getOnResult(result));
    }

    private void logOut(final Result result) {
        CommonKt.logOut(getOnResult(result));
    }

    private void logIn(String appUserID, final Result result) {
        CommonKt.logIn(appUserID, getOnResult(result));
    }

    private void logInWithIdentity(@Nullable Map<String, Object> identity, final Result result) {
        if (rejectIfNotConfigured(result)) return;
        AuthenticationKt.logInWithIdentity(identity != null ? identity : new HashMap<>(), getOnResult(result));
    }

    private void getCurrentAccessToken(final Result result) {
        if (rejectIfNotConfigured(result)) return;
        result.success(AuthenticationKt.getCurrentAccessToken());
    }

    // Fails the call instead of crashing when the SDK isn't configured yet.
    private boolean rejectIfNotConfigured(final Result result) {
        if (Purchases.isConfigured()) {
            return false;
        }
        result.error(
                String.valueOf(PurchasesErrorCode.ConfigurationError.getCode()),
                "Purchases must be configured before calling this method.",
                null);
        return true;
    }

    private void setDebugLogsEnabled(boolean enabled, final Result result) {
        String logLevel = enabled ? "DEBUG" : "INFO";
        CommonKt.setLogLevel(logLevel);
        result.success(null);
    }

    private void syncAmazonPurchase(String productID,
            String receiptID,
            String amazonUserID,
            String isoCurrencyCode,
            Double price,
            Number purchaseTime,
            final Result result) {
        if (purchaseTime == null) {
            result.error(
                    INVALID_ARGS_ERROR_CODE,
                    "Missing purchaseTime argument",
                    null);
            return;
        }
        Purchases.getSharedInstance().syncAmazonPurchase(productID, receiptID,
                amazonUserID, isoCurrencyCode, price, purchaseTime.longValue());
        result.success(null);
    }

    @SuppressWarnings("deprecation")
    private void syncObserverModeAmazonPurchase(String productID,
            String receiptID,
            String amazonUserID,
            String isoCurrencyCode,
            Double price,
            final Result result) {
        Purchases.getSharedInstance().syncAmazonPurchase(productID, receiptID,
                amazonUserID, isoCurrencyCode, price);
        result.success(null);
    }

    private void setLogLevel(String level, final Result result) {
        CommonKt.setLogLevel(level);
        result.success(null);
    }

    private void setProxyURLString(String proxyURLString, final Result result) {
        CommonKt.setProxyURLString(proxyURLString);
        result.success(null);
    }

    private void overridePreferredUILocale(@Nullable String locale, final Result result) {
        CommonKt.overridePreferredLocale(locale);
        result.success(null);
    }

    private void getCustomerInfo(final Result result) {
        CommonKt.getCustomerInfo(getOnResult(result));
    }

    private void syncPurchases(final Result result) {
        CommonKt.syncPurchases(getOnResult(result));
    }

    private void isAnonymous(final Result result) {
        result.success(CommonKt.isAnonymous());
    }

    private void isConfigured(final Result result) {
        result.success(Purchases.isConfigured());
    }

    private void checkTrialOrIntroductoryPriceEligibility(ArrayList<String> productIDs, final Result result) {
        result.success(CommonKt.checkTrialOrIntroductoryPriceEligibility(productIDs));
    }

    private void invalidateCustomerInfoCache(Result result) {
        CommonKt.invalidateCustomerInfoCache();
        result.success(null);
    }

    // ================================================================================
    // Subscriber Attributes
    // ================================================================================

    private void setAttributes(Map<String, String> map, final Result result) {
        SubscriberAttributesKt.setAttributes(map);
        result.success(null);
    }

    private void setEmail(String email, final Result result) {
        SubscriberAttributesKt.setEmail(email);
        result.success(null);
    }

    private void setPhoneNumber(String phoneNumber, final Result result) {
        SubscriberAttributesKt.setPhoneNumber(phoneNumber);
        result.success(null);
    }

    private void setDisplayName(String displayName, final Result result) {
        SubscriberAttributesKt.setDisplayName(displayName);
        result.success(null);
    }

    private void setPushToken(String pushToken, final Result result) {
        SubscriberAttributesKt.setPushToken(pushToken);
        result.success(null);
    }

    private void setAdjustID(String adjustID, final Result result) {
        SubscriberAttributesKt.setAdjustID(adjustID);
        result.success(null);
    }

    private void setAppsflyerID(String appsflyerID, final Result result) {
        SubscriberAttributesKt.setAppsflyerID(appsflyerID);
        result.success(null);
    }

    private void setFBAnonymousID(String fbAnonymousID, final Result result) {
        SubscriberAttributesKt.setFBAnonymousID(fbAnonymousID);
        result.success(null);
    }

    private void setMparticleID(String mparticleID, final Result result) {
        SubscriberAttributesKt.setMparticleID(mparticleID);
        result.success(null);
    }

    private void setCleverTapID(String cleverTapID, final Result result) {
        SubscriberAttributesKt.setCleverTapID(cleverTapID);
        result.success(null);
    }

    private void setMixpanelDistinctID(String mixpanelDistinctID, final Result result) {
        SubscriberAttributesKt.setMixpanelDistinctID(mixpanelDistinctID);
        result.success(null);
    }

    private void setFirebaseAppInstanceID(String firebaseAppInstanceId, final Result result) {
        SubscriberAttributesKt.setFirebaseAppInstanceID(firebaseAppInstanceId);
        result.success(null);
    }

    private void setTenjinAnalyticsInstallationID(
        String tenjinAnalyticsInstallationID,
        final Result result
    ) {
        SubscriberAttributesKt.setTenjinAnalyticsInstallationID(tenjinAnalyticsInstallationID);
        result.success(null);
    }

    private void setOnesignalID(String onesignalID, final Result result) {
        SubscriberAttributesKt.setOnesignalID(onesignalID);
        result.success(null);
    }

    private void setOnesignalUserID(String onesignalUserID, final Result result) {
        SubscriberAttributesKt.setOnesignalUserID(onesignalUserID);
        result.success(null);
    }

    private void setSingularDeviceID(String singularDeviceID, final Result result) {
        SubscriberAttributesKt.setSingularDeviceID(singularDeviceID);
        result.success(null);
    }

    private void setAirshipChannelID(String airshipChannelID, final Result result) {
        SubscriberAttributesKt.setAirshipChannelID(airshipChannelID);
        result.success(null);
    }

    private void setPostHogUserID(String postHogUserID, final Result result) {
        SubscriberAttributesKt.setPostHogUserID(postHogUserID);
        result.success(null);
    }

    private void setMediaSource(String mediaSource, final Result result) {
        SubscriberAttributesKt.setMediaSource(mediaSource);
        result.success(null);
    }

    private void setCampaign(String campaign, final Result result) {
        SubscriberAttributesKt.setCampaign(campaign);
        result.success(null);
    }

    private void setAdGroup(String adGroup, final Result result) {
        SubscriberAttributesKt.setAdGroup(adGroup);
        result.success(null);
    }

    private void setAd(String ad, final Result result) {
        SubscriberAttributesKt.setAd(ad);
        result.success(null);
    }

    private void setKeyword(String keyword, final Result result) {
        SubscriberAttributesKt.setKeyword(keyword);
        result.success(null);
    }

    private void setCreative(String creative, final Result result) {
        SubscriberAttributesKt.setCreative(creative);
        result.success(null);
    }

    private void collectDeviceIdentifiers(final Result result) {
        SubscriberAttributesKt.collectDeviceIdentifiers();
        result.success(null);
    }

    private void canMakePayments(List<Integer> features, final Result result) {
        CommonKt.canMakePayments(applicationContext,
                features,
                new OnResultAny<Boolean>() {
                    @Override
                    public void onReceived(Boolean received) {
                        result.success(received);
                    }

                    @Override
                    public void onError(@Nullable ErrorContainer errorContainer) {
                        reject(errorContainer, result);
                    }
                });
    }

    private void close(final Result result) {
        try {
            Purchases.getSharedInstance().close();
        } catch (UninitializedPropertyAccessException e) {
            // there's no instance so all good
        }
        result.success(null);
    }

    private void setLogHandler(final Result result) {
        CommonKt.setLogHandler(logData -> {
            invokeChannelMethodOnUiThread(LOG_HANDLER_EVENT, logData);
            return null;
        });
        result.success(null);
    }

    private void showInAppMessages(final ArrayList<Integer> messageTypes, final Result result) {
        if (messageTypes == null) {
            CommonKt.showInAppMessagesIfNeeded(activity);
        } else {
            ArrayList<InAppMessageType> messageTypesList = new ArrayList<>();
            InAppMessageType[] inAppMessageTypes = InAppMessageType.values();
            for (int i = 0; i < messageTypes.size(); i++) {
                int messageTypeInt = messageTypes.get(i);
                InAppMessageType messageType = null;
                if (messageTypeInt < inAppMessageTypes.length) {
                    messageType = inAppMessageTypes[messageTypeInt];
                }
                if (messageType != null) {
                    messageTypesList.add(messageType);
                } else {
                    Log.e(TAG, "Unsupported in-app message type: " + messageTypeInt);
                }
            }
            CommonKt.showInAppMessagesIfNeeded(activity, messageTypesList);
        }
        result.success(null);
    }

    private void isWebPurchaseRedemptionURL(String urlString, final Result result) {
        if (urlString == null) {
            result.error(
                    INVALID_ARGS_ERROR_CODE,
                    "Missing urlString argument",
                    null
            );
            return;
        }
        result.success(CommonKt.isWebPurchaseRedemptionURL(urlString));
    }

    private void redeemWebPurchase(String redemptionLink, final Result result) {
        if (redemptionLink == null) {
            result.error(
                    INVALID_ARGS_ERROR_CODE,
                    "Missing redemptionLink argument",
                    null
            );
            return;
        }
        CommonKt.redeemWebPurchase(redemptionLink, getOnResult(result));
    }

    private void getVirtualCurrencies(final Result result) {
        CommonKt.getVirtualCurrencies(getOnResult(result));
    }

    private void invalidateVirtualCurrenciesCache(final Result result) {
        CommonKt.invalidateVirtualCurrenciesCache();
        result.success(null);
    }

    private void getCachedVirtualCurrencies(final Result result) {
        result.success(CommonKt.getCachedVirtualCurrencies());
    }

    private void trackCustomPaywallImpression(Map<String, Object> arguments, final Result result) {
        CommonKt.trackCustomPaywallImpression(stringKeyedMapWithoutNullValues(arguments));
        result.success(null);
    }

    private static HashMap<String, Object> stringKeyedMapWithoutNullValues(@Nullable Map<?, ?> map) {
        HashMap<String, Object> filteredMap = new HashMap<>();
        if (map != null) {
            for (Map.Entry<?, ?> entry : map.entrySet()) {
                Object filteredValue = valueWithoutNullValues(entry.getValue());
                if (entry.getKey() instanceof String && filteredValue != null) {
                    filteredMap.put((String) entry.getKey(), filteredValue);
                }
            }
        }
        return filteredMap;
    }

    private static Object valueWithoutNullValues(@Nullable Object value) {
        if (value instanceof Map) {
            return stringKeyedMapWithoutNullValues((Map<?, ?>) value);
        }
        if (value instanceof List) {
            ArrayList<Object> filteredList = new ArrayList<>();
            for (Object item : (List<?>) value) {
                Object filteredItem = valueWithoutNullValues(item);
                if (filteredItem != null) {
                    filteredList.add(filteredItem);
                }
            }
            return filteredList;
        }
        return value;
    }

    private void trackAdDisplayed(Map<String, Object> arguments, final Result result) {
        CommonKt.trackAdDisplayed(arguments);
        result.success(null);
    }

    private void trackAdOpened(Map<String, Object> arguments, final Result result) {
        CommonKt.trackAdOpened(arguments);
        result.success(null);
    }

    private void trackAdLoaded(Map<String, Object> arguments, final Result result) {
        CommonKt.trackAdLoaded(arguments);
        result.success(null);
    }

    private void trackAdRevenue(Map<String, Object> arguments, final Result result) {
        CommonKt.trackAdRevenue(arguments);
        result.success(null);
    }

    private void trackAdFailedToLoad(Map<String, Object> arguments, final Result result) {
        CommonKt.trackAdFailedToLoad(arguments);
        result.success(null);
    }

    private void trackAdRewardEarnedUnverified(Map<String, Object> arguments, final Result result) {
        CommonKt.trackAdRewardEarnedUnverified(arguments);
        result.success(null);
    }

    private void trackRewardedAdPromptShown(Map<String, Object> arguments, final Result result) {
        CommonKt.trackRewardedAdPromptShown(arguments);
        result.success(null);
    }

    private void trackRewardedAdPromptAccepted(Map<String, Object> arguments, final Result result) {
        CommonKt.trackRewardedAdPromptAccepted(arguments);
        result.success(null);
    }

    private void getAdRewards(String adUnitId, final Result result) {
        CommonKt.getAdRewards(adUnitId, getOnNullableResult(result));
    }

    private void generateRewardVerificationToken(Map<String, Object> arguments, final Result result) {
        result.success(CommonKt.generateRewardVerificationToken((String) arguments.get("impressionId")));
    }

    private void pollRewardVerification(Map<String, Object> arguments, final Result result) {
        Object trackingMetadataArg = arguments.get("trackingMetadata");
        Map<String, Object> trackingMetadata = trackingMetadataArg instanceof Map
                ? stringKeyedMapWithoutNullValues((Map<?, ?>) trackingMetadataArg)
                : null;
        CommonKt.pollRewardVerification((String) arguments.get("clientTransactionId"), getOnResult(result), trackingMetadata);
    }

    private void runOnUiThread(Runnable runnable) {
        handler.post(runnable);
    }

    @NotNull
    private OnResult getOnResult(final Result result) {
        return new OnResult() {
            @Override
            public void onReceived(@NotNull Map<String, ?> map) {
                result.success(map);
            }

            @Override
            public void onError(@NotNull ErrorContainer errorContainer) {
                reject(errorContainer, result);
            }
        };
    }

    @NotNull
    private OnNullableResult getOnNullableResult(final Result result) {
        return new OnNullableResult() {
            @Override
            public void onReceived(@Nullable Map<String, ?> map) {
                result.success(map);
            }

            @Override
            public void onError(@NotNull ErrorContainer errorContainer) {
                reject(errorContainer, result);
            }
        };
    }

    private void reject(ErrorContainer errorContainer, Result result) {
        result.error(String.valueOf(errorContainer.getCode()), errorContainer.getMessage(), errorContainer.getInfo());
    }

    private void invokeChannelMethodOnUiThread(String method, Object argumentsMap) {
        runOnUiThread(() -> {
            if (channel != null) {
                channel.invokeMethod(method, argumentsMap);
            }
        });
    }

}
