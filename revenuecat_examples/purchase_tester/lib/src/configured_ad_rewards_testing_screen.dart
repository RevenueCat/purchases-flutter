import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class ConfiguredAdRewardsTestingScreen extends StatefulWidget {
  const ConfiguredAdRewardsTestingScreen({
    super.key,
    this.adUnitId = const String.fromEnvironment('RC_TEST_AD_UNIT_ID'),
  });

  final String adUnitId;

  @override
  State<ConfiguredAdRewardsTestingScreen> createState() =>
      _ConfiguredAdRewardsTestingScreenState();
}

class _ConfiguredAdRewardsTestingScreenState
    extends State<ConfiguredAdRewardsTestingScreen> {
  bool _loading = false;
  String? _output;

  Future<void> _fetchRewards() async {
    setState(() {
      _loading = true;
      _output = null;
    });

    String output;
    try {
      final rewards = await Purchases.getAdRewards(widget.adUnitId);
      output = _describeRewards(rewards);
    } catch (error) {
      output = 'Lookup failed: $error';
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      _output = output;
    });
  }

  String _describeRewards(ConfiguredAdRewards? rewards) {
    if (rewards == null) {
      return 'Configuration unavailable or malformed.';
    }
    final primary = rewards.reward;
    if (primary == null) {
      return 'Configuration resolved: no reward configured for this ad unit.';
    }
    return [
      'Primary reward: ${_describeReward(primary)}',
      for (var i = 0; i < rewards.moreRewards.length; i++)
        'Additional reward ${i + 1}: ${_describeReward(rewards.moreRewards[i])}',
    ].join('\n');
  }

  String _describeReward(AdRewardConfiguration reward) {
    if (reward is VirtualCurrencyRewardConfiguration) {
      return 'Virtual currency: ${reward.amount} ${reward.code}';
    }
    if (reward is EntitlementRewardConfiguration) {
      final seconds =
          reward.duration.inMicroseconds / Duration.microsecondsPerSecond;
      return 'Entitlement: "${reward.identifier}" for $seconds seconds';
    }
    return 'Unsupported reward type';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Configured Ad Rewards')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Inspect configured rewards before showing an ad. '
              'Reward verification determines what is actually granted.',
            ),
            const SizedBox(height: 16),
            if (widget.adUnitId.isEmpty)
              const Text(
                'Set RC_TEST_AD_UNIT_ID in your local build configuration '
                'to enable this test.',
              ),
            ElevatedButton(
              onPressed:
                  _loading || widget.adUnitId.isEmpty ? null : _fetchRewards,
              child: const Text('Get configured rewards'),
            ),
            if (_loading) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
            ],
            if (_output != null) ...[
              const SizedBox(height: 16),
              SelectableText(_output!),
            ],
          ],
        ),
      );
}
