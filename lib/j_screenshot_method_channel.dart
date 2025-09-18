import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'j_screenshot_platform_interface.dart';

/// An implementation of [JScreenshotPlatform] that uses method channels.
class MethodChannelJScreenshot extends JScreenshotPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('j_screenshot');

  List<VoidCallback> onCallbacks = <VoidCallback>[];

  @override
  Future<void> initialize() async {
    methodChannel.setMethodCallHandler(_handleMethod);
    await methodChannel.invokeMethod('initialize');
  }

  Future<dynamic> _handleMethod(MethodCall call) async {
    switch (call.method) {
      case 'onCallback':
        for (final callback in onCallbacks) {
          callback();
        }
        break;
      default:
        throw ('method not defined');
    }
  }

  @override
  Future<bool> screenshotOff() async {
    final result =
        await methodChannel.invokeMethod<bool>('screenshotOff');
    return result ?? false;
  }

  @override
  Future<bool> screenshotOn() async {
    final result =
        await methodChannel.invokeMethod<bool>('screenshotOn');
    return result ?? false;
  }

  @override
  addListener(VoidCallback callback) {
    onCallbacks.add(callback);
  }

  @override
  Future<void> dispose() async => await methodChannel.invokeMethod('dispose');
}
