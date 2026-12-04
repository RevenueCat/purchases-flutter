import 'dart:async';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_flutter_example/src/paywall_footer_screen.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import 'cats.dart';
import 'checkpoints_screen.dart';
import 'configured_ad_rewards_testing_screen.dart';
import 'constant.dart';
import 'custom_variables_editor.dart';
import 'customer_center_view_screen.dart';
import 'initial.dart';
import 'paywall.dart';
import 'product_change_testing_screen.dart';
import 'custom_paywall_impression_testing_screen.dart';
import 'winback_testing_screen.dart';
import 'virtual_currency_testing_screen.dart';

class UpsellScreen extends StatefulWidget {
  const UpsellScreen({Key? key}) : super(key: key);

  @override
  State<UpsellScreen> createState() => _UpsellScreenState();
}

class _UpsellScreenState extends State<UpsellScreen> {
  String? _appUserId;
  Offerings? _offerings;
  CustomerInfo? _customerInfo;
  Map<String, dynamic> _customVariables = {};

  Map<String, CustomVariableValue>? _getCustomVariablesForPaywall() {
    if (_customVariables.isEmpty) return null;
    return _customVariables.map(
      (key, value) =>
          MapEntry(key, CustomVariableValue.string(value.toString())),
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    Offerings? offerings;
    try {
      offerings = await Purchases.getOfferings();
    } on PlatformException catch (e) {
      print("Error getting offerings: $e");
    }

    try {
      _customerInfo = await Purchases.getCustomerInfo();
    } on PlatformException catch (e) {
      print("Error getting customer info: $e");
    }

    try {
      _appUserId = await Purchases.appUserID;
    } on PlatformException catch (e) {
      print("Error getting app user id: $e");
    }

    Storefront? storefront;
    try {
      storefront = await Purchases.storefront;
      print("Current storefront: ${storefront?.countryCode}");
    } on PlatformException catch (e) {
      print("Error getting storefront: $e");
    }

    if (!mounted) return;

    setState(() {
      _offerings = offerings;
    });
  }

  Future<PaywallPresentationConfiguration?> _choosePresentationConfiguration(
      BuildContext context) {
    return showCupertinoModalPopup<PaywallPresentationConfiguration>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Presentation Style'),
        message: const Text('How should the paywall be presented on iOS?'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(
              context,
              const PaywallPresentationConfiguration(
                ios: IOSPaywallPresentationStyle.sheet,
              ),
            ),
            child: const Text('Sheet (default)'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(
              context,
              const PaywallPresentationConfiguration(
                ios: IOSPaywallPresentationStyle.fullScreen,
              ),
            ),
            child: const Text('Full Screen'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          isDestructiveAction: false,
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  void _openCustomVariablesEditor() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomVariablesEditor(
          variables: _customVariables,
          onVariablesChanged: (variables) {
            setState(() {
              _customVariables = variables;
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upsell Screen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.card_giftcard),
            tooltip: 'Configured Ad Rewards',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ConfiguredAdRewardsTestingScreen(),
              ),
            ),
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.code),
                onPressed: _openCustomVariablesEditor,
                tooltip: 'Custom Variables',
              ),
              if (_customVariables.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${_customVariables.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _offerings == null
          ? const Center(child: CircularProgressIndicator())
          : _buildUpsell(context),
    );
  }

  Widget _buildUpsell(BuildContext context) {
    final currentOfferingId = _offerings?.current?.identifier;
    // Sort offerings by identifier (key) for stable ordering, case-insensitive
    // Put current/default offering first
    final sortedOfferings = _offerings!.all.entries.toList()
      ..sort((a, b) {
        // Current offering always comes first
        if (a.key == currentOfferingId) return -1;
        if (b.key == currentOfferingId) return 1;
        // Otherwise sort alphabetically
        return a.key.toLowerCase().compareTo(b.key.toLowerCase());
      });

    return ListView(children: [
      if (_customerInfo != null)
        ListTile(
          title: const Text('Active Entitlements'),
          trailing: Text('${_customerInfo!.entitlements.active.keys}'),
        ),
      if (_appUserId != null)
        ListTile(
          title: const Text('App User ID'),
          trailing: Text(_appUserId!),
        ),
      const Divider(),
      ...sortedOfferings
          .map((entry) => ExpansionTile(
                title: Text("Offering ID: ${entry.key} "
                        "${entry.key == currentOfferingId ? '(Current)' : ''}"
                    .trim()),
                children: _buildOffering(context, entry.value),
              ))
          .toList(),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(children: [
                  const Text("Purchase Methods"),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CustomPaywallImpressionTestingScreen(),
                        ),
                      );
                    },
                    child: const Text("Custom Paywall Impression Testing"),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CheckpointsScreen(),
                        ),
                      );
                    },
                    child: const Text("Checkpoints"),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      final offerings =
                          await Purchases.syncAttributesAndOfferingsIfNeeded();
                      setState(() {
                        _offerings = offerings;
                      });
                    },
                    child: const Text('Sync Attributes and Offerings'),
                  ),
                  ShowPromptButton(
                    title: "Set Appstack Attribution Params",
                    hintText: "appstack_id=test_id,appstack_campaign=test",
                    onTextSubmitted: (text) async {
                      try {
                        final data = <String, String>{};
                        if (text.isNotEmpty) {
                          for (final pair in text.split(',')) {
                            final parts = pair.split('=');
                            if (parts.length == 2) {
                              data[parts[0].trim()] = parts[1].trim();
                            }
                          }
                        }
                        final offerings =
                            await Purchases.setAppstackAttributionParams(data);
                        setState(() {
                          _offerings = offerings;
                        });
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Success! ${offerings.all.length} offerings'),
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      }
                    },
                  ),
                ]))),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(children: [
                  const Text("Product Change Testing"),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const ProductChangeTestingScreen(),
                          ));
                    },
                    child: const Text("Go to Product Change Testing Screen"),
                  ),
                ]))),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(children: [
                  const Text("Win-Back Offer Testing"),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const WinbackTestingScreen(),
                          ));
                    },
                    child: const Text("Go to Win-Back Offer Testing Screen"),
                  ),
                ]))),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(children: [
                  const Text("Virtual Currency Testing"),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const VirtualCurrencyTestingScreen(),
                          ));
                    },
                    child: const Text("Go to Virtual Currency Testing Screen"),
                  ),
                ]))),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(children: [
                  const Text("Customer Center"),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CustomerCenterViewModalScreen(),
                        ),
                      );
                    },
                    child: const Text(
                        "CustomerCenterViewModalScreen (Close Button)"),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      await RevenueCatUI.presentCustomerCenter(
                        onRestoreStarted: () => debugPrint(
                            '[CustomerCenter Modal] Restore started'),
                        onRestoreCompleted: (customerInfo) => debugPrint(
                            '[CustomerCenter Modal] Restore completed: ${customerInfo.originalAppUserId}'),
                        onRestoreFailed: (error) => debugPrint(
                            '[CustomerCenter Modal] Restore failed: ${error.message}'),
                        onShowingManageSubscriptions: () => debugPrint(
                            '[CustomerCenter Modal] Showing manage subscriptions'),
                        onRefundRequestStarted: (productId) => debugPrint(
                            '[CustomerCenter Modal] Refund request started for product: $productId'),
                        onRefundRequestCompleted: (productId, status) => debugPrint(
                            '[CustomerCenter Modal] Refund request completed for product $productId with status $status'),
                        onFeedbackSurveyCompleted: (optionId) => debugPrint(
                            '[CustomerCenter Modal] Feedback survey completed with option: $optionId'),
                        onManagementOptionSelected: (optionId, url) => debugPrint(
                            '[CustomerCenter Modal] Management option selected: $optionId (url: ${url ?? 'none'})'),
                        onCustomActionSelected:
                            (actionId, purchaseIdentifier) => debugPrint(
                                '[CustomerCenter Modal] Custom action selected: $actionId (purchase: ${purchaseIdentifier ?? 'none'})'),
                      );
                    },
                    child: const Text("Present Customer Center"),
                  ),
                ]))),
      ),
    ]);
  }

  List<Widget> _buildOffering(BuildContext context, Offering offering) {
    if (offering.availablePackages.isEmpty) {
      return [const Center(child: Text('No packages available'))];
    }

    List<Widget> packageCards = offering.availablePackages.map((package) {
      List<Widget> buttons = [
        _PurchaseButton(package: package),
        _PurchaseStoreProductButton(storeProduct: package.storeProduct),
      ];

      final installmentsInfo = package.storeProduct.installmentsInfo;
      if (installmentsInfo != null) {
        buttons.add(
            _ShowInstallmentsInfoButton(installmentsInfo: installmentsInfo));
      }

      if (package.storeProduct.subscriptionOptions != null) {
        buttons.addAll(package.storeProduct.subscriptionOptions!.map((option) {
          return _PurchaseSubscriptionOptionButton(option: option);
        }).toList());
      }

      return Card(
        margin: const EdgeInsets.all(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Text("Product ID: ${package.storeProduct.identifier}"),
              ...buttons
            ],
          ),
        ),
      );
    }).toList();

    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(children: [
                  const Text("Paywalls"),
                  ElevatedButton(
                    onPressed: () async {
                      final config = await _choosePresentationConfiguration(context);
                      if (config == null) return;
                      final paywallResult = await RevenueCatUI.presentPaywall(
                        offering: offering,
                        customVariables: _getCustomVariablesForPaywall(),
                        presentationConfiguration: config,
                      );
                      log('Paywall result: $paywallResult');
                    },
                    child: const Text('Present paywall'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final config = await _choosePresentationConfiguration(context);
                      if (config == null) return;
                      final paywallResult =
                          await RevenueCatUI.presentPaywallIfNeeded(
                        entitlementKey,
                        offering: offering,
                        customVariables: _getCustomVariablesForPaywall(),
                        presentationConfiguration: config,
                      );
                      log('Paywall result: $paywallResult');
                    },
                    child: const Text(
                        'Present paywall if needed ("$entitlementKey")'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => PaywallScreen(
                                  offering: offering,
                                  customVariables:
                                      _getCustomVariablesForPaywall(),
                                )),
                      );
                    },
                    child: const Text('Show paywall view'),
                  ),
                  ElevatedButton(
                    onPressed: purchasesAreCompletedByMyApp
                        ? () async {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => PaywallScreen(
                                        offering: offering,
                                        customVariables:
                                            _getCustomVariablesForPaywall(),
                                        purchaseLogic: SamplePurchaseLogic(),
                                      )),
                            );
                          }
                        : null,
                    child: Text(
                      purchasesAreCompletedByMyApp
                          ? 'Show paywall view with custom PurchaseLogic'
                          : 'Show paywall view with custom PurchaseLogic\n'
                              '(Enable purchasesAreCompletedByMyApp)',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => PaywallFooterScreen(
                                  offering: offering,
                                )),
                      );
                    },
                    child: const Text('Show paywall footer view'),
                  ),
                  ShowPromptButton(
                    title: "Present paywall by placement",
                    onTextSubmitted: (placement) async {
                      final offering =
                          await Purchases.getCurrentOfferingForPlacement(
                              placement);
                      if (offering != null) {
                        final paywallResult = await RevenueCatUI.presentPaywall(
                          offering: offering,
                          customVariables: _getCustomVariablesForPaywall(),
                        );
                        log('Paywall result: $paywallResult');
                      } else {
                        log('No offering to show');
                      }
                    },
                  ),
                ]))),
      ),
      ...packageCards,
    ];
  }
}

