package app.apogee.apogee

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

/** A fragment activity, because the fingerprint question needs one. */
class MainActivity : FlutterFragmentActivity() {
    private var device: DeviceChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        device = DeviceChannel(this, flutterEngine.dartExecutor.binaryMessenger).also { it.keep(intent) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        device?.close()
        device = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        device?.opened(intent)
    }

    override fun onPause() {
        super.onPause()
        device?.paused()
    }

    override fun onResume() {
        super.onResume()
        device?.resumed()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == DeviceChannel.ALARM_NOTES) device?.notesAnswered()
    }

    companion object {
        const val PATH = "app.apogee.path"
    }
}
