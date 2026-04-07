import 'dart:async';

import 'package:flutter_ble_door_sdk/src/services/ble/ble_adapter.dart';

class FakeBLEAdapter implements BLEAdapter {
  final StreamController<String> stateController =
      StreamController<String>.broadcast();
  final StreamController<BLEScanResult> scanController =
      StreamController<BLEScanResult>.broadcast();

  String state = 'poweredOn';
  bool shouldFailConnect = false;
  bool shouldFailReadChallenge = false;
  bool disconnected = false;
  bool scanStopped = false;
  final List<String> connectedIds = [];

  @override
  Future<void> connect(String deviceId) async {
    if (shouldFailConnect) {
      throw Exception('connect failed');
    }
    connectedIds.add(deviceId);
  }

  @override
  Future<void> disconnect(String deviceId) async {
    disconnected = true;
  }

  @override
  Future<void> dispose() async {
    await stateController.close();
    await scanController.close();
  }

  @override
  Future<List<BLECharacteristicInfo>> discoverCharacteristics(
    String deviceId,
    String serviceUuid,
  ) async {
    return const [
      BLECharacteristicInfo(
        uuid: 'challenge-char',
        isReadable: true,
        isWritableWithResponse: false,
        isWritableWithoutResponse: false,
      ),
      BLECharacteristicInfo(
        uuid: 'response-char',
        isReadable: false,
        isWritableWithResponse: true,
        isWritableWithoutResponse: false,
      ),
      BLECharacteristicInfo(
        uuid: 'door-char',
        isReadable: false,
        isWritableWithResponse: true,
        isWritableWithoutResponse: false,
      ),
    ];
  }

  @override
  Future<List<String>> discoverServices(String deviceId) async {
    return const ['e37625cd-c16b-fbaa-1e45-0311fbdce1b0'];
  }

  @override
  Stream<String> monitorBluetoothState() => stateController.stream;

  @override
  Future<String> currentState() async => state;

  @override
  Future<List<int>> readCharacteristic(
    String deviceId,
    String serviceUuid,
    String characteristicUuid,
  ) async {
    if (shouldFailReadChallenge) {
      throw Exception('No challenge data received');
    }
    return List<int>.generate(16, (i) => i);
  }

  @override
  Stream<BLEScanResult> scanForDevices() => scanController.stream;

  @override
  Future<void> stopScan() async {
    scanStopped = true;
  }

  @override
  Future<void> writeCharacteristicWithResponse(
    String deviceId,
    String serviceUuid,
    String characteristicUuid,
    List<int> value,
  ) async {}
}