class _PurchaseButton extends StatelessWidget {
  final Package package;

  // ignore: public_member_api_docs
  const _PurchaseButton({Key? key, required this.package}) : super(key: key);

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.all(8.0),
        child: ListTile(
          title: const Text('Buy Package'),
          subtitle: Text(package.storeProduct.priceString),
          trailing: IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () => _purchasePackage(context, package),
          ),
        ),
      );

  Future<void> _purchasePackage(BuildContext context, Package package) async {
    try {
      final purchaseParams = PurchaseParams.package(package);
      final purchaseResult = await Purchases.purchase(purchaseParams);
      final isPro = purchaseResult.customerInfo.entitlements.active
          .containsKey(entitlementKey);
      print("StoreTransaction: ${purchaseResult.storeTransaction}");
      if (isPro) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const CatsScreen()),
        );
      }
    } on PlatformException catch (e) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        print('User cancelled');
      } else if (errorCode == PurchasesErrorCode.purchaseNotAllowedError) {
        print('User not allowed to purchase');
      } else if (errorCode == PurchasesErrorCode.paymentPendingError) {
        print('Payment is pending');
      }
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const InitialScreen()),
    );
  }
}

class _PurchaseStoreProductButton extends StatelessWidget {
  final StoreProduct storeProduct;

