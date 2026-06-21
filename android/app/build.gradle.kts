plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.anti_mager"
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
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.antimager"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // PRD §2: minimum Android 8.0 (API 26).
        minSdk = maxOf(26, flutter.minSdkVersion)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Google Maps SDK key for the daily-plan location picker. Read from the
        // MAPS_API_KEY gradle property (e.g. in ~/.gradle/gradle.properties or
        // -PMAPS_API_KEY=...) or the MAPS_API_KEY env var; defaults to empty so
        // debug builds compile without one (the map just renders blank).
        manifestPlaceholders["MAPS_API_KEY"] =
            (project.findProperty("MAPS_API_KEY") as String?)
                ?: System.getenv("MAPS_API_KEY") ?: ""
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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

flutter {
    source = "../.."
}

dependencies {
    // Backport of java.time etc. for core library desugaring.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
