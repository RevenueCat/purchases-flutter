import 'package:flutter/material.dart';
import 'package:purchases_store_galaxy_flutter/purchases_store_galaxy_flutter.dart';

/// Shown before the SDK is configured for the Galaxy Store, so the billing
/// mode is always chosen explicitly. Defaults to [GalaxyBillingMode.test].
class GalaxyBillingModeScreen extends StatefulWidget {
  const GalaxyBillingModeScreen({Key? key, required this.onSelected})
      : super(key: key);

  final Future<void> Function(GalaxyBillingMode) onSelected;

  @override
  State<GalaxyBillingModeScreen> createState() =>
      _GalaxyBillingModeScreenState();
}

class _GalaxyBillingModeScreenState extends State<GalaxyBillingModeScreen> {
  GalaxyBillingMode _billingMode = GalaxyBillingMode.test;
  bool _configuring = false;

  Future<void> _configure() async {
    setState(() => _configuring = true);
    await widget.onSelected(_billingMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RevenueCat Sample',
      home: Scaffold(
        appBar: AppBar(title: const Text('Galaxy Store billing mode')),
        body: Column(
          children: [
            RadioGroup<GalaxyBillingMode>(
              groupValue: _billingMode,
              onChanged: (mode) {
                if (mode != null && !_configuring) {
                  setState(() => _billingMode = mode);
                }
              },
              child: Column(
                children: [
                  for (final mode in GalaxyBillingMode.values)
                    RadioListTile<GalaxyBillingMode>(
                      value: mode,
                      title: Text(mode.value),
                    ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _configuring ? null : _configure,
              child: const Text('Configure'),
            ),
          ],
        ),
      ),
    );
  }
}
