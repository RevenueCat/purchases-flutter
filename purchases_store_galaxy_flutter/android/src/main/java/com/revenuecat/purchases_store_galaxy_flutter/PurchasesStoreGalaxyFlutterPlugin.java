package com.revenuecat.purchases_store_galaxy_flutter;

import androidx.annotation.NonNull;

import io.flutter.embedding.engine.plugins.FlutterPlugin;

/**
 * Brings in the native Galaxy Store dependency. purchases_flutter only configures the Galaxy Store when this
 * class is present, so don't rename or move it without updating PurchasesFlutterPlugin.
 */
public class PurchasesStoreGalaxyFlutterPlugin implements FlutterPlugin {
    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
    }
}
