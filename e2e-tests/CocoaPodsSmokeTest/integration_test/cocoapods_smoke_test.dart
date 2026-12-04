import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Git-sourced CocoaPods report setup errors and call the native bridge',
      (WidgetTester tester) async {
    await expectLater(
      Purchases.getAdRewards('rewarded-ad-unit'),
      throwsA(
        isA<PlatformException>().having(
          PurchasesErrorHelper.getErrorCode,
          'error code',
          PurchasesErrorCode.configurationError,
        ),
      ),
    );

    const appUserID = 'git-cocoapods-smoke-test';
    final configuration = PurchasesConfiguration('appl_cocoapods_smoke_test')
      ..appUserID = appUserID;

    await Purchases.configure(configuration);

    expect(await Purchases.appUserID, appUserID);
    expect(await Purchases.isAnonymous, isFalse);
    expect(await Purchases.getAdRewards(''), isNull);
  });
}
