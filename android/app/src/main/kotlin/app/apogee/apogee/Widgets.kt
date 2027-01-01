package app.apogee.apogee

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.UserManager
import android.util.AtomicFile
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject
import java.io.File
import java.io.IOException
import java.util.UUID

/**
 * What the app prepared for the widgets (`lib/app/widget_service.dart`) and the taps on habits that wait for the app.
 * Widgets never open the database.
 */
class WidgetStore(private val context: Context) {
    private val snapshot = AtomicFile(File(context.filesDir, "widgets.json"))
    private val inbox = AtomicFile(File(context.filesDir, "taps.json"))

    fun write(json: String) = synchronized(LOCK) { snapshot.put(json) }

    /** The snapshot with the taps the app has not seen yet already in it. */
    fun read(): JSONObject? = synchronized(LOCK) {
        val s = try {
            JSONObject(snapshot.text() ?: return null)
        } catch (_: JSONException) {
            return null
        }
        val days = s.optJSONArray("days").objects()
        for (t in pending().objects()) {
            days.filter { it.optString("day") == t.optString("day") }
                .flatMap { it.optJSONArray("habits").objects() }
                .filter { it.optString("id") == t.optString("habit") }
                .forEach { it.put("done", t.optBoolean("on")) }
        }
        s
    }

    val taps: String get() = synchronized(LOCK) { pending().toString() }

    fun tap(habit: String, day: String, on: Boolean) = change { all ->
        // Only the last tap on a habit matters.
        all.filterNot { it.optString("habit") == habit && it.optString("day") == day } + JSONObject()
            .put("op", UUID.randomUUID().toString()).put("habit", habit).put("day", day).put("on", on).put("at", System.currentTimeMillis())
    }

    fun forget(ops: List<String>) = change { all -> all.filterNot { it.optString("op") in ops } }

    private fun change(f: (List<JSONObject>) -> List<JSONObject>) = synchronized(LOCK) {
        inbox.put(JSONArray(f(pending().objects())).toString())
    }

    private fun pending() = try {
        JSONArray(inbox.text() ?: "[]")
    } catch (_: JSONException) {
        JSONArray()
    }

    private fun AtomicFile.text(): String? = try {
        readFully().toString(Charsets.UTF_8)
    } catch (_: IOException) {
        null
    }

    private fun AtomicFile.put(text: String) {
        val out = startWrite()
        try {
            out.write(text.toByteArray())
            finishWrite(out)
        } catch (e: IOException) {
            failWrite(out)
            throw e
        }
    }

    private companion object {
        val LOCK = Any()
    }
}

private fun JSONArray?.objects(): List<JSONObject> = if (this == null) emptyList() else List(length()) { getJSONObject(it) }

/** One moment in time, as the widgets see it. */
private class Look(val snapshot: JSONObject?, val now: Long) {
    /** Null when the app was not opened for two days. Then nothing is claimed about today. */
    val day = snapshot?.optJSONArray("days").objects().firstOrNull { it.optLong("from") <= now && now < it.optLong("to") }
    val first = day != null && day === snapshot?.optJSONArray("days").objects().firstOrNull()
    val hidden = snapshot?.optBoolean("hidden") ?: false
    val moment = day?.optJSONArray("moments").objects().let { all -> all.lastOrNull { it.optLong("at") <= now } ?: all.firstOrNull() }
    val list = day?.optJSONArray("list").objects().filter { it.isNull("end") || it.optLong("end") > now }

    /** First what can be kept right here, then what fills itself, then what is done. */
    val habits = day?.optJSONArray("habits").objects().sortedBy { if (it.optBoolean("done")) 2 else if (it.optBoolean("tap")) 0 else 1 }
    val kept = habits.count { it.optBoolean("done") }

    fun text(key: String) = snapshot?.optJSONObject("texts")?.optString(key).orEmpty()

    /** When something changes by itself. */
    val next: Long?
        get() = snapshot?.optJSONArray("days").objects().flatMap { d ->
            listOf(d.optLong("from"), d.optLong("to")) + d.optJSONArray("moments").objects().map { it.optLong("at") } +
                d.optJSONArray("list").objects().filterNot { it.isNull("end") }.map { it.optLong("end") }
        }.filter { it > now }.minOrNull()
}

object Widgets {
    private val all = listOf(NextWidget::class.java, TodayWidget::class.java, HabitsWidget::class.java, StreakWidget::class.java)

    /** Draws every widget that is on the home screen again and asks to be woken at the next change. */
    fun refresh(context: Context) {
        // Before the first unlock nobody sees a home screen, and the files cannot be read.
        if (!context.getSystemService(UserManager::class.java).isUserUnlocked) return
        val manager = AppWidgetManager.getInstance(context) ?: return
        val used = all.map { it to manager.getAppWidgetIds(ComponentName(context, it)) }.filter { it.second.isNotEmpty() }
        val alarms = context.getSystemService(AlarmManager::class.java)
        if (used.isEmpty()) return alarms.cancel(tick(context))
        val look = Look(WidgetStore(context).read(), System.currentTimeMillis())
        for ((type, ids) in used) for (id in ids) manager.updateAppWidget(id, draw(context, type, look, manager.getAppWidgetOptions(id)))
        // Without waking the phone: a widget only has to be right when somebody looks at it.
        val at = look.next ?: return alarms.cancel(tick(context))
        if (Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()) {
            alarms.setExact(AlarmManager.RTC, at, tick(context))
        } else {
            alarms.setWindow(AlarmManager.RTC, at, 10 * 60_000L, tick(context))
        }
    }

