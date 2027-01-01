package app.apogee.apogee

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
import androidx.core.graphics.drawable.toBitmap
import java.io.ByteArrayOutputStream

/**
 * How long chosen apps were on screen, read from the usage statistics Android keeps anyway. The sums are made in Dart
 * (`lib/domain/screentime/usage.dart`). Which apps belong to a group stays in this file's own storage: it is in no export, and
 * the laptop never sees it.
 */
class Usage(private val context: Context) {
    private val manager = context.getSystemService(UsageStatsManager::class.java)
    private val store = context.getSharedPreferences("usage", Context.MODE_PRIVATE)

    val allowed: Boolean
        get() {
            val ops = context.getSystemService(AppOpsManager::class.java)
            val (op, uid, name) = Triple(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName)
            @Suppress("DEPRECATION")
            val mode = if (Build.VERSION.SDK_INT >= 29) ops.unsafeCheckOpNoThrow(op, uid, name) else ops.checkOpNoThrow(op, uid, name)
            return mode == AppOpsManager.MODE_ALLOWED
        }

    /** The switch for Apogee where the phone has such a page, otherwise the list of all apps. */
    val settings get() = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS, Uri.fromParts("package", context.packageName, null))
    val allSettings get() = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)

    var chosen: String?
        get() = store.getString("chosen", null)
        set(v) = store.edit().putString("chosen", v).apply()

    /** Every app with an icon in the launcher, the most used of the last week first. */
    fun apps(): List<Map<String, Any>> {
        val now = System.currentTimeMillis()
        val packages = context.packageManager
        val used = if (allowed) manager.queryAndAggregateUsageStats(now - 7 * 86_400_000L, now) else emptyMap()
        return packages.queryIntentActivities(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER), 0)
            .map { it.activityInfo }.distinctBy { it.packageName }.filter { it.packageName != context.packageName }
            .map { Triple(it, it.applicationInfo.loadLabel(packages).toString(), used[it.packageName]?.totalTimeInForeground ?: 0L) }
            .sortedWith(compareByDescending<Triple<*, String, Long>> { it.third / 60_000 }.thenBy { it.second.lowercase() })
            .map { (app, name, _) ->
                val png = ByteArrayOutputStream()
                app.applicationInfo.loadIcon(packages).toBitmap(ICON, ICON).compress(Bitmap.CompressFormat.PNG, 100, png)
                mapOf("id" to app.packageName, "name" to name, "icon" to png.toByteArray())
            }
    }

    /** When pages of these apps came and went since [from]: kind, time and page, side by side. */
    fun events(from: Long, apps: Set<String>): Map<String, Any> {
        val kinds = ArrayList<Int>()
        val times = ArrayList<Long>()
        val pages = ArrayList<Int>()
        val names = LinkedHashMap<String, Int>()
        val all = manager.queryEvents(from, System.currentTimeMillis())
        val e = UsageEvents.Event()
        while (all != null && all.getNextEvent(e)) {
            val kind = when (e.eventType) {
                RESUMED -> 1
                PAUSED, STOPPED -> 0
                SCREEN_OFF, SHUTDOWN -> 2
                STARTUP -> 3
                else -> continue
            }
            val page = if (kind > 1) "" else if (e.packageName in apps) "${e.packageName}/${e.className}" else continue
            kinds += kind
            times += e.timeStamp
            pages += names.getOrPut(page) { names.size }
        }
        return mapOf("kinds" to kinds.toIntArray(), "times" to times.toLongArray(), "pages" to pages.toIntArray(), "names" to names.keys.toList())
    }

    private companion object {
        const val ICON = 96

        // The names of these numbers came with later versions of Android, the numbers did not change.
        const val RESUMED = 1
        const val PAUSED = 2
        const val SCREEN_OFF = 16
        const val STOPPED = 23
        const val SHUTDOWN = 26
        const val STARTUP = 27
    }
}
