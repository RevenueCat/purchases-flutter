import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter_example/src/configured_ad_rewards_testing_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('purchases_flutter');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final adUnitIds = <String>[];
  late Future<Map<String, dynamic>?> Function(String) lookup;

  setUp(() {
    adUnitIds.clear();
    lookup = (_) async => null;
    messenger.setMockMethodCallHandler(channel, (call) {
      expect(call.method, 'getAdRewards');
      final id = (call.arguments as Map)['adUnitId'] as String;
      adUnitIds.add(id);
      return lookup(id);
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  Future<void> openScreen(WidgetTester tester, {String adUnitId = 'unit-1'}) =>
      tester.pumpWidget(
        MaterialApp(
          home: ConfiguredAdRewardsTestingScreen(adUnitId: adUnitId),
        ),
      );

  Future<void> fetchRewards(WidgetTester tester) async {
    await tester.tap(find.text('Get configured rewards'));
    await tester.pumpAndSettle();
  }

  testWidgets('preserves the ID and displays all reward types in order',
      (tester) async {
    lookup = (_) async => {
          'reward': {'type': 'virtual_currency', 'code': 'coins', 'amount': 10},
          'moreRewards': [
            {
              'type': 'entitlement',
              'identifier': 'premium',
              'durationSeconds': 1.125,
            },
            {'type': 'future_reward'},
          ],
        };
    await openScreen(tester, adUnitId: ' Unit-A ');
    expect(find.byType(TextField), findsNothing);
    await fetchRewards(tester);

    expect(adUnitIds, [' Unit-A ']);
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      'Primary reward: Virtual currency: 10 coins\n'
      'Additional reward 1: Entitlement: "premium" for 1.125 seconds\n'
      'Additional reward 2: Unsupported reward type',
    );
  });

  testWidgets('distinguishes unavailable from no reward and allows refresh',
      (tester) async {
    await openScreen(tester);
    await fetchRewards(tester);
    expect(
        find.text('Configuration unavailable or malformed.'), findsOneWidget);

    lookup = (_) async => {'reward': null, 'moreRewards': []};
    await fetchRewards(tester);

    expect(adUnitIds, ['unit-1', 'unit-1']);
    expect(find.text('Configuration unavailable or malformed.'), findsNothing);
    expect(
      find.text(
          'Configuration resolved: no reward configured for this ad unit.'),
      findsOneWidget,
    );
  });

  testWidgets('displays errors and lets the user retry', (tester) async {
    lookup = (_) async => throw PlatformException(
          code: 'network',
          message: 'Please retry',
        );
    await openScreen(tester);
    await fetchRewards(tester);

    expect(find.textContaining('Lookup failed:'), findsOneWidget);
    expect(find.textContaining('Please retry'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNotNull);

    lookup = (_) async => {'reward': null, 'moreRewards': []};
    await fetchRewards(tester);
    expect(find.textContaining('Lookup failed:'), findsNothing);
    expect(find.textContaining('Configuration resolved:'), findsOneWidget);
  });

  testWidgets('disables the lookup until an ad unit is configured',
      (tester) async {
    await openScreen(tester, adUnitId: '');

    expect(find.textContaining('Set RC_TEST_AD_UNIT_ID'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull);
    expect(adUnitIds, isEmpty);
  });

  testWidgets(
      'disables controls while loading and ignores replies after leaving',
      (tester) async {
    final pending = Completer<Map<String, dynamic>?>();
    lookup = (_) => pending.future;
    await openScreen(tester);
    await tester.tap(find.text('Get configured rewards'));
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull);

    await tester.pumpWidget(const SizedBox());
    pending.complete(null);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
