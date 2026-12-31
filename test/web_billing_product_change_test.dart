import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

void main() {
  test('keeps the fields a web product change can use', () {
    const info = WebBillingProductChangeInfo(
      subscriptionId: ' sub_monthly ',
      productIdentifier: 'premium_monthly',
      subscriberToken: 'subscriber-token',
    );

    expect(info.toChannelMap(), {
      'subscriptionId': 'sub_monthly',
      'productIdentifier': 'premium_monthly',
      'subscriberToken': 'subscriber-token',
    });
  });

  test('drops blank product change fields', () {
    const info = WebBillingProductChangeInfo(
      subscriptionId: ' ',
      productIdentifier: '',
    );

    expect(info.toChannelMap(), isEmpty);
  });
}
