package app.apogee.apogee

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import java.nio.ByteBuffer

/** The samples of a sound file. */
class Pcm(val rate: Int, val samples: ShortArray)

/**
 * Reads the sounds both phones share (`assets/audio/`, mono IMA4 in a CAF file). Android has no player for them, and keeping a
 * second copy only for Android would make the app bigger.
 */
object Caf {
    private val steps = intArrayOf(
        7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107, 118, 130, 143,
        157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876, 963, 1060, 1166, 1282, 1411, 1552,
        1707, 1878, 2066, 2272, 2499, 2749, 3024, 3327, 3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487,
        12635, 13899, 15289, 16818, 18500, 20350, 22385, 24623, 27086, 29794, 32767,
    )
    private val moves = intArrayOf(-1, -1, -1, -1, 2, 4, 6, 8)

    fun load(context: Context, name: String): Pcm? = try {
        parse(context.assets.open("flutter_assets/assets/audio/$name.caf").use { it.readBytes() })
    } catch (_: java.io.IOException) {
        null
    }

    fun parse(file: ByteArray): Pcm? {
        val b = ByteBuffer.wrap(file) // Big endian, like the format.
        if (file.size < 8 || b.getInt() != tag("caff")) return null
        b.getInt()
        var rate = 0
        var skip = 0
        var valid = Int.MAX_VALUE
        var data: IntRange? = null
        while (b.remaining() >= 12) {
            val kind = b.getInt()
            val size = b.getLong()
            val start = b.position()
            // The last block may leave its size open.
            val end = if (size < 0 || size > file.size - start) file.size else start + size.toInt()
            when (kind) {
                tag("desc") -> {
                    rate = b.getDouble().toInt()
                    if (b.getInt() != tag("ima4")) return null
                }
                tag("pakt") -> {
                    b.getLong()
                    valid = b.getLong().toInt()
                    skip = b.getInt()
                }
                tag("data") -> data = start + 4 until end
            }
            b.position(end)
        }
        val all = decode(file, data ?: return null)
        return Pcm(rate, all.copyOfRange(skip.coerceIn(0, all.size), (skip.toLong() + valid).coerceAtMost(all.size.toLong()).toInt()))
    }

    private fun tag(s: String) = s.fold(0) { a, c -> (a shl 8) or c.code }

    /** Packets of 34 bytes: where the wave and the step size stand, then 64 samples of four bits. */
    private fun decode(file: ByteArray, at: IntRange): ShortArray {
        val packets = (at.last - at.first + 1) / 34
        val out = ShortArray(packets * 64)
        var wave = 0
        for (p in 0 until packets) {
            val start = at.first + p * 34
            val head = (file[start].toInt() shl 8) or (file[start + 1].toInt() and 0xFF)
            // The header has room for the upper nine bits only. The running value is better while both agree.
            val coarse = (head and 0xFF80).toShort().toInt()
            if (kotlin.math.abs(wave - coarse) > 127) wave = coarse
            var index = (head and 0x7F).coerceAtMost(88)
            for (i in 0 until 64) {
                val byte = file[start + 2 + i / 2].toInt()
                val n = if (i % 2 == 0) byte and 15 else (byte shr 4) and 15
                val step = steps[index]
                var move = step shr 3
                if (n and 4 != 0) move += step
                if (n and 2 != 0) move += step shr 1
                if (n and 1 != 0) move += step shr 2
                wave = (if (n and 8 != 0) wave - move else wave + move).coerceIn(-32768, 32767)
                index = (index + moves[n and 7]).coerceIn(0, 88)
                out[p * 64 + i] = wave.toShort()
            }
        }
        return out
    }

    /** The whole sound sits in memory, so a loop has no gap. */
    fun track(pcm: Pcm, usage: Int, loop: Boolean): AudioTrack? {
        val t = AudioTrack.Builder()
            .setAudioAttributes(AudioAttributes.Builder().setUsage(usage).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build())
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT).setSampleRate(pcm.rate).setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build(),
            )
            .setTransferMode(AudioTrack.MODE_STATIC)
            .setBufferSizeInBytes(pcm.samples.size * 2)
            .build()
        t.write(pcm.samples, 0, pcm.samples.size)
        if (t.state != AudioTrack.STATE_INITIALIZED) {
            t.release()
            return null
        }
        if (loop) t.setLoopPoints(0, pcm.samples.size, -1)
        return t
    }
}

/** Short effects. Quiet when the phone is on silent or vibrate. */
class SoundEffects(private val context: Context) {
    private val tracks = mutableMapOf<String, AudioTrack?>()
    private val main = Handler(Looper.getMainLooper())

    fun play(name: String) {
        if (context.getSystemService(AudioManager::class.java).ringerMode != AudioManager.RINGER_MODE_NORMAL) return
        val t = tracks.getOrPut(name) {
            Caf.load(context, "sfx_$name")?.let { Caf.track(it, AudioAttributes.USAGE_ASSISTANCE_SONIFICATION, loop = false) }
        } ?: return
        if (t.playState != AudioTrack.PLAYSTATE_STOPPED) t.stop()
        t.reloadStaticData()
        t.setVolume(0.5f)
        t.play()
        // A track that has played to its end still counts as playing until somebody stops it.
        main.removeCallbacksAndMessages(t)
        main.postAtTime({ t.stop() }, t, SystemClock.uptimeMillis() + t.bufferSizeInFrames * 1000L / t.sampleRate + 200)
    }

    fun release() {
        main.removeCallbacksAndMessages(null)
        tracks.values.forEach { it?.release() }
        tracks.clear()
    }
}

/** One endless sound with soft changes of volume. */
class Loop(private val track: AudioTrack) {
    private val main = Handler(Looper.getMainLooper())
    private var volume = 0f

    fun start(target: Float, ms: Long = 600) {
        track.setVolume(0f)
        track.play()
        ramp(target, ms)
    }

    fun ramp(target: Float, ms: Long = 600, then: () -> Unit = {}) {
        main.removeCallbacksAndMessages(null)
        val from = volume
        var step = 0
        main.post(object : Runnable {
            override fun run() {
                step++
                volume = from + (target - from) * step / 20
                track.setVolume(volume)
                if (step < 20) main.postDelayed(this, ms / 20) else then()
            }
        })
    }

    fun release() {
        main.removeCallbacksAndMessages(null)
        track.release()
    }
}
