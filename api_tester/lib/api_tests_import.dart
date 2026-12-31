// This file needs to contain all the *_api_test.dart files in the lib folder.
// I added a check on the Fastfile so it warns if it looks like a file is
// missing. This is because flutter won't compile files if they are not
// included somewhere
// ignore_for_file: unused_import
import 'package:api_tester/api_tests/generated/errors_api_test.dart';
import 'package:api_tester/api_tests/models/ad_tracking_api_test.dart';
import 'package:api_tester/api_tests/models/configured_ad_rewards_api_test.dart';
import 'package:api_tester/api_tests/models/customer_info_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/entitlement_info_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/entitlement_infos_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/identity_credential_api_test.dart';
import 'package:api_tester/api_tests/models/installments_info_api_test.dart';
import 'package:api_tester/api_tests/models/introductory_price_api_test.dart';
import 'package:api_tester/api_tests/models/offering_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/offerings_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/package_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/period_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/price_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/pricing_phase_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/promotional_offer_api_test.dart';
import 'package:api_tester/api_tests/models/purchase_params_api_test.dart';
import 'package:api_tester/api_tests/models/purchase_configuration_api_test.dart';
import 'package:api_tester/api_tests/models/purchase_result_api_test.dart';
import 'package:api_tester/api_tests/models/purchases_error_api_test.dart';
import 'package:api_tester/api_tests/models/reward_verification_api_test.dart';
import 'package:api_tester/api_tests/models/store_api_test.dart';
import 'package:api_tester/api_tests/models/store_product_change_api_test.dart';
import 'package:api_tester/api_tests/models/store_product_discount_api_test.dart';
import 'package:api_tester/api_tests/models/store_product_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/store_transaction_api_test.dart';
import 'package:api_tester/api_tests/models/storefront_api_test.dart';
import 'package:api_tester/api_tests/models/subscription_info_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/subscription_option_wrapper_api_test.dart';
import 'package:api_tester/api_tests/models/virtual_currencies_api_test.dart';
import 'package:api_tester/api_tests/models/virtual_currency_api_test.dart';
import 'package:api_tester/api_tests/models/web_billing_product_change_api_test.dart';
import 'package:api_tester/api_tests/models/web_purchase_redemption_api_test.dart';
import 'package:api_tester/api_tests/models/web_purchase_redemption_result_api_test.dart';
import 'package:api_tester/api_tests/purchases_admob_flutter_api_test.dart';
import 'package:api_tester/api_tests/purchases_flutter_api_test.dart';
import 'package:api_tester/api_tests/purchases_store_galaxy_flutter_api_test.dart';
import 'package:api_tester/api_tests/purchases_ui_flutter_api_test.dart';
