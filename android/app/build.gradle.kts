plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.early_learning_flutter_app"
    // Match the exported Unity library (unityLibrary compileSdk 36) — a consumer
    // must compile against >= the library's compileSdk, so we can't use
    // flutter.compileSdkVersion here. Requires Android SDK Platform 36 installed.
    compileSdk = 36
    // Unity 6000.x needs NDK r27c or newer, and transitive native plugins like
    // jni are built against Flutter's current default NDK (r28b). Pin the app
    // to that newer installed SDK NDK so every Android module resolves the same
    // version during the Flutter/Gradle compatibility check.
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.early_learning_flutter_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // The exported Unity library requires minSdk 25 (Unity 6000.x URP export).
        minSdk = 25
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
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

dependencies {
    // The exported Unity game (unity/toy_adventure_unity), embedded via flutter_embed_unity.
    implementation(project(":unityLibrary"))
}
