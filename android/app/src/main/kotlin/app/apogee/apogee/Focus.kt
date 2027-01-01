package app.apogee.apogee

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.text.format.DateUtils
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/** The running focus session as the Dart side describes it. Times in epoch ms. */
class FocusState(
    val title: String, val label: String, val over: String, val paused: String,
    val countUp: Boolean, val start: Long, val end: Long, val pausedSec: Long?,
) {
    companion object {
        fun of(m: Map<*, *>) = FocusState(
            m["title"] as? String ?: "", m["label"] as? String ?: "", m["over"] as? String ?: "", m["paused"] as? String ?: "",
            m["countUp"] == true, (m["start"] as? Number)?.toLong() ?: 0, (m["end"] as? Number)?.toLong() ?: 0,
            (m["pausedSec"] as? Number)?.toLong(),
        )
    }
}

/** The timer in the notifications and on the lock screen. Android counts by itself, so nothing has to run for it. */
object FocusNote {
    const val ID = 810001
    private const val CHANNEL = "focus"
    private val main = Handler(Looper.getMainLooper())
    private var state: FocusState? = null

    fun show(context: Context, next: FocusState?) {
        val app = context.applicationContext
        state = next
        main.removeCallbacksAndMessages(null)
        if (next != null && !next.countUp && next.pausedSec == null) {
            val left = next.end - System.currentTimeMillis()
            if (left > 0) main.postDelayed({ refresh(app) }, left + 200)
        }
        refresh(app)
    }

    /** While a sound plays, the same notification belongs to its service. */
    fun refresh(context: Context) {
        val notes = NotificationManagerCompat.from(context)
        if (state == null && !FocusSoundService.playing) return notes.cancel(ID)
        if (notes.areNotificationsEnabled()) {
            try {
                notes.notify(ID, build(context))
            } catch (_: SecurityException) {
                // The permission was taken back this very moment.
            }
        }
    }

    fun build(context: Context): Notification {
        val s = state
        context.getSystemService(NotificationManager::class.java).createNotificationChannel(
            NotificationChannel(CHANNEL, s?.label?.ifEmpty { null } ?: "Focus", NotificationManager.IMPORTANCE_LOW).apply { setShowBadge(false) },
        )
        val open = Intent(context, MainActivity::class.java).putExtra(MainActivity.PATH, "/focus")
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        val b = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_notify)
            .setColor(context.getColor(R.color.primary))
            .setContentIntent(PendingIntent.getActivity(context, ID, open, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT))
            .setCategory(NotificationCompat.CATEGORY_STOPWATCH)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .setOngoing(true).setOnlyAlertOnce(true).setSilent(true)
        if (s == null) return b.setContentTitle("Apogee").setShowWhen(false).build()
        b.setContentTitle(s.title).setSubText(s.label)
        val left = s.end - System.currentTimeMillis()
        when {
            s.pausedSec != null -> b.setShowWhen(false).setContentText("${s.paused}, ${DateUtils.formatElapsedTime(s.pausedSec)}")
            s.countUp -> b.setUsesChronometer(true).setWhen(s.start)
            left > 0 -> b.setUsesChronometer(true).setChronometerCountDown(true).setWhen(s.end).setTimeoutAfter(left + 1000)
            else -> b.setShowWhen(false).setContentText(s.over)
        }
        return b.build()
    }
}

/** Plays the sound somebody switched on for a focus session, also while the screen is off. */
class FocusSoundService : Service() {
    private var loop: Loop? = null
    private var name: String? = null

    override fun onBind(intent: Intent?) = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val wanted = intent?.getStringExtra(NAME)
        val volume = intent?.getFloatExtra(VOLUME, 0.6f) ?: 0.6f
        // Android asks for the notification first, whatever happens next.
        val type = if (Build.VERSION.SDK_INT >= 29) ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK else 0
        androidx.core.app.ServiceCompat.startForeground(this, FocusNote.ID, FocusNote.build(this), type)
        if (wanted == null) {
            fadeOut()
        } else if (wanted == name && loop != null) {
            loop?.ramp(volume)
        } else {
            loop?.release()
            name = wanted
            loop = Caf.load(this, wanted)?.let { Caf.track(it, AudioAttributes.USAGE_MEDIA, loop = true) }?.let(::Loop)
            loop?.start(volume) ?: fadeOut()
        }
        return START_NOT_STICKY
    }

    private fun fadeOut() {
        name = null
        val old = loop ?: return end()
        old.ramp(0f) { end() }
    }

    private fun end() {
        playing = false
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
        // A session that goes on without sound keeps its timer.
        Handler(Looper.getMainLooper()).postDelayed({ FocusNote.refresh(applicationContext) }, 300)
    }

    override fun onTaskRemoved(rootIntent: Intent?) = end()

    override fun onDestroy() {
        playing = false
        loop?.release()
        loop = null
        super.onDestroy()
    }

    companion object {
        private const val NAME = "name"
        private const val VOLUME = "volume"
        var playing = false
            private set

        fun play(context: Context, name: String?, volume: Float) {
            if (name == null && !playing) return
            val i = Intent(context, FocusSoundService::class.java).putExtra(NAME, name).putExtra(VOLUME, volume)
            try {
                if (name == null) {
                    context.startService(i)
                } else {
                    context.startForegroundService(i)
                    playing = true
                }
            } catch (_: IllegalStateException) {
                // Android starts no sound for an app that is not on screen.
                if (name == null) stop(context)
            }
        }

        fun stop(context: Context) {
            playing = false
            context.stopService(Intent(context, FocusSoundService::class.java))
        }
    }
}
