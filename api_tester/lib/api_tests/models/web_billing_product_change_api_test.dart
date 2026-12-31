import 'package:purchases_flutter/object_wrappers.dart';

// ignore_for_file: unused_element
// ignore_for_file: unused_local_variable

class _WebBillingProductChangeInfoApiTest {
  void _checkConstructor(
    String? subscriptionId,
    String? productIdentifier,
    String? subscriberToken,
  ) {
    WebBillingProductChangeInfo info = const WebBillingProductChangeInfo();
    info = WebBillingProductChangeInfo(
      subscriptionId: subscriptionId,
      productIdentifier: productIdentifier,
      subscriberToken: subscriberToken,
    );
  }

  void _checkProperties(WebBillingProductChangeInfo info) {
    String? subscriptionId = info.subscriptionId;
    String? productIdentifier = info.productIdentifier;
    String? subscriberToken = info.subscriberToken;
    Map<String, String> channelMap = info.toChannelMap();
  }
}
