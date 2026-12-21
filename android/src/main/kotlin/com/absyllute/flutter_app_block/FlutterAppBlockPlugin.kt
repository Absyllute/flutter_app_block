package com.absyllute.flutter_app_block

import io.flutter.embedding.engine.plugins.FlutterPlugin

/** FlutterAppBlockPlugin */
class FlutterAppBlockPlugin :
    FlutterPlugin,
    FlutterAppBlockPluginApi {
    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        FlutterAppBlockPluginApi.setUp(flutterPluginBinding.binaryMessenger, this)
    }

    override fun getPlatformVersion(): String = "Android ${android.os.Build.VERSION.RELEASE}"

    // TODO: real checks come in the next Android commit.
    override fun checkPermission(): PermissionStateDto =
        PermissionStateDto(status = PermissionStatusDto.NOT_DETERMINED, missing = emptyList())

    // "suspend" is how Kotlin writes a function that can wait (for example
    // while the user flips a switch in Settings). The real version comes later.
    override suspend fun requestPermission(): PermissionStateDto = checkPermission()

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        FlutterAppBlockPluginApi.setUp(binding.binaryMessenger, null)
    }
}