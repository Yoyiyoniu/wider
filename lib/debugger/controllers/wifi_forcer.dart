import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

class WifiForcer {
  static const platform = MethodChannel('com.rodrigoleon.wider/wifi_forcer');

  static Future<T> sendRequest<T>(Future<T> Function() function) async {
    try {
      await platform.invokeMethod('forceWifi');
      debugPrint('Invoked forceWifi method');

      final result = await function();

      return result;
    } catch (e) {
      debugPrint('Error: $e');
      rethrow;
    } finally {
      try {
        await platform.invokeMethod('releaseWifi');
        debugPrint('Released WiFi after function execution');
      } catch (e) {
        debugPrint('Error al liberar WiFi: $e');
      }
    }
  }
}
