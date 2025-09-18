import Flutter
import UIKit
import ScreenProtectorKit

public class JScreenshotPlugin: NSObject, FlutterPlugin {

  static var channel: FlutterMethodChannel?
  static var observer: NSObjectProtocol?;
  private var screenProtectorKit: ScreenProtectorKit? = nil

  init(screenProtectorKit: ScreenProtectorKit) {
    self.screenProtectorKit = screenProtectorKit
  }

  deinit {
    if(JScreenshotPlugin.observer != nil) {
        NotificationCenter.default.removeObserver(JScreenshotPlugin.observer!);
        JScreenshotPlugin.observer = nil;
    }
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    channel = FlutterMethodChannel(name: "j_screenshot", binaryMessenger: registrar.messenger())
    observer = nil
    let window = UIApplication.shared.delegate?.window
    let screenProtectorKit = ScreenProtectorKit(window: window as? UIWindow)
    screenProtectorKit.configurePreventionScreenshot()
    let instance = JScreenshotPlugin(screenProtectorKit: screenProtectorKit)
    if let channel = channel {
      registrar.addMethodCallDelegate(instance, channel: channel)
    }
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if(call.method == "initialize") {
        if(JScreenshotPlugin.observer != nil) {
            NotificationCenter.default.removeObserver(JScreenshotPlugin.observer!);
            JScreenshotPlugin.observer = nil;
        }
        JScreenshotPlugin.observer = NotificationCenter.default.addObserver(
          forName: UIApplication.userDidTakeScreenshotNotification,
          object: nil,
          queue: .main) { notification in
          if let channel = JScreenshotPlugin.channel {
            channel.invokeMethod("onCallback", arguments: nil)
          }

          result("screen shot called")
      }
      result("initialize")
    } else if(call.method == "dispose") {
        if(JScreenshotPlugin.observer != nil) {
            NotificationCenter.default.removeObserver(JScreenshotPlugin.observer!);
            JScreenshotPlugin.observer = nil;
        }
        result("dispose")
    } else if(call.method == "screenshotOff") {
        screenProtectorKit?.enabledPreventScreenshot()
        result(true)
    } else if(call.method == "screenshotOn") {
        screenProtectorKit?.disablePreventScreenshot()
        result(true)
    } else {
      result("")
    }
  }
}
