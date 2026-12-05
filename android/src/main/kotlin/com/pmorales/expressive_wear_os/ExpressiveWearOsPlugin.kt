package com.pmorales.expressive_wear_os

import android.os.Build
import android.view.HapticFeedbackConstants
import android.view.InputDevice
import android.view.MotionEvent
import android.view.ViewConfiguration
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel

/** ExpressiveWearOsPlugin */
class ExpressiveWearOsPlugin :
    FlutterPlugin,
    ActivityAware,
    ExpressiveWearOsPluginApi {

    private companion object {
        const val ROTARY_CHANNEL = "expressive_wear_os/rotary"
    }

    private var eventChannel: EventChannel? = null
    private var eventSink: EventChannel.EventSink? = null
    private var activityBinding: ActivityPluginBinding? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        ExpressiveWearOsPluginApi.setUp(flutterPluginBinding.binaryMessenger, this)

        eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, ROTARY_CHANNEL)
        eventChannel?.setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            },
        )
    }

    override fun getPlatformVersion(): String = "Android ${Build.VERSION.RELEASE}"

    override fun performRotaryHaptic(type: ExpressiveRotaryHapticType) {
        val activity = activityBinding?.activity ?: return
        val view = activity.window?.decorView ?: return

        // Official Wear OS Rotary Haptic Constants:
        // HapticFeedbackConstants.ROTARY_SCROLL_TICK = 18 (API 33+) / Fallback: 10002
        // HapticFeedbackConstants.ROTARY_SCROLL_LIMIT = 19 (API 33+) / Fallback: 10003
        // HapticFeedbackConstants.ROTARY_SCROLL_AXIS_TICK = 20 (API 34+)
        val feedbackConstant = when (type) {
            ExpressiveRotaryHapticType.LIMIT -> {
                if (Build.VERSION.SDK_INT >= 33) 19 else 10003
            }
            ExpressiveRotaryHapticType.AXIS_TICK -> {
                when {
                    Build.VERSION.SDK_INT >= 34 -> 20
                    Build.VERSION.SDK_INT >= 33 -> 18
                    else -> 10002
                }
            }
            ExpressiveRotaryHapticType.TICK -> {
                if (Build.VERSION.SDK_INT >= 33) 18 else 10002
            }
        }

        view.isHapticFeedbackEnabled = true
        val performed = view.performHapticFeedback(feedbackConstant)
        if (!performed) {
            view.performHapticFeedback(
                feedbackConstant,
                HapticFeedbackConstants.FLAG_IGNORE_VIEW_SETTING,
            )
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ExpressiveWearOsPluginApi.setUp(binding.binaryMessenger, null)
        eventChannel?.setStreamHandler(null)
        eventChannel = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        attachRotaryListener()
    }

    override fun onDetachedFromActivityForConfigChanges() {
        detachRotaryListener()
        activityBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activityBinding = binding
        attachRotaryListener()
    }

    override fun onDetachedFromActivity() {
        detachRotaryListener()
        activityBinding = null
    }

    private fun attachRotaryListener() {
        val activity = activityBinding?.activity ?: return
        val viewConfig = ViewConfiguration.get(activity)

        activity.window.decorView.setOnGenericMotionListener { _, event ->
            if (event.action == MotionEvent.ACTION_SCROLL &&
                event.isFromSource(InputDevice.SOURCE_ROTARY_ENCODER)
            ) {
                val delta = -event.getAxisValue(MotionEvent.AXIS_SCROLL)
                val scrollPixels = delta * viewConfig.scaledVerticalScrollFactor
                eventSink?.success(scrollPixels)
                true
            } else {
                false
            }
        }
    }

    private fun detachRotaryListener() {
        activityBinding?.activity?.window?.decorView?.setOnGenericMotionListener(null)
    }
}
