import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Reads the Google Maps API key from secrets.properties (gitignored) and
    // exposes it as the ${MAPS_API_KEY} manifest placeholder. See the secrets {}
    // block below.
    id("com.google.android.libraries.mapsplatform.secrets-gradle-plugin")
}

// Release signing config, kept out of version control. Create android/key.properties
// (gitignored) with keyAlias / keyPassword / storeFile / storePassword to sign the
// release build; without it, release falls back to the debug keys (see buildTypes).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "dev.yuumasss.antimager"
    // Pinned to 36: file_picker's flutter_plugin_android_lifecycle requires
    // apps that depend on it to compile against Android API 36+ (Flutter's
    // default compileSdkVersion is still 34). Only affects compile-time APIs;
    // minSdk (26) and targetSdk are unchanged.
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Required by flutter_local_notifications (uses java.time on older APIs).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "dev.yuumasss.antimager"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // PRD §2: minimum Android 8.0 (API 26).
        minSdk = maxOf(26, flutter.minSdkVersion)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Sign with the real release key when key.properties exists; otherwise
            // fall back to the debug keys so `flutter run --release` still works.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }

    applicationVariants.all {
        val variant = this
        variant.outputs.all {
            val output = this as com.android.build.gradle.internal.api.BaseVariantOutputImpl
            val buildType = variant.buildType.name

            // Mengubah nama file hanya jika melakukan build MODE RELEASE
            if (buildType == "release") {
                val versionName = variant.versionName
                val abi = output.getFilter(com.android.build.OutputFile.ABI)

                // Format Nama File: Antimager-v1.0.0.apk atau Antimager-v1.0.0-arm64-v8a.apk
                if (abi != null) {
                    output.outputFileName = "Antimager-v${versionName}-${abi}.apk"
                } else {
                    output.outputFileName = "Antimager-v${versionName}.apk"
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

// Google Maps API key injection (secrets-gradle-plugin). Reads MAPS_API_KEY from
// android/secrets.properties (gitignored, your real key) and exposes it as the
// ${MAPS_API_KEY} manifest placeholder. local.defaults.properties (committed,
// placeholder value) is the fallback so a fresh checkout still builds without a
// real key — the map just renders blank until secrets.properties exists.
secrets {
    propertiesFileName = "secrets.properties"
    defaultPropertiesFileName = "local.defaults.properties"
}

flutter {
    source = "../.."
}

dependencies {
    // Backport of java.time etc. for core library desugaring.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
