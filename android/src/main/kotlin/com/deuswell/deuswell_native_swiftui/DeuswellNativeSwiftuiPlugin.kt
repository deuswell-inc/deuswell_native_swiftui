package com.deuswell.deuswell_native_swiftui

import io.flutter.embedding.engine.plugins.FlutterPlugin

/** DeuswellNativeSwiftuiPlugin */
class DeuswellNativeSwiftuiPlugin :
    FlutterPlugin,
    DeuswellNativeSwiftuiPluginApi {
    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        DeuswellNativeSwiftuiPluginApi.setUp(flutterPluginBinding.binaryMessenger, this)
    }

    override fun getPlatformVersion(): String = "Android ${android.os.Build.VERSION.RELEASE}"

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        DeuswellNativeSwiftuiPluginApi.setUp(binding.binaryMessenger, null)
    }
}
