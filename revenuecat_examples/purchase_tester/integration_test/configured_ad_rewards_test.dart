import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('configured rewards are unavailable before SDK setup', (_) async {
    expect(await Purchases.isConfigured, isFalse);
    expect(await Purchases.getAdRewards('before-setup'), isNull);
    expect(await Purchases.isConfigured, isFalse);
  });
}
