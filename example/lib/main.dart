import 'package:flutter/material.dart';
import 'package:flutter_ble_door_sdk/ble_door_sdk.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: BLEExampleScreen(),
    );
  }
}

class BLEExampleScreen extends StatefulWidget {
  const BLEExampleScreen({super.key});

  @override
  State<BLEExampleScreen> createState() => _BLEExampleScreenState();
}

class _BLEExampleScreenState extends State<BLEExampleScreen> {
  late final BLEDoorSDK _sdk;
  String _status = 'idle';
  String _message = '';

  @override
  void initState() {
    super.initState();
    _sdk = BLEDoorSDK(
      config: const BLESDKConfig(enableLogging: true, scanTimeout: 15000),
    );
    _sdk.setCallbacks(
      AccessCallbacks(
        onStatusChange: (status) {
          setState(() => _status = status.name);
        },
        onError: (error) {
          setState(() => _message = error.message);
        },
        onSuccess: (result) {
          setState(() => _message = 'Door opened: ${result.doorId}');
        },
      ),
    );
  }

  @override
  void dispose() {
    _sdk.destroy();
    super.dispose();
  }

  Future<void> _openDoor() async {
    final result = await _sdk.accessDoor(
      const DoorConfig(
        id: 'door-123',
        name: 'Front Door',
        bleName: 'Exact-Advertised-Name',
        bleSecret: 'secret-from-pairing',
      ),
    );
    if (!result.success) {
      setState(() => _message = result.error ?? 'Unknown error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BLE Door SDK Example')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: $_status'),
            const SizedBox(height: 8),
            Text(_message),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _openDoor,
              child: const Text('Open Door'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _sdk.cancelCurrentOperation,
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
