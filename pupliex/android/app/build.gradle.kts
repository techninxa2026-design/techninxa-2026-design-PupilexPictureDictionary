import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Never read credentials from tracked files or fall back to debug signing.
val keyFile = rootProject.file("key.properties")
val releaseKeys = Properties().apply {
    if (keyFile.isFile) keyFile.inputStream().use { load(it) }
}
val requiredKeys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
val releaseStore = releaseKeys.getProperty("storeFile")?.takeIf { it.isNotBlank() }?.let { rootProject.file(it) }
val hasReleaseKeys = requiredKeys.all { !releaseKeys.getProperty(it).isNullOrBlank() } && releaseStore?.isFile == true

android {
    namespace = "com.cytech.pupliex"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.cytech.pupliex"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeys) {
            create("release") {
                storeFile = releaseStore
                storePassword = releaseKeys.getProperty("storePassword")
                keyAlias = releaseKeys.getProperty("keyAlias")
                keyPassword = releaseKeys.getProperty("keyPassword")
            }
        }
    }
    buildTypes {
        release {
            signingConfig = if (hasReleaseKeys) signingConfigs.getByName("release") else null
        }
    }
}

val verifyReleaseSigning = tasks.register("verifyReleaseSigning") {
    doLast {
        check(hasReleaseKeys) {
            "Release signing requires android/key.properties and a valid local keystore. See PHASE8_ANDROID.md."
        }
    }
}
tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    dependsOn(verifyReleaseSigning)
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
