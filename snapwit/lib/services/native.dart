import 'package:flutter/services.dart';

/// Small platform bridge implemented in MainActivity.kt.
abstract final class Native {
  static const _ch = MethodChannel('snapwit/native');

  static Future<T?> _call<T>(String m, [Object? a]) async {
    try {
      return await _ch.invokeMethod<T>(m, a);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Checks Google Play's signature over a purchase.
  static Future<bool> verifyPurchase({
    required String key,
    required String data,
    required String signature,
  }) async => await _call<bool>('verify', {'key': key, 'data': data, 'sig': signature}) ?? false;

  /// IAB TCF `PurposeConsents` string stored by Google's consent form, or null
  /// where the form does not apply.
  static Future<String?> tcfPurposes() => _call<String>('tcfPurposes');

  static Future<void> loadSounds(List<String> names) => _call<void>('loadSounds', names);
  static Future<void> play(String name, double rate) => _call<void>('play', {'name': name, 'rate': rate});
}
