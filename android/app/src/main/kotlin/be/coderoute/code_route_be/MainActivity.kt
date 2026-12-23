package be.coderoute.code_route_be

import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import java.util.UUID

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    private val channelName = "be.coderoute.quiz/tts"
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingSpeech: Pair<String, String>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speak" -> {
                        val text = call.argument<String>("text")?.trim().orEmpty()
                        val lang = call.argument<String>("lang") ?: "fr-BE"
                        if (text.isNotEmpty()) {
                            speak(text, lang)
                        }
                        result.success(null)
                    }

                    "stop" -> {
                        pendingSpeech = null
                        tts?.stop()
                        result.success(null)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun speak(text: String, lang: String) {
        val engine = tts
        if (engine == null) {
            pendingSpeech = text to lang
            tts = TextToSpeech(applicationContext, this)
            return
        }
        if (!ttsReady) {
            pendingSpeech = text to lang
            return
        }
        engine.language = Locale.forLanguageTag(lang)
        engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, UUID.randomUUID().toString())
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            ttsReady = true
            val pending = pendingSpeech
            pendingSpeech = null
            if (pending != null) {
                speak(pending.first, pending.second)
            }
        } else {
            ttsReady = false
            pendingSpeech = null
        }
    }

    override fun onDestroy() {
        pendingSpeech = null
        tts?.stop()
        tts?.shutdown()
        tts = null
        ttsReady = false
        super.onDestroy()
    }
}
