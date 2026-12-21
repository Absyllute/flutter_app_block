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

  // TODO: real Family Controls checks come in the next iOS commit.
  public func checkPermission() throws -> PermissionStateDto {
    return PermissionStateDto(status: .notDetermined, missing: [])
  }

  // "async" lets this function wait (for example while the user answers
  // Apple's Screen Time prompt). The real version comes later.
  public func requestPermission() async throws -> PermissionStateDto {
    return try checkPermission()
  }
}