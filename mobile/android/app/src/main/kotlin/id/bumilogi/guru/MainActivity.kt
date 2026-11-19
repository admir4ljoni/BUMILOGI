package id.bumilogi.guru

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Opens a web page (the privacy policy and terms) in the phone's browser.
    // ponytail: our own channel instead of the url_launcher package; switch if we need more than plain links.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bumilogi/browser").setMethodCallHandler { call, result ->
            try {
                startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(call.arguments as String)))
                result.success(true)
            } catch (e: Exception) {
                result.success(false) // no browser installed
            }
        }
    }
}