    private fun tick(context: Context) = PendingIntent.getBroadcast(
        context, 0, Intent(context, WidgetReceiver::class.java).setAction(WidgetReceiver.TICK),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    private fun draw(context: Context, type: Class<*>, look: Look, size: Bundle): RemoteViews {
        // Upright, a widget is as wide as the smallest and as high as the largest measure.
        val wide = size.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH).let { if (it > 0) it else if (type == TodayWidget::class.java) 250 else 150 }
        val high = size.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT).let { if (it > 0) it else 150 }
        return with(Painter(context, look, wide, high - 28)) {
            when (type) {
                NextWidget::class.java -> next()
                TodayWidget::class.java -> today()
                HabitsWidget::class.java -> habits()
                else -> streak()
            }
        }
    }
}

private class Painter(val context: Context, val look: Look, val wide: Int, val high: Int) {
    private fun views(layout: Int) = RemoteViews(context.packageName, layout)

    /** Looked up where the widget is drawn, so it follows light and dark by itself. */
    private fun RemoteViews.color(id: Int, method: String, color: Int) =
        if (Build.VERSION.SDK_INT >= 31) setColor(id, method, color) else setInt(id, method, context.getColor(color))

    private fun RemoteViews.opens(path: String) = setOnClickPendingIntent(
        android.R.id.background,
        PendingIntent.getActivity(
            context, 2,
            // The action only keeps the pages apart. An address would be taken for a link by Flutter.
            Intent(context, MainActivity::class.java).setAction("app.apogee.open:$path").putExtra(MainActivity.PATH, path)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        ),
    )

    private val empty
        get() = if (look.hidden && look.day != null) look.text("locked") else look.text("open").ifEmpty { context.getString(R.string.widget_empty) }

    /** The home screen keeps the old views and only repeats these calls on them, so what was hidden must be shown again. */
    private fun RemoteViews.show(vararg ids: Int) {
        ids.forEach { setViewVisibility(it, View.VISIBLE) }
        setViewVisibility(R.id.note, View.GONE)
    }

    /** Only a sentence, and nothing else of the layout. */
    private fun RemoteViews.note(text: String, vararg gone: Int): RemoteViews {
        gone.forEach { setViewVisibility(it, View.GONE) }
        setViewVisibility(R.id.note, View.VISIBLE)
        setTextViewText(R.id.note, text)
        return this
    }

    fun next() = views(R.layout.widget_next).apply {
        val m = look.moment.takeUnless { look.hidden }
        opens(m?.optString("path") ?: "/today")
        show(R.id.head, R.id.title)
        if (m == null) return note(empty, R.id.head, R.id.title, R.id.detail)
        setImageViewResource(R.id.icon, WidgetIcons.kinds[m.optString("kind")] ?: R.drawable.ic_w_circle)
        setTextViewText(R.id.label, m.optString("label"))
        setTextViewText(R.id.title, m.optString("title"))
        setInt(R.id.title, "setMaxLines", ((high - 40) / 24).coerceIn(1, 4))
        setTextViewText(R.id.detail, m.optString("detail"))
        setViewVisibility(R.id.detail, if (m.optString("detail").isEmpty()) View.GONE else View.VISIBLE)
    }

    fun today() = views(R.layout.widget_today).apply {
        opens("/today")
        show(R.id.top, R.id.rows, R.id.habits)
        val day = look.day ?: return note(empty, R.id.top, R.id.rows, R.id.habits)
        setTextViewText(R.id.head, look.text("today"))
        count(R.id.goalsBox, R.id.goals, day.optInt("done"), day.optInt("total"), "priorities")
        count(R.id.keptBox, R.id.kept, look.kept, look.habits.size, "habits")
        if (look.hidden) return note(empty, R.id.rows, R.id.habits)
        val room = high - 30
        // A high widget also offers the habits.
        val lines = if (room >= 220 && look.habits.isNotEmpty()) ((room - 6 - 88) / 28).coerceAtMost(6) else room / 28
        removeAllViews(R.id.rows)
        removeAllViews(R.id.habits)
        val shown = look.list.take(lines.coerceIn(1, 12))
        for (x in shown) addView(R.id.rows, views(R.layout.widget_item).apply {
            setTextViewText(R.id.time, x.optString("time"))
            setTextViewText(R.id.title, x.optString("title"))
        })
        val left = room - 6 - shown.size * 28
        if (shown.isEmpty()) {
            if (left < 132 || look.habits.isEmpty()) return note(look.text("free"), R.id.rows, R.id.habits)
            addView(R.id.rows, views(R.layout.widget_item).apply {
                setViewVisibility(R.id.time, View.GONE)
                setTextViewText(R.id.title, look.text("free"))
            })
        }
        if (left >= 88) fill(R.id.habits, (left - if (shown.isEmpty()) 28 else 0) / 44)
    }

