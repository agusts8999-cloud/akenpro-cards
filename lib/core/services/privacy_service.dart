import 'package:flutter/services.dart';

class PrivacyService {
  static const _channel = MethodChannel('com.akenpro.cards/privacy');

  Future<void> setPrivacyMode(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setPrivacyMode', {'enabled': enabled});
    } catch (_) {}
  }
}
