package io.theglorysaint.flutter_ua

import android.content.Context
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import android.webkit.WebSettings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import java.util.Locale

/** Collects the user agents and device metadata on Android. */
class FlutterUserAgentPlugin :
    FlutterPlugin,
    UserAgentHostApi {
    private var applicationContext: Context? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        UserAgentHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        UserAgentHostApi.setUp(binding.binaryMessenger, null)
        applicationContext = null
    }

    // Runs on the main thread (the generated handler uses Dispatchers.Main), which
    // WebSettings.getDefaultUserAgent is safe to be called from.
    override suspend fun getUserAgentData(): UserAgentData {
        val context = applicationContext
            ?: throw FlutterError("no_context", "flutter_ua is not attached to a Flutter engine.", null)
        return collect(context)
    }

    private fun collect(context: Context): UserAgentData {
        val packageName = context.packageName
        val shortPackageName = shortPackageName(packageName)
        val packageInfo = packageInfo(context, packageName)
        val applicationVersion = packageInfo?.versionName.orEmpty()
        val buildNumber = packageInfo?.let(::versionCode)?.toString().orEmpty()
        val applicationName = context.applicationInfo.loadLabel(context.packageManager).toString()

        val manufacturer = Build.MANUFACTURER.orEmpty().trim()
        val model = Build.MODEL.orEmpty().trim()
        val userAgent = System.getProperty("http.agent").orEmpty()

        return UserAgentData(
            userAgent = userAgent,
            webViewUserAgent = webViewUserAgent(context),
            // Like 1.x: without package info there is no version to prefix with.
            packageUserAgent = if (packageInfo == null) {
                userAgent
            } else {
                packageUserAgent(shortPackageName, applicationVersion, buildNumber, userAgent)
            },
            systemName = "Android",
            systemVersion = Build.VERSION.RELEASE.orEmpty(),
            applicationName = applicationName,
            applicationVersion = applicationVersion,
            buildNumber = buildNumber,
            deviceName = deviceName(manufacturer, model),
            android = AndroidPlatformData(
                packageName = packageName,
                shortPackageName = shortPackageName,
                manufacturer = manufacturer,
                model = model,
                sdkInt = Build.VERSION.SDK_INT.toLong(),
            ),
            ios = null,
        )
    }

    private fun packageInfo(context: Context, packageName: String): PackageInfo? =
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                context.packageManager.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                context.packageManager.getPackageInfo(packageName, 0)
            }
        } catch (e: PackageManager.NameNotFoundException) {
            Log.w(TAG, "Package info for $packageName not found.", e)
            null
        }

    private fun versionCode(info: PackageInfo): Long =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            @Suppress("DEPRECATION")
            info.versionCode.toLong()
        }

    /**
     * Returns the default WebView user agent, or null if no WebView implementation is available
     * (for example while the WebView package is being updated or on devices without one).
     */
    private fun webViewUserAgent(context: Context): String? =
        try {
            WebSettings.getDefaultUserAgent(context)
        } catch (e: Exception) {
            Log.w(TAG, "Could not read the WebView user agent.", e)
            null
        }

    internal companion object {
        private const val TAG = "flutter_ua"

        /** Returns the last segment of [packageName], for example `app` for `com.example.app`. */
        fun shortPackageName(packageName: String): String = packageName.substringAfterLast('.')

        /**
         * Combines manufacturer and model, without repeating the manufacturer when the model
         * already starts with it (for example `Google Pixel 10`, but `SM-S938B` stays prefixed:
         * `samsung SM-S938B`).
         */
        fun deviceName(manufacturer: String, model: String): String {
            val trimmedManufacturer = manufacturer.trim()
            val trimmedModel = model.trim()
            return when {
                trimmedModel.isEmpty() -> trimmedManufacturer
                trimmedManufacturer.isEmpty() -> trimmedModel
                trimmedModel.lowercase(Locale.ROOT).startsWith(trimmedManufacturer.lowercase(Locale.ROOT)) -> trimmedModel
                else -> "$trimmedManufacturer $trimmedModel"
            }
        }

        /** Builds `<app>/<version>.<build> <userAgent>`, matching the format of 1.x. */
        fun packageUserAgent(
            shortPackageName: String,
            applicationVersion: String,
            buildNumber: String,
            userAgent: String,
        ): String = "$shortPackageName/$applicationVersion.$buildNumber $userAgent"
    }
}
