package app.snapwit.game

import android.media.AudioAttributes
import android.media.SoundPool
import android.preference.PreferenceManager
import android.util.Base64
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.KeyFactory
import java.security.Signature
import java.security.spec.X509EncodedKeySpec

class MainActivity : FlutterActivity() {
    private var pool: SoundPool? = null
    private val sounds = HashMap<String, Int>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "snapwit/native").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "verify" -> result.success(
                        verify(call.argument("key")!!, call.argument("data")!!, call.argument("sig")!!)
                    )
                    "tcfPurposes" -> result.success(tcfPurposes())
                    "loadSounds" -> {
                        loadSounds(call.arguments<List<String>>().orEmpty())
                        result.success(null)
                    }
                    "play" -> {
                        sounds[call.argument<String>("name")]?.let {
                            pool?.play(it, 1f, 1f, 1, 0, (call.argument<Double>("rate") ?: 1.0).toFloat())
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("native", e.message, null)
            }
        }
    }

    /** Google Play signs purchase JSON with SHA1withRSA; the public key is in Play Console. */
    private fun verify(key: String, data: String, sig: String): Boolean {
        val pub = KeyFactory.getInstance("RSA").generatePublic(X509EncodedKeySpec(Base64.decode(key, Base64.DEFAULT)))
        return Signature.getInstance("SHA1withRSA").run {
            initVerify(pub)
            update(data.toByteArray())
            verify(Base64.decode(sig, Base64.DEFAULT))
        }
    }

    /** IAB TCF keys live in the default shared preferences by specification. */
    @Suppress("DEPRECATION")
    private fun tcfPurposes(): String? {
        val p = PreferenceManager.getDefaultSharedPreferences(this)
        if (p.getInt("IABTCF_gdprApplies", 0) != 1) return null
        return p.getString("IABTCF_PurposeConsents", "").orEmpty()
    }

    private fun loadSounds(names: List<String>) {
        if (pool != null) return
        pool = SoundPool.Builder().setMaxStreams(6).setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
        ).build()
        val loader = FlutterInjector.instance().flutterLoader()
        for (n in names) {
            assets.openFd(loader.getLookupKeyForAsset("assets/sfx/$n.ogg")).use { sounds[n] = pool!!.load(it, 1) }
        }
    }

    override fun onDestroy() {
        pool?.release()
        pool = null
        super.onDestroy()
    }
}
