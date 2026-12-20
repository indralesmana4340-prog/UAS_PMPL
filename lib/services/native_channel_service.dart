import 'package:flutter/services.dart';

class NativeChannelService {
  NativeChannelService._();

  static const MethodChannel _channel = MethodChannel(
    'com.nim2411500034.perpustakaan_mini/native',
  );

  static Future<void> vibrateDevice() async {
    await _channel.invokeMethod<void>('vibrateDevice');
  }

  static Future<int> getBatteryLevel() async {
    final batteryLevel = await _channel.invokeMethod<int>('getBatteryLevel');
    if (batteryLevel == null || batteryLevel < 0 || batteryLevel > 100) {
      throw PlatformException(
        code: 'INVALID_BATTERY_LEVEL',
        message: 'The native platform returned an invalid battery level.',
      );
    }
    return batteryLevel;
  }
}