  // ignore: public_member_api_docs
  const _PurchaseStoreProductButton({Key? key, required this.storeProduct})
      : super(key: key);

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.all(8.0),
        child: ListTile(
          title: Text('Buy StoreProduct (${storeProduct.productCategory})'),
          subtitle: Text(
              '${storeProduct.priceString} for ${storeProduct.subscriptionPeriod ?? storeProduct.title}'),
          trailing: IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () => _purchaseStoreProduct(context, storeProduct),
          ),
        ),
      );

  Future<void> _purchaseStoreProduct(
      BuildContext context, StoreProduct storeProduct) async {
    try {
      final purchaseResult = await Purchases.purchaseStoreProduct(storeProduct);
      final isPro = purchaseResult.customerInfo.entitlements.active
          .containsKey(entitlementKey);
      if (isPro) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const CatsScreen()),
        );
      }
    } on PlatformException catch (e) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        print('User cancelled');
      } else if (errorCode == PurchasesErrorCode.purchaseNotAllowedError) {
        print('User not allowed to purchase');
      } else if (errorCode == PurchasesErrorCode.paymentPendingError) {
        print('Payment is pending');
      }
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const InitialScreen()),
    );
  }
}

class _PurchaseSubscriptionOptionButton extends StatelessWidget {
  final SubscriptionOption option;

