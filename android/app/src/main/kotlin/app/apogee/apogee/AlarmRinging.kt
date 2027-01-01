package app.apogee.apogee

import android.app.KeyguardManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.drawable.GradientDrawable
import android.media.AudioAttributes
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.UserManager
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextClock
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat

/** Rings until somebody stops it, ten minutes at most. */
class AlarmService : Service() {
    private val main = Handler(Looper.getMainLooper())
    private var loop: Loop? = null
    private var awake: PowerManager.WakeLock? = null
    private var id = ""

    override fun onBind(intent: Intent?) = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val next = intent?.getStringExtra(ID)
        if (next != null) id = next
        ringing = id
        val type = if (Build.VERSION.SDK_INT >= 34) ServiceInfo.FOREGROUND_SERVICE_TYPE_SYSTEM_EXEMPTED else 0
        ServiceCompat.startForeground(this, NOTE, note(), type)
        if (loop == null) start()
        main.removeCallbacksAndMessages(null)
        main.postDelayed({ stop(this) }, LONGEST)
        return START_REDELIVER_INTENT
    }

    private fun start() {
        awake = getSystemService(PowerManager::class.java)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "apogee:alarm").apply { acquire(LONGEST + 10_000) }
        // The file begins softly and grows over its first half.
        loop = Caf.load(this, "alarm")?.let { Caf.track(it, AudioAttributes.USAGE_ALARM, loop = true) }?.let(::Loop)
        loop?.start(1f, ms = 100)
        val vibrator = getSystemService(Vibrator::class.java)
        val beat = VibrationEffect.createWaveform(longArrayOf(0, 400, 1100), 0)
        if (Build.VERSION.SDK_INT >= 33) {
            vibrator.vibrate(beat, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_ALARM))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(beat, AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build())
        }
    }

    private fun note() = WakeAlarms(this).let { w ->
        getSystemService(NotificationManager::class.java).createNotificationChannel(
            NotificationChannel("alarm", w.title, NotificationManager.IMPORTANCE_HIGH).apply { setSound(null, null) },
        )
        fun page(code: Int, stop: Boolean) = PendingIntent.getActivity(
            this, code, AlarmActivity.intent(this, stop), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        NotificationCompat.Builder(this, "alarm")
            .setSmallIcon(R.drawable.ic_notify)
            .setColor(getColor(R.color.primary))
            .setContentTitle(if (id == WakeAlarms.CHECK) w.checkTitle else w.title)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .setOngoing(true)
            .setContentIntent(page(2, false))
            .setFullScreenIntent(page(3, false), true)
            .addAction(0, w.stop, page(4, true))
            .build()
    }

    override fun onDestroy() {
        main.removeCallbacksAndMessages(null)
        loop?.release()
        loop = null
        getSystemService(Vibrator::class.java).cancel()
        awake?.let { if (it.isHeld) it.release() }
        super.onDestroy()
    }

    companion object {
        private const val ID = "id"
        private const val NOTE = 810002
        private const val LONGEST = 10 * 60_000L

        /** The alarm that rings right now. */
        var ringing: String? = null
            private set

        /** The page of the alarm closes with it. */
        var onStopped: (() -> Unit)? = null

        fun ring(context: Context, id: String) {
            context.startForegroundService(Intent(context, AlarmService::class.java).putExtra(ID, id))
        }

        fun stop(context: Context) {
            val id = ringing ?: return
            ringing = null
            context.stopService(Intent(context, AlarmService::class.java))
            WakeAlarms(context).stopped(id)
            onStopped?.invoke()
        }
    }
}

/** The page over the lock screen: the time, one line, one button. */
class AlarmActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT < 27) {
            @Suppress("DEPRECATION")
            window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        AlarmService.onStopped = { runOnUiThread { if (!isFinishing) finishAndRemoveTask() } }
        draw()
        act(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        draw()
        act(intent)
    }

    override fun onDestroy() {
        if (isFinishing) AlarmService.onStopped = null
        main.removeCallbacksAndMessages(null)
        super.onDestroy()
    }

    private fun act(intent: Intent) {
        if (AlarmService.ringing == null) finishAndRemoveTask() else if (intent.getBooleanExtra(STOP, false)) stop()
    }

    private fun stop() {
        val check = WakeAlarms(this).check
        // This page closes itself after the way to the check is open.
        AlarmService.onStopped = null
        AlarmService.stop(this)
        if (!check) return finishAndRemoveTask()
        val guard = getSystemService(KeyguardManager::class.java)
        if (!guard.isKeyguardLocked) return openCheck()
        guard.requestDismissKeyguard(this, object : KeyguardManager.KeyguardDismissCallback() {
            override fun onDismissSucceeded() = openCheck()
            // Still locked: it rings again in five minutes.
            override fun onDismissCancelled() = finishAndRemoveTask()
            override fun onDismissError() = finishAndRemoveTask()
        })
    }

    /** After a restart the app itself exists only once the phone was unlocked, a moment after the keyguard is gone. */
    private fun openCheck() {
        if (getSystemService(UserManager::class.java).isUserUnlocked) {
            startActivity(Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP))
            finishAndRemoveTask()
        } else if (!isDestroyed && ++waited < 100) {
            main.postDelayed(::openCheck, 200)
        } else {
            finishAndRemoveTask()
        }
    }

    private val main = Handler(Looper.getMainLooper())
    private var waited = 0

    private fun draw() {
        val w = WakeAlarms(this)
        val dp = resources.displayMetrics.density
        fun px(v: Int) = (v * dp).toInt()
        val clock = TextClock(this).apply {
            format12Hour = "h:mm"
            format24Hour = "HH:mm"
            textSize = 72f
            setTextColor(getColor(R.color.nightText))
        }
        val line = TextView(this).apply {
            text = if (AlarmService.ringing == WakeAlarms.CHECK) w.checkTitle else w.title
            textSize = 22f
            gravity = Gravity.CENTER
            setTextColor(getColor(R.color.nightMuted))
        }
        val button = Button(this).apply {
            text = w.stop
            textSize = 20f
            isAllCaps = false
            setTextColor(getColor(R.color.onPrimary))
            background = GradientDrawable().apply {
                setColor(getColor(R.color.primary))
                cornerRadius = 20 * dp
            }
            setOnClickListener { stop() }
        }
        setContentView(
            LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER
                setPadding(px(32), px(48), px(32), px(48))
                addView(clock, LinearLayout.LayoutParams(-2, -2))
                addView(line, LinearLayout.LayoutParams(-1, -2).apply { topMargin = px(12) })
                addView(button, LinearLayout.LayoutParams(-1, px(72)).apply { topMargin = px(64) })
            },
        )
    }

    companion object {
        private const val STOP = "stop"
        fun intent(context: Context, stop: Boolean): Intent =
            Intent(context, AlarmActivity::class.java).putExtra(STOP, stop).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    }
}
