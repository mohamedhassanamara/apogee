package app.apogee.apogee

import android.Manifest
import android.content.Intent
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.provider.Settings
import android.speech.tts.TextToSpeech
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Everything the Dart side asks from Android through `apogee/device`. What Android cannot do here (Apple Health, Screen Time,
 * iOS widgets) is "not implemented", and the Dart side hides it.
 */
class DeviceChannel(private val activity: MainActivity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "apogee/device")
    private val alarms = WakeAlarms(activity)
    private val effects = SoundEffects(activity)
    private var voice: TextToSpeech? = null
    private var open: String? = null

    /** The question for alarm access has up to two steps: notifications, then a page of the system settings. */
    private var asking: MethodChannel.Result? = null
    private var inSettings = false
    private var left = false

    init {
        channel.setMethodCallHandler(::handle)
    }

    fun keep(intent: Intent?) {
        intent?.getStringExtra(MainActivity.PATH)?.let { open = it }
        // Turning the phone or coming back later must not open the page again.
        intent?.removeExtra(MainActivity.PATH)
    }

    fun opened(intent: Intent) {
        keep(intent)
        if (open != null) channel.invokeMethod("opened", null)
    }

    fun close() {
        channel.setMethodCallHandler(null)
        voice?.shutdown()
        voice = null
        effects.release()
        asking = null
        // Without the app nobody could stop the sound.
        if (activity.isFinishing) FocusSoundService.stop(activity)
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "keepAwake" -> {
                val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                if (call.arguments == true) activity.window.addFlags(flag) else activity.window.clearFlags(flag)
                result.success(null)
            }
            "speak" -> {
                speak(call.arguments as? String ?: "")
                result.success(null)
            }
            "stopSpeaking" -> {
                voice?.stop()
                result.success(null)
            }
            "battery" -> {
                val level = battery.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
                result.success(if (level in 0..100) level / 100.0 else null)
            }
            "charging" -> result.success(battery.isCharging)
            "brightness" -> {
                val wanted = (call.arguments as? Number)?.toFloat() ?: WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
                activity.window.attributes = activity.window.attributes.apply { screenBrightness = wanted }
                result.success(null)
            }
            "openSettings" -> {
                activity.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, packageUri))
                result.success(null)
            }
            "soundscape" -> {
                val name = call.argument<String>("name").takeIf { call.arguments != null }
                FocusSoundService.play(activity, name, (call.argument<Double>("volume") ?: 0.6).toFloat())
                result.success(null)
            }
            "sfx" -> {
                effects.play(call.arguments as? String ?: "")
                result.success(null)
            }
            "liveFocus" -> {
                FocusNote.show(activity, (call.arguments as? Map<*, *>)?.let(FocusState::of))
                result.success(null)
            }
            "takeOpen" -> {
                result.success(open)
                open = null
            }

            "alarmKit" -> result.success(true)
            "alarmAccess" -> result.success(alarms.access)
            "alarmRequest" -> ask(result)
            "alarmSet" -> result.success(alarms.replace(call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()))
            "alarmPendingCheck" -> result.success(alarms.pendingCheck)
            "alarmCheckDone" -> {
                alarms.checkDone()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private val battery get() = activity.getSystemService(BatteryManager::class.java)
    private val packageUri get() = Uri.fromParts("package", activity.packageName, null)

    private fun speak(text: String) {
        val ready = voice
        if (ready != null) {
            ready.speak(text, TextToSpeech.QUEUE_FLUSH, null, "step")
            return
        }
        lateinit var first: TextToSpeech
        first = TextToSpeech(activity) { status ->
            // The voice needs a moment the first time, and the app may be gone by then.
            activity.runOnUiThread {
                if (status == TextToSpeech.SUCCESS && voice === first) first.speak(text, TextToSpeech.QUEUE_FLUSH, null, "step")
            }
        }
        voice = first
    }

    private fun ask(result: MethodChannel.Result) {
        if (asking != null) return result.success(alarms.access)
        asking = result
        alarms.asked()
        if (Build.VERSION.SDK_INT >= 33 && !alarms.mayNotify) {
            activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), ALARM_NOTES)
        } else {
            notesAnswered()
        }
    }

    fun notesAnswered() {
        if (asking == null) return
        if (!alarms.mayNotify || alarms.mayBeExact || Build.VERSION.SDK_INT < 31) return answer()
        inSettings = true
        left = false
        try {
            activity.startActivity(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, packageUri))
        } catch (_: android.content.ActivityNotFoundException) {
            answer()
        }
    }

    fun paused() {
        if (inSettings) left = true
    }

    fun resumed() {
        if (inSettings && left) answer()
    }

    private fun answer() {
        inSettings = false
        asking?.success(alarms.access)
        asking = null
    }

    companion object {
        const val ALARM_NOTES = 4711
    }
}
