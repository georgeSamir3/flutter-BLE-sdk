# Flutter BLE Door SDK

Flutter SDK for BLE door access with core-flow parity to the React Native SDK in `../ble-sdk`.

## What this SDK does

1. Waits for Bluetooth readiness.
2. Scans for a device whose advertised name matches `DoorConfig.bleName`.
3. Connects, discovers service/characteristics, authenticates with HMAC-SHA256, and sends the door-open command.
4. Emits status and final callbacks.

This package is implemented in a separate folder and does not modify the React Native SDK.

## Install

In your Flutter app:

```yaml
dependencies:
  flutter_ble_door_sdk:
    path: ../flutter-ble-sdk
```

Then:

```bash
flutter pub get
```

## Basic usage

```dart
final sdk = BLEDoorSDK(
  config: const BLESDKConfig(
    enableLogging: true,
    scanTimeout: 15000,
  ),
);

sdk.setCallbacks(
  AccessCallbacks(
    onStatusChange: (status) => debugPrint('Status: $status'),
    onBluetoothStateChange: (state) => debugPrint('BT: $state'),
    onSuccess: (result) => debugPrint('Opened: ${result.doorId}'),
    onError: (error) => debugPrint('Failed: ${error.message}'),
  ),
);

final result = await sdk.accessDoor(
  const DoorConfig(
    id: 'door-server-id',
    name: 'Front door',
    bleName: 'Exact-Advertised-Name',
    bleSecret: 'secret-from-pairing',
  ),
);

await sdk.destroy();
```

## API parity (RN -> Flutter)

- `new BLEDoorSDK(config)` -> `BLEDoorSDK(config: ...)`
- `setCallbacks(callbacks)` -> `setCallbacks(callbacks)`
- `accessDoor(doorConfig)` -> `Future<AccessResult> accessDoor(doorConfig)`
- `cancelCurrentOperation()` -> `Future<void> cancelCurrentOperation()`
- `destroy()` -> `Future<void> destroy()`

Status progression:
- `initializing -> scanning -> connecting -> authenticating -> openingDoor -> success|error|cancelled`

## Platform notes

- iOS and Android BLE permissions are still required in the host app.
- Test on physical devices for real BLE behavior.

## Known intentional differences

- Internal BLE implementation uses `flutter_reactive_ble` and raw bytes for read/write.
- Failure cleanup is stricter than RN baseline: disconnect is attempted on all error paths.
# flutter-BLE-sdk
