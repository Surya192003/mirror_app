plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.project.mirror_app"

    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358" // ✅ Your required NDK fallback version

    defaultConfig {
        applicationId = "com.example.mirror_app"

        // 🚀 HARDCODED FIX: Forcing API Level 26 so the Health Connect engine compiles cleanly
        minSdk = 26 
        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17

        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}

flutter {
    source = "../.."
}