import Testing

@testable import flutter_app_block

struct RunnerTests {

  @Test func checkPermissionAnswers() throws {
    let plugin = FlutterAppBlockPlugin()

    _ = try plugin.checkPermission()
  }

}