    private fun RemoteViews.count(box: Int, id: Int, n: Int, of: Int, name: String) {
        setTextViewText(id, "$n/$of")
        setContentDescription(box, "$n/$of ${look.text(name)}")
    }

    fun habits() = views(R.layout.widget_habits).apply {
        opens("/today")
        show(R.id.top, R.id.rows, R.id.kept)
        setViewVisibility(R.id.big, View.GONE)
        if (look.day == null) return note(empty, R.id.top, R.id.rows)
        if (look.habits.isEmpty()) return note(look.text("noHabits"), R.id.top, R.id.rows)
        setTextViewText(R.id.head, look.text("habits"))
        setTextViewText(R.id.kept, "${look.kept}/${look.habits.size}")
        setContentDescription(R.id.kept, "${look.kept}/${look.habits.size} ${look.text("kept")}")
        if (look.hidden) {
            setViewVisibility(R.id.rows, View.GONE)
            setViewVisibility(R.id.kept, View.GONE)
            setViewVisibility(R.id.big, View.VISIBLE)
            setTextViewText(R.id.big, "${look.kept}/${look.habits.size}")
            setContentDescription(R.id.big, "${look.kept}/${look.habits.size} ${look.text("kept")}")
        } else {
            removeAllViews(R.id.rows)
            fill(R.id.rows, (high - 20) / 44)
        }
    }

    /** One column, or two when there is room. */
    private fun RemoteViews.fill(into: Int, rows: Int) {
        val columns = if (wide >= 230) 2 else 1
        for (line in look.habits.take(rows.coerceIn(1, 6) * columns).chunked(columns)) {
            if (columns == 1) {
                addView(into, habit(line[0]))
            } else {
                addView(into, views(R.layout.widget_pair).apply {
                    addView(R.id.first, habit(line[0]))
                    line.getOrNull(1)?.let { addView(R.id.second, habit(it)) }
                })
            }
        }
    }

    private fun habit(h: JSONObject) = views(R.layout.widget_habit).apply {
        val done = h.optBoolean("done")
        val title = h.optString("title")
        setImageViewResource(R.id.icon, if (done) R.drawable.ic_w_circle_check else WidgetIcons.habits[h.optString("icon")] ?: R.drawable.ic_w_circle)
        color(R.id.icon, "setColorFilter", if (done) R.color.successText else AREAS[(h.optInt("color", 1) - 1).coerceAtLeast(0) % AREAS.size])
        setTextViewText(R.id.title, title)
        color(R.id.title, "setTextColor", if (done) R.color.textMuted else R.color.text)
        if (!h.optBoolean("tap")) return@apply
        setContentDescription(R.id.row, look.text(if (done) "undo" else "keep").replace("{title}", title))
        setOnClickPendingIntent(R.id.row, WidgetReceiver.tap(context, h.optString("id"), look.day!!.optString("day"), !done))
    }

    fun streak() = views(R.layout.widget_streak).apply {
        opens("/station")
        show(R.id.flame, R.id.days)
        val s = look.snapshot ?: return note(empty, R.id.flame, R.id.number, R.id.days, R.id.state)
        val n = s.optInt("streak")
        setTextViewText(R.id.number, "$n")
        setViewVisibility(R.id.number, if (n > 0) View.VISIBLE else View.GONE)
        setTextViewText(R.id.days, look.text("days"))
        setTextViewText(R.id.state, look.text(if (s.optBoolean("secured")) "secured" else "notYet"))
        // Only the day the app last saw is known.
        setViewVisibility(R.id.state, if (look.first) View.VISIBLE else View.GONE)
    }

    private companion object {
        val AREAS = listOf(
            R.color.area1, R.color.area2, R.color.area3, R.color.area4, R.color.area5, R.color.area6, R.color.area7, R.color.area8,
        )
    }
}

sealed class ApogeeWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) = Widgets.refresh(context)
    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, size: Bundle) = Widgets.refresh(context)
    override fun onDisabled(context: Context) = Widgets.refresh(context)
}

class NextWidget : ApogeeWidget()
class TodayWidget : ApogeeWidget()
class HabitsWidget : ApogeeWidget()
class StreakWidget : ApogeeWidget()

/** A tap on a habit, or a moment at which a widget changes by itself. */
class WidgetReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val (habit, day) = intent.getStringExtra("habit") to intent.getStringExtra("day")
        if (intent.action != TICK && habit != null && day != null) WidgetStore(context).tap(habit, day, intent.getBooleanExtra("on", true))
        Widgets.refresh(context)
    }

    companion object {
        const val TICK = "app.apogee.widget.TICK"

        fun tap(context: Context, habit: String, day: String, on: Boolean): PendingIntent = PendingIntent.getBroadcast(
            context, 0,
            Intent(context, WidgetReceiver::class.java).setData(Uri.fromParts("habit", "$habit/$day", null))
                .putExtra("habit", habit).putExtra("day", day).putExtra("on", on),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }
}
