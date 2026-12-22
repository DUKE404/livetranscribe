import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase needs the owner's google-services.json. Without it the app builds
// and runs with telemetry switched off (see lib/services/telemetry.dart).
if (listOf("google-services.json", "src/prod/google-services.json").any { file(it).exists() }) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}

// Values from --dart-define-from-file, shared with the manifest.
val defines: Map<String, String> = (findProperty("dart-defines") as String?).orEmpty()
    .split(",").filter { it.isNotBlank() }
    .map { String(Base64.getDecoder().decode(it)).split("=", limit = 2) }
    .filter { it.size == 2 }.associate { it[0] to it[1] }

// Google's public sample id. It only keeps the Ads SDK from crashing at start
// when no real id is configured; lib/core/env.dart never requests ads then.
val sampleAdMobApp = "ca-app-pub-3940256099942544~3347511713"

val signing = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

android {
    namespace = "app.snapwit.game"
    compileSdk = maxOf(36, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "app.snapwit.game"
        minSdk = maxOf(24, flutter.minSdkVersion)
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["siteHost"] = defines["SITE_HOST"] ?: "snapwit.onrender.com"
    }

    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            manifestPlaceholders["appLabel"] = "Snapwit dev"
            manifestPlaceholders["adMobAppId"] = sampleAdMobApp
        }
        create("prod") {
            dimension = "env"
            manifestPlaceholders["appLabel"] = "Snapwit"
            manifestPlaceholders["adMobAppId"] = defines["ADMOB_APP_ID"].orEmpty().ifBlank { sampleAdMobApp }
        }
    }

    signingConfigs {
        if (signing.isNotEmpty()) {
            create("upload") {
                storeFile = file(signing.getProperty("storeFile"))
                storePassword = signing.getProperty("storePassword")
                keyAlias = signing.getProperty("keyAlias")
                keyPassword = signing.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            proguardFiles("proguard-rules.pro")
            // Debug-signed builds install for testing but Google Play rejects them.
            signingConfig = signingConfigs.findByName("upload") ?: signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
