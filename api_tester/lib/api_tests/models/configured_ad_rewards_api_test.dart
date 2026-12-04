import 'package:purchases_flutter/purchases_flutter.dart';

// ignore_for_file: unused_element
// ignore_for_file: unused_local_variable
class _ConfiguredAdRewardsApiTest {
  void _checkConstants() {
    ConfiguredAdRewards noReward = ConfiguredAdRewards.noConfiguredReward;
  }

  void _checkProperties(ConfiguredAdRewards rewards) {
    AdRewardConfiguration? reward = rewards.reward;
    List<AdRewardConfiguration> additional = rewards.moreRewards;
    if (reward is VirtualCurrencyRewardConfiguration) {
      String code = reward.code;
      int amount = reward.amount;
    } else if (reward is EntitlementRewardConfiguration) {
      String identifier = reward.identifier;
      Duration duration = reward.duration;
    } else if (reward is UnsupportedAdRewardConfiguration) {
      AdRewardConfiguration unsupported = reward;
    }
  }
}
