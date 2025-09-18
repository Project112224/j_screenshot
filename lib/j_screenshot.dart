import 'dart:ui';

import 'j_screenshot_platform_interface.dart';

class JScreenshot {
  JScreenshot() {
    initialize();
  }

  Future<void> initialize() {
    return JScreenshotPlatform.instance.initialize();
  }

  Future<bool> screenshotOff() async {
    return JScreenshotPlatform.instance.screenshotOff();
  }

  Future<bool> screenshotOn() async {
    return JScreenshotPlatform.instance.screenshotOn();
  }

  addListener(VoidCallback callback) {
    return JScreenshotPlatform.instance.addListener(callback);
  }

  Future<void> dispose() {
    return JScreenshotPlatform.instance.dispose();
  }
}
