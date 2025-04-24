import 'package:flutter/services.dart';

class AppMinimizer {
  static const MethodChannel _channel = MethodChannel('com.example.minimizeApp');

  static Future<void> minimizeApp() async {
    try {
      await _channel.invokeMethod('minimizeApp');
    } on PlatformException catch (e) {
      print('Failed to minimize app: ${e.message}');
    }
  }
}
