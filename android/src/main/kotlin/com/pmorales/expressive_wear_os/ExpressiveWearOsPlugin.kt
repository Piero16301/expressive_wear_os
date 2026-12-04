package com.pmorales.expressive_wear_os

import io.flutter.embedding.engine.plugins.FlutterPlugin

/** ExpressiveWearOsPlugin */
class ExpressiveWearOsPlugin :
    FlutterPlugin,
    ExpressiveWearOsPluginApi {
    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        ExpressiveWearOsPluginApi.setUp(flutterPluginBinding.binaryMessenger, this)
    }

    override fun getPlatformVersion(): String = "Android ${android.os.Build.VERSION.RELEASE}"

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ExpressiveWearOsPluginApi.setUp(binding.binaryMessenger, null)
    }
}
