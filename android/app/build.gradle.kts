import java.util.Base64

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val debugKeystoreBase64 = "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"
val keystoreFile = file("debug.keystore")
if (!keystoreFile.exists()) {
    keystoreFile.writeBytes(Base64.getDecoder().decode(debugKeystoreBase64))
}

android {
    namespace = "com.spacelesssyndicate.spaceless_syndicate_rpg"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    signingConfigs {
        getByName("debug") {
            storeFile = keystoreFile
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.spacelesssyndicate.spaceless_syndicate_rpg"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion

        val ciRunNumber = System.getenv("GITHUB_RUN_NUMBER")?.toIntOrNull()
        versionCode = if (ciRunNumber != null && ciRunNumber > 0) 100 + ciRunNumber else flutter.versionCode
        versionName = if (ciRunNumber != null && ciRunNumber > 0) "${flutter.versionName}.$ciRunNumber" else flutter.versionName
    }

    buildTypes {
        getByName("debug") {
            signingConfig = signingConfigs.getByName("debug")
        }
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
