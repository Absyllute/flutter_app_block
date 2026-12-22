import FamilyControls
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

  /// Looks at the current Screen Time permission without asking the user.
  public func checkPermission() throws -> PermissionStateDto {
    return permissionState(for: AuthorizationCenter.shared.authorizationStatus)
  }

  /// Shows Apple's Screen Time prompt (if the user hasn't answered yet),
  /// waits for the answer, then returns the new state.
  public func requestPermission() async throws -> PermissionStateDto {
    do {
      try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
    } catch {
      // The user said no, or the system refused. Either way we don't crash:
      // we report whatever the status is now, which will not be "granted".
    }
    return try checkPermission()
  }

  // iOS can't see which apps are installed, so this always returns nothing.
  public func getInstalledApps(includeSystemApps: Bool, includeIcons: Bool, iconSizePx: Int64) async throws -> [InstalledAppDto?] {
    return []
  }

  // TODO: Apple's FamilyActivityPicker comes in a later iOS commit.
  public func pickAppsNative(initial: AppSelectionDto?) async throws -> AppSelectionDto? {
    throw PickerNotReadyError()
  }

    // TODO: real blocking comes in a later iOS commit.
    public func block(selection: AppSelectionDto, durationMillis: Int64?) throws {
      throw BlockingNotReadyError()
    }

    public func unblock(selection: AppSelectionDto?) throws {
      throw BlockingNotReadyError()
    }

    public func isBlocking() throws -> Bool {
      return false
    }

  // iOS uses Apple's shield, so there is no Flutter screen to set.
  public func setBlockerScreen(callbackHandle: Int64) throws {}

  /// Turns Apple's status into the data our Dart side understands.
  private func permissionState(for status: AuthorizationStatus) -> PermissionStateDto {
    switch status {
    case .approved:
      return PermissionStateDto(status: .granted, missing: [])
    case .denied:
      return PermissionStateDto(status: .denied, missing: [.familyControls])
    case .notDetermined:
      return PermissionStateDto(status: .notDetermined, missing: [.familyControls])
    @unknown default:
      // A status added by a future iOS version. Treat it as not allowed.
      return PermissionStateDto(status: .denied, missing: [.familyControls])
    }
  }
}

struct PickerNotReadyError: Error, LocalizedError {
  var errorDescription: String? { "The iOS app picker is not implemented yet." }
}

struct BlockingNotReadyError: Error, LocalizedError {
  var errorDescription: String? { "iOS blocking is not implemented yet." }
}