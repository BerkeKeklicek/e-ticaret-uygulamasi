import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

// This is a device-local demo. Never use a real account password here.
Future<String> _derive((String, String) input) async {
  final algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );
  final key = await algorithm.deriveKey(
    secretKey: SecretKey(utf8.encode(input.$1)),
    nonce: base64Decode(input.$2),
  );
  return base64Encode(await key.extractBytes());
}

class LocalPassword {
  static Future<String> encode(String password) async {
    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    final digest = await compute(_derive, (password, salt));
    return 'v1:$salt:$digest';
  }

  static Future<bool> matches(String password, String encoded) async {
    final parts = encoded.split(':');
    if (parts.length != 3 || parts.first != 'v1') return false;
    final actual = await compute(_derive, (password, parts[1]));
    final expected = parts[2];
    if (actual.length != expected.length) return false;
    var difference = 0;
    for (var i = 0; i < actual.length; i++) {
      difference |= actual.codeUnitAt(i) ^ expected.codeUnitAt(i);
    }
    return difference == 0;
  }
}
