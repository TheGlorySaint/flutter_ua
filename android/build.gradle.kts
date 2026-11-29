group = "io.theglorysaint.flutter_ua"
version = "2.0.0"

buildscript {
    val kotlinVersion = "2.4.20"
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:9.3.1")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Kotlin is compiled by AGP 9's built-in Kotlin support, so the Kotlin Gradle
// plugin (`kotlin-android`) is intentionally not applied.
plugins {
    id("com.android.library")
}

android {
    namespace = "io.theglorysaint.flutter_ua"

    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // src/main/kotlin and src/test/kotlin are Kotlin source directories by default
    // (with AGP 9 built-in Kotlin and with the Kotlin Gradle plugin alike).

    defaultConfig {
        minSdk = 24
    }

    testOptions {
        unitTests {
            isIncludeAndroidResources = true
            all {
                it.useJUnitPlatform()

                it.outputs.upToDateWhen { false }

                it.testLogging {
                    events("passed", "skipped", "failed", "standardOut", "standardError")
                    showStandardStreams = true
                }
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // The Pigeon-generated host API runs `suspend` handlers on `Dispatchers.Main`,
    // which is provided by kotlinx-coroutines-android.
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")
    // The JUnit 5 variant of kotlin-test must be named explicitly: only the Kotlin Gradle
    // plugin selects it automatically, and built-in Kotlin does not apply that plugin.
    testImplementation("org.jetbrains.kotlin:kotlin-test-junit5:2.4.20")
    // Gradle 9 no longer adds the JUnit Platform launcher to the test runtime automatically.
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}
