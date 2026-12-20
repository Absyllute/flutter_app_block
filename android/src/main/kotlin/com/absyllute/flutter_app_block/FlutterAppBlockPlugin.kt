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

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        FlutterAppBlockPluginApi.setUp(binding.binaryMessenger, null)
    }
}
