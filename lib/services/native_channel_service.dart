import 'package:flutter/services.dart';

// Menghubungkan kode Dart ke fitur perangkat Android yang ditangani Kotlin.
class NativeChannelService {
  NativeChannelService._();

  static const MethodChannel _channel = MethodChannel(
    'com.nim2411500034.perpustakaan_mini/native',
  );

  // Meminta MainActivity menjalankan getaran singkat di perangkat.
  static Future<void> vibrateDevice() async {
    await _channel.invokeMethod<void>('vibrateDevice');
  }

  // Meminta level baterai dari Android dan menolak nilai di luar rentang persen.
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