  // ignore: public_member_api_docs
  const _PurchaseSubscriptionOptionButton({Key? key, required this.option})
      : super(key: key);

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.all(8.0),
        child: ListTile(
          title: Text('Buy Option: ${option.id}'),
          subtitle: Text('Phases:\n${option.pricingPhases.map((e) {
            return '- ${e.price.formatted} for ${e.billingPeriod?.iso8601}';
          }).join('\n')}'),
          trailing: IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () async {
              try {
                final purchaseResult =
                    await Purchases.purchaseSubscriptionOption(option);
                final isPro = purchaseResult.customerInfo.entitlements.active
                    .containsKey(entitlementKey);
                if (isPro) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const CatsScreen()),
                  );
                }
              } on PlatformException catch (e) {
                final errorCode = PurchasesErrorHelper.getErrorCode(e);
                if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
                  print('User cancelled');
                } else if (errorCode ==
                    PurchasesErrorCode.purchaseNotAllowedError) {
                  print('User not allowed to purchase');
                } else if (errorCode ==
                    PurchasesErrorCode.paymentPendingError) {
                  print('Payment is pending');
                }
              }
            },
          ),
        ),
      );
}

class _ShowInstallmentsInfoButton extends StatelessWidget {
  final InstallmentsInfo installmentsInfo;

  // ignore: public_member_api_docs
  const _ShowInstallmentsInfoButton({Key? key, required this.installmentsInfo})
      : super(key: key);

  @override
  Widget build(BuildContext context) => ElevatedButton(
        onPressed: () => _showInstallmentsInfo(context),
        child: const Text('Show InstallmentsInfo'),
      );

  void _showInstallmentsInfo(BuildContext context) {
    final fields = <String, Object?>{
      'commitmentPaymentsCount': installmentsInfo.commitmentPaymentsCount,
      'renewalCommitmentPaymentsCount':
          installmentsInfo.renewalCommitmentPaymentsCount,
      'commitmentInstallmentPeriod':
          installmentsInfo.commitmentInstallmentPeriod,
      'installmentBillingPrice': installmentsInfo.installmentBillingPrice,
      'installmentBillingPriceString':
          installmentsInfo.installmentBillingPriceString,
      'commitmentTotalPeriod': installmentsInfo.commitmentTotalPeriod,
      'commitmentTotalPrice': installmentsInfo.commitmentTotalPrice,
      'commitmentTotalPriceString': installmentsInfo.commitmentTotalPriceString,
      'billingPlanType': installmentsInfo.billingPlanType?.name,
    };

    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('InstallmentsInfo')),
            const Divider(),
            ...fields.entries.map((entry) => ListTile(
                  title: Text(entry.key),
                  trailing: Text('${entry.value}'),
                )),
          ],
        ),
      ),
    );
  }
}

class ShowPromptButton extends StatefulWidget {
  final String title;
  final Function(String) onTextSubmitted;
  final String hintText;

  const ShowPromptButton(
      {Key? key,
      required this.title,
      required this.onTextSubmitted,
      this.hintText = 'Text here'})
      : super(key: key);

  @override
  _ShowPromptButtonState createState() => _ShowPromptButtonState();
}

class _ShowPromptButtonState extends State<ShowPromptButton> {
  final TextEditingController _textFieldController = TextEditingController();

  void _showPrompt() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(widget.title),
          content: TextField(
            controller: _textFieldController,
            decoration: InputDecoration(hintText: widget.hintText),
          ),
          actions: <Widget>[
            ElevatedButton(
              child: const Text('CANCEL'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: const Text('OK'),
              onPressed: () {
                // Call the callback function with the text value
                widget.onTextSubmitted(_textFieldController.text);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: _showPrompt,
      child: Text(widget.title),
    );
  }

  @override
  void dispose() {
    _textFieldController.dispose();
    super.dispose();
  }
}
