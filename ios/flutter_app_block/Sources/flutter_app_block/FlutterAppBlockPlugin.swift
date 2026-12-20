import Flutter
import UIKit

public class FlutterAppBlockPlugin: NSObject, FlutterPlugin, FlutterAppBlockPluginApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = FlutterAppBlockPlugin()
    FlutterAppBlockPluginApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
  }

  public func getPlatformVersion() throws -> String {
    return "iOS " + UIDevice.current.systemVersion
  }
}
