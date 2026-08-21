import Flutter
import UIKit

public class TvosVideoPlayerPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let factory = TvosVideoPlayerFactory(messenger: registrar.messenger())
    registrar.register(factory, withId: "tvos_video_player_view")
    
    let channel = FlutterMethodChannel(name: "tvos_video_player", binaryMessenger: registrar.messenger())
    let instance = TvosVideoPlayerPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("tvOS " + UIDevice.current.systemVersion)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
