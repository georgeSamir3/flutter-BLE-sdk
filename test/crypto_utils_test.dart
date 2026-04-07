import 'dart:typed_data';

import 'package:flutter_ble_door_sdk/src/utils/crypto_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculateHmacSha256 matches RN parity vector', () {
    final challenge = Uint8List.fromList(List<int>.generate(16, (i) => i));
    final digest = calculateHmacSha256('secret-from-pairing', challenge);
    final base64Digest = uint8ListToBase64(digest);

    expect(
      base64Digest,
      equals('fErO0+EvU+KQpQ8eSAdSo/yr6dLCHw/IYJMWIB1WTFA='),
    );
  });
}
