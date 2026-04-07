import 'package:flutter_ble_door_sdk/ble_door_sdk.dart';
import 'package:flutter_ble_door_sdk/src/services/ble/ble_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes/fake_ble_adapter.dart';

void main() {
  test('accessDoor returns success and sends success status', () async {
    final fake = FakeBLEAdapter();
    final sdk = BLEDoorSDK(bleAdapter: fake);
    final statuses = <AccessStatus>[];
    sdk.setCallbacks(
      AccessCallbacks(
        onStatusChange: statuses.add,
      ),
    );

    Future<void>.microtask(() {
      fake.scanController.add(
        const BLEScanResult(id: 'device-1', name: 'FrontDoor', localName: 'FrontDoor'),
      );
    });

    final result = await sdk.accessDoor(
      const DoorConfig(
        id: 'door-1',
        name: 'Front Door',
        bleName: 'FrontDoor',
        bleSecret: 'secret-from-pairing',
      ),
    );

    expect(result.success, isTrue);
    expect(statuses, contains(AccessStatus.success));
    await sdk.destroy();
  });

  test('accessDoor failure returns failed result and cleanup disconnects', () async {
    final fake = FakeBLEAdapter()..shouldFailReadChallenge = true;
    final sdk = BLEDoorSDK(bleAdapter: fake);

    Future<void>.microtask(() {
      fake.scanController.add(
        const BLEScanResult(id: 'device-1', name: 'FrontDoor', localName: 'FrontDoor'),
      );
    });

    final result = await sdk.accessDoor(
      const DoorConfig(
        id: 'door-1',
        name: 'Front Door',
        bleName: 'FrontDoor',
        bleSecret: 'secret-from-pairing',
      ),
    );

    expect(result.success, isFalse);
    expect(fake.disconnected, isTrue);
    await sdk.destroy();
  });

  test('cancelCurrentOperation stops scan and reports cancelled', () async {
    final fake = FakeBLEAdapter();
    final sdk = BLEDoorSDK(bleAdapter: fake);
    AccessStatus? latest;
    sdk.setCallbacks(
      AccessCallbacks(
        onStatusChange: (status) => latest = status,
      ),
    );

    await sdk.cancelCurrentOperation();

    expect(fake.scanStopped, isTrue);
    expect(latest, AccessStatus.cancelled);
    await sdk.destroy();
  });

  test('destroy prevents subsequent accessDoor calls', () async {
    final sdk = BLEDoorSDK(bleAdapter: FakeBLEAdapter());
    await sdk.destroy();
    expect(
      () => sdk.accessDoor(
        const DoorConfig(
          id: 'door-1',
          name: 'Front Door',
          bleName: 'FrontDoor',
          bleSecret: 'secret',
        ),
      ),
      throwsA(isA<StateError>()),
    );
  });
}
