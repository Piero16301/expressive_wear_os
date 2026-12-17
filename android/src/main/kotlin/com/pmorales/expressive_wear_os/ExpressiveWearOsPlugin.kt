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

        triggerHaptic(feedbackConstant)
    }

    override fun performHaptic(type: ExpressiveHapticType) {
        // Official Wear OS / Android Material 3 Expressive Haptic Constants:
        // CLOCK_TICK = 4, CONTEXT_CLICK = 6, LONG_PRESS = 0
        // GESTURE_END = 13 (API 30+)
        // TOGGLE_ON = 21, TOGGLE_OFF = 22, GESTURE_THRESHOLD_ACTIVATE = 23,
        // SEGMENT_FREQUENT_TICK = 27 (API 34+)
        val feedbackConstant = when (type) {
            ExpressiveHapticType.CLOCK_TICK -> HapticFeedbackConstants.CLOCK_TICK
            ExpressiveHapticType.TOGGLE_ON -> {
                if (Build.VERSION.SDK_INT >= 34) 21 else HapticFeedbackConstants.CLOCK_TICK
            }
            ExpressiveHapticType.TOGGLE_OFF -> {
                if (Build.VERSION.SDK_INT >= 34) 22 else HapticFeedbackConstants.CLOCK_TICK
            }
            ExpressiveHapticType.CONTEXT_CLICK -> HapticFeedbackConstants.CONTEXT_CLICK
            ExpressiveHapticType.SEGMENT_FREQUENT_TICK -> {
                if (Build.VERSION.SDK_INT >= 34) 27 else HapticFeedbackConstants.CLOCK_TICK
            }
            ExpressiveHapticType.GESTURE_END -> {
                if (Build.VERSION.SDK_INT >= 30) 13 else HapticFeedbackConstants.CLOCK_TICK
            }
            ExpressiveHapticType.GESTURE_THRESHOLD_ACTIVATE -> {
                if (Build.VERSION.SDK_INT >= 34) 23 else HapticFeedbackConstants.CLOCK_TICK
            }
            ExpressiveHapticType.LONG_PRESS -> HapticFeedbackConstants.LONG_PRESS
            ExpressiveHapticType.CONFIRM -> {
                if (Build.VERSION.SDK_INT >= 30) 16 else HapticFeedbackConstants.CLOCK_TICK
            }
            ExpressiveHapticType.REJECT -> {
                if (Build.VERSION.SDK_INT >= 30) 17 else HapticFeedbackConstants.CLOCK_TICK
            }
        }

        triggerHaptic(feedbackConstant)
    }

    private fun triggerHaptic(feedbackConstant: Int) {
        val activity = activityBinding?.activity ?: return
        val view = activity.window?.decorView ?: return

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
        val density = activity.resources.displayMetrics.density.coerceAtLeast(1f)

        activity.window.decorView.setOnGenericMotionListener { _, event ->
            if (event.action == MotionEvent.ACTION_SCROLL &&
                event.isFromSource(InputDevice.SOURCE_ROTARY_ENCODER)
            ) {
                val delta = -event.getAxisValue(MotionEvent.AXIS_SCROLL)
                val scrollLogicalPixels =
                    (delta * viewConfig.scaledVerticalScrollFactor) / density
                eventSink?.success(scrollLogicalPixels.toDouble())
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
