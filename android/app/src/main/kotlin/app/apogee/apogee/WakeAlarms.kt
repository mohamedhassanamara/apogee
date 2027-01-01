package app.apogee.apogee

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationManagerCompat
import org.json.JSONArray
import org.json.JSONObject
import java.time.DayOfWeek
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import java.time.ZonedDateTime

/** One wake alarm: once at [at], or every week on [days] (1 is Monday) at [minute]. */
class WakeAlarm(val id: String, val minute: Int, val days: List<Int>, val at: Long?) {
    /** The next time it should ring after [now], null when it is over. */
    fun next(now: Long, zone: ZoneId): Long? {
        if (at != null) return at.takeIf { it > now }
        val today: LocalDate = java.time.Instant.ofEpochMilli(now).atZone(zone).toLocalDate()
        // Eight days: this weekday may already be over.
        return (0L..7L).asSequence().map { today.plusDays(it) }
            .filter { it.dayOfWeek in days.map(DayOfWeek::of) }
            .map { ZonedDateTime.of(it, LocalTime.of(minute / 60, minute % 60), zone).toInstant().toEpochMilli() }
            .firstOrNull { it > now }
    }

    fun toJson(): JSONObject = JSONObject().put("id", id).put("minute", minute).put("days", JSONArray(days)).put("at", at ?: JSONObject.NULL)

    companion object {
        fun of(j: JSONObject): WakeAlarm {
            val d = j.optJSONArray("days") ?: JSONArray()
            return WakeAlarm(j.getString("id"), j.optInt("minute", 420), List(d.length()) { d.getInt(it) }, if (j.isNull("at")) null else j.getLong("at"))
        }
    }
}

/**
 * Wake alarms through the alarm clock of Android. They ring on silent, in deep sleep and after a restart.
 * Everything is kept in the storage that is readable before the first unlock.
 */
class WakeAlarms(context: Context) {
    private val context = context.applicationContext
    private val store = this.context.createDeviceProtectedStorageContext().getSharedPreferences("wake", Context.MODE_PRIVATE)
    private val manager = this.context.getSystemService(AlarmManager::class.java)

    val mayNotify get() = NotificationManagerCompat.from(context).areNotificationsEnabled()
    val mayBeExact get() = Build.VERSION.SDK_INT < 31 || manager.canScheduleExactAlarms()

    /** An alarm nobody can see cannot be stopped, so notifications are part of the access. */
    val access get() = if (mayNotify && mayBeExact) "granted" else if (store.getBoolean(ASKED, false)) "denied" else "unknown"
    fun asked() = store.edit().putBoolean(ASKED, true).apply()

    val title get() = store.getString("title", null) ?: "Apogee"
    val stop get() = store.getString("stop", null) ?: "Stop"
    val checkTitle get() = store.getString("checkTitle", null) ?: title
    val check get() = store.getBoolean("check", false)

    val pendingCheck: Long?
        get() = store.getLong(CHECK_AT, 0).takeIf { it > 0 && System.currentTimeMillis() - it < CHECK_OPEN }

    private fun alarms() = JSONArray(store.getString("alarms", "[]")).let { a -> List(a.length()) { WakeAlarm.of(a.getJSONObject(it)) } }

    fun replace(m: Map<*, *>): Boolean {
        alarms().forEach { manager.cancel(ring(it.id)) }
        val wanted = (m["alarms"] as? List<*> ?: emptyList<Any>()).filterIsInstance<Map<*, *>>().map { a ->
            WakeAlarm(
                a["id"] as? String ?: "wake", (a["minute"] as? Number)?.toInt() ?: 420,
                (a["days"] as? List<*> ?: emptyList<Any>()).mapNotNull { (it as? Number)?.toInt() }, (a["at"] as? Number)?.toLong(),
            )
        }
        val check = m["wakeCheck"] == true
        store.edit()
            .putString("alarms", JSONArray(wanted.map { it.toJson() }).toString())
            .putString("title", m["title"] as? String)
            .putString("stop", m["stop"] as? String)
            .putString("checkTitle", m["checkTitle"] as? String)
            .putBoolean("check", check)
            .apply()
        if (!check) checkDone()
        return arm()
    }

    /** Hands the next time of every alarm to Android. The same call twice changes nothing. */
    fun arm(): Boolean {
        val now = System.currentTimeMillis()
        val again = store.getLong(AGAIN_AT, 0)
        val due = alarms().mapNotNull { a -> a.next(now, ZoneId.systemDefault())?.let { a.id to it } } +
            (if (again > now) listOf(CHECK to again) else emptyList())
        if (due.isEmpty()) return true
        if (!mayBeExact) return false
        return try {
            due.forEach { (id, at) -> manager.setAlarmClock(AlarmManager.AlarmClockInfo(at, show()), ring(id)) }
            true
        } catch (_: SecurityException) {
            false
        }
    }

    /** Stopped or left unanswered. With a check it rings again after five minutes, twice at most, so it always ends. */
    fun stopped(id: String) {
        if (!check) return
        val count = if (id == CHECK) store.getInt(CHECK_COUNT, 0) + 1 else 0
        if (count > REPEATS) return checkDone()
        val now = System.currentTimeMillis()
        val edit = store.edit().putInt(CHECK_COUNT, count).putLong(CHECK_AT, now)
        if (count < REPEATS) edit.putLong(AGAIN_AT, now + CHECK_DELAY) else edit.remove(AGAIN_AT)
        edit.apply()
        arm()
    }

    fun checkDone() {
        store.edit().remove(CHECK_AT).remove(CHECK_COUNT).remove(AGAIN_AT).apply()
        manager.cancel(ring(CHECK))
    }

    private fun ring(id: String): PendingIntent = PendingIntent.getBroadcast(
        context, 0, Intent(context, AlarmReceiver::class.java).setData(Uri.fromParts("wake", id, null)),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    /** What the clock symbol in the quick settings opens. */
    private fun show(): PendingIntent = PendingIntent.getActivity(
        context, 1, Intent(context, MainActivity::class.java).putExtra(MainActivity.PATH, "/sleep"),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    companion object {
        const val CHECK = "wake-check"
        private const val ASKED = "asked"
        private const val CHECK_AT = "checkAt"
        private const val CHECK_COUNT = "checkCount"
        private const val AGAIN_AT = "againAt"
        private const val CHECK_DELAY = 5 * 60_000L
        private const val CHECK_OPEN = 30 * 60_000L
        private const val REPEATS = 2
    }
}

/** An alarm is due. */
class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.data?.schemeSpecificPart ?: return
        AlarmService.ring(context, id)
        WakeAlarms(context).arm() // Next week.
    }
}

/** Android forgets alarms when the phone restarts, and a new time or time zone moves them. */
class AlarmRestorer : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        WakeAlarms(context).arm()
        Widgets.refresh(context)
    }
}
