package io.theglorysaint.flutter_ua

import kotlin.test.Test
import kotlin.test.assertEquals

/*
 * Unit tests for the pure helper functions of the plugin.
 *
 * Run them from `example/android/` with `./gradlew :flutter_ua:testDebugUnitTest`
 * after building the example app once (`flutter build apk --config-only`).
 */
internal class FlutterUserAgentPluginTest {
    @Test
    fun deviceName_prefixesManufacturer() {
        assertEquals("samsung SM-S938B", FlutterUserAgentPlugin.deviceName("samsung", "SM-S938B"))
        assertEquals("HUAWEI P60 Pro", FlutterUserAgentPlugin.deviceName("HUAWEI", "P60 Pro"))
    }

    @Test
    fun deviceName_doesNotRepeatManufacturer() {
        assertEquals("Google Pixel 10", FlutterUserAgentPlugin.deviceName("Google", "Google Pixel 10"))
        assertEquals("OnePlus 13", FlutterUserAgentPlugin.deviceName("oneplus", "OnePlus 13"))
    }

    @Test
    fun deviceName_handlesMissingParts() {
        assertEquals("Pixel 10", FlutterUserAgentPlugin.deviceName("", "Pixel 10"))
        assertEquals("Google", FlutterUserAgentPlugin.deviceName("Google", "  "))
        assertEquals("", FlutterUserAgentPlugin.deviceName(" ", ""))
        assertEquals("Google Pixel 10", FlutterUserAgentPlugin.deviceName(" Google ", " Pixel 10 "))
    }

    @Test
    fun shortPackageName_returnsLastSegment() {
        assertEquals("app", FlutterUserAgentPlugin.shortPackageName("com.example.app"))
        assertEquals("app", FlutterUserAgentPlugin.shortPackageName("app"))
    }

    @Test
    fun packageUserAgent_matchesLegacyFormat() {
        assertEquals(
            "app/1.2.3.45 Dalvik/2.1.0 (Linux; U; Android 16; Pixel 10)",
            FlutterUserAgentPlugin.packageUserAgent("app", "1.2.3", "45", "Dalvik/2.1.0 (Linux; U; Android 16; Pixel 10)"),
        )
    }
}
