package com.twintrace.kids.twintrace

import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.os.SystemClock
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class HapticsPlugin(private val context: Context) : MethodChannel.MethodCallHandler {

    companion object {
        private const val CHANNEL = "com.twintrace.kids/haptics"

        fun registerWith(flutterEngine: FlutterEngine, context: Context) {
            val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            val instance = HapticsPlugin(context)
            channel.setMethodCallHandler(instance)
        }
    }

    private val vibrator: Vibrator? by lazy {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val vibratorManager = context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
            vibratorManager?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
    }

    private var isEnabled = true
    private var intensityMultiplier = 1.0f // 0.6f for low, 1.0f for medium, 1.3f for high

    private var lastVibrateTime = 0L
    private var lastOffTrackTime = 0L
    private val minPulseIntervalMs = 30L
    private val minOffTrackIntervalMs = 250L

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isSupported" -> {
                result.success(vibrator?.hasVibrator() ?: false)
            }
            "setEnabled" -> {
                val enabled = call.argument<Boolean>("enabled") ?: true
                isEnabled = enabled
                result.success(null)
            }
            "setIntensity" -> {
                val level = call.argument<String>("level") ?: "medium"
                intensityMultiplier = when (level.lowercase()) {
                    "low" -> 0.6f
                    "high" -> 1.3f
                    else -> 1.0f
                }
                result.success(null)
            }
            "playPattern" -> {
                val pattern = call.argument<String>("pattern") ?: "progress_tick"
                val handled = playPattern(pattern)
                result.success(handled)
            }
            else -> result.notImplemented()
        }
    }

    private fun playPattern(pattern: String): Boolean {
        if (!isEnabled) return false
        val vib = vibrator ?: return false
        if (!vib.hasVibrator()) return false

        val now = SystemClock.uptimeMillis()

        // Global rate limit: min 30 ms between pulses so motor doesn't blur
        if (now - lastVibrateTime < minPulseIntervalMs) {
            return false
        }

        // Specific rate limit for off-track warning (max once per 250 ms)
        if (pattern == "off_track") {
            if (now - lastOffTrackTime < minOffTrackIntervalMs) {
                return false
            }
            lastOffTrackTime = now
        }

        lastVibrateTime = now

        // Tier 1: Android 11+ (API 30+) VibrationEffect.Composition primitives
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val success = playPrimitiveComposition(vib, pattern)
            if (success) return true
        }

        // Tier 2: Android 8.0+ (API 26+) VibrationEffect with waveform or one-shot
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            playWaveform(vib, pattern)
            return true
        }

        // Tier 3: Legacy fallback
        @Suppress("DEPRECATION")
        when (pattern) {
            "start_dot", "end_dot" -> vib.vibrate(20)
            "off_track" -> vib.vibrate(longArrayOf(0, 40, 50, 40), -1)
            "celebration" -> vib.vibrate(longArrayOf(0, 50, 40, 80, 40, 120), -1)
            else -> vib.vibrate(10)
        }
        return true
    }

    private fun playPrimitiveComposition(vib: Vibrator, pattern: String): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return false

        val scale = intensityMultiplier.coerceIn(0.1f, 1.0f)
        val composition = VibrationEffect.startComposition()

        try {
            when (pattern) {
                "start_dot" -> {
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, scale)
                }
                "progress_tick" -> {
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_LOW_TICK, (scale * 0.7f).coerceIn(0.1f, 1.0f))
                }
                "off_track" -> {
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_THUD, scale)
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_THUD, scale, 60)
                }
                "in_sync_hum" -> {
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, (scale * 0.45f).coerceIn(0.1f, 1.0f))
                }
                "end_dot" -> {
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, scale)
                }
                "celebration" -> {
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_LOW_TICK, 0.4f * scale)
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, 0.7f * scale, 40)
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_CLICK, 1.0f * scale, 50)
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_THUD, 1.0f * scale, 60)
                }
                "erase_tick" -> {
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, (scale * 0.35f).coerceIn(0.1f, 1.0f))
                }
                else -> {
                    composition.addPrimitive(VibrationEffect.Composition.PRIMITIVE_TICK, scale)
                }
            }

            val effect = composition.compose()
            val audioAttrs = AudioAttributes.Builder()
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .build()

            vib.vibrate(effect, audioAttrs)
            return true
        } catch (_: Exception) {
            // Primitive may not be supported by this specific hardware; fallback to Tier 2
            return false
        }
    }

    private fun playWaveform(vib: Vibrator, pattern: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return

        val hasAmplitudes = vib.hasAmplitudeControl()
        val scale = intensityMultiplier

        val effect = when (pattern) {
            "start_dot" -> {
                if (hasAmplitudes) {
                    val amp = (90 * scale).toInt().coerceIn(1, 255)
                    VibrationEffect.createOneShot(16, amp)
                } else {
                    VibrationEffect.createOneShot(16, VibrationEffect.DEFAULT_AMPLITUDE)
                }
            }
            "progress_tick" -> {
                if (hasAmplitudes) {
                    val amp = (50 * scale).toInt().coerceIn(1, 255)
                    VibrationEffect.createOneShot(10, amp)
                } else {
                    VibrationEffect.createOneShot(10, VibrationEffect.DEFAULT_AMPLITUDE)
                }
            }
            "off_track" -> {
                val timings = longArrayOf(0, 35, 45, 40)
                if (hasAmplitudes) {
                    val a1 = (160 * scale).toInt().coerceIn(1, 255)
                    val a2 = (190 * scale).toInt().coerceIn(1, 255)
                    VibrationEffect.createWaveform(timings, intArrayOf(0, a1, 0, a2), -1)
                } else {
                    VibrationEffect.createWaveform(timings, -1)
                }
            }
            "in_sync_hum" -> {
                if (hasAmplitudes) {
                    val amp = (40 * scale).toInt().coerceIn(1, 255)
                    VibrationEffect.createOneShot(8, amp)
                } else {
                    VibrationEffect.createOneShot(8, VibrationEffect.DEFAULT_AMPLITUDE)
                }
            }
            "end_dot" -> {
                if (hasAmplitudes) {
                    val amp = (180 * scale).toInt().coerceIn(1, 255)
                    VibrationEffect.createOneShot(25, amp)
                } else {
                    VibrationEffect.createOneShot(25, VibrationEffect.DEFAULT_AMPLITUDE)
                }
            }
            "celebration" -> {
                val timings = longArrayOf(0, 40, 30, 50, 30, 70)
                if (hasAmplitudes) {
                    val a1 = (70 * scale).toInt().coerceIn(1, 255)
                    val a2 = (140 * scale).toInt().coerceIn(1, 255)
                    val a3 = (240 * scale).toInt().coerceIn(1, 255)
                    VibrationEffect.createWaveform(timings, intArrayOf(0, a1, 0, a2, 0, a3), -1)
                } else {
                    VibrationEffect.createWaveform(timings, -1)
                }
            }
            "erase_tick" -> {
                if (hasAmplitudes) {
                    val amp = (35 * scale).toInt().coerceIn(1, 255)
                    VibrationEffect.createOneShot(8, amp)
                } else {
                    VibrationEffect.createOneShot(8, VibrationEffect.DEFAULT_AMPLITUDE)
                }
            }
            else -> {
                VibrationEffect.createOneShot(12, VibrationEffect.DEFAULT_AMPLITUDE)
            }
        }

        val audioAttrs = AudioAttributes.Builder()
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
            .build()

        vib.vibrate(effect, audioAttrs)
    }
}

