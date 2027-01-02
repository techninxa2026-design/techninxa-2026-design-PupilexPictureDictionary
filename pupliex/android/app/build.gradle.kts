import java.util.Properties
import java.util.Base64
import java.security.MessageDigest
import java.nio.file.Files
import java.io.DataInputStream
import groovy.json.JsonSlurper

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

// Flutter passes each --dart-define separately as a base64-encoded value.
// Isolate owner testing from installed apps without changing normal debug IDs.
val deviceTest = providers.gradleProperty("dart-defines").orNull.orEmpty().split(",")
    .contains(Base64.getEncoder().encodeToString("PUPILEX_DEVICE_TEST=true".toByteArray()))
val offlineStudy = providers.gradleProperty("dart-defines").orNull.orEmpty().split(",").any {
    runCatching { String(Base64.getDecoder().decode(it)) }.getOrDefault("")
        .matches(Regex("PUPILEX_OFFLINE_INDEX=[a-f0-9]{64}"))
}
val languagePreview = providers.gradleProperty("pupilexLanguagePreview").orNull == "true"
// A separate install for testing with a new development signing key.
val plusPreview = offlineStudy && providers.gradleProperty("pupilexOfflinePlus").orNull == "true"
val atlasPreview = providers.gradleProperty("pupilexAtlasPreview").orNull == "true"
val studyPreview = providers.gradleProperty("pupilexStudyPreview").orNull == "true"
val privatePreview = offlineStudy || deviceTest || studyPreview || languagePreview || atlasPreview || providers.gradleProperty("pupilexPrivatePreview").orNull == "true"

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
        manifestPlaceholders["appLabel"] = "Pupilex - Picture Dictionary"
        if (privatePreview && providers.gradleProperty("target-platform").orNull == "android-arm64") {
            // Avoid advertising another ABI when only the ARM64 Flutter engine is bundled.
            ndk.abiFilters.clear()
            ndk.abiFilters.add("arm64-v8a")
        }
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
        debug {
            // Opt-in owner build can coexist with the regular dictionary.
            if (deviceTest) {
                manifestPlaceholders["appLabel"] = "Pupilex Dev"
                applicationIdSuffix = ".preview.device"
                versionNameSuffix = "-device"
            } else if (studyPreview) {
                manifestPlaceholders["appLabel"] = "Pupilex Study"
                applicationIdSuffix = ".preview.study"
                versionNameSuffix = "-study"
            } else if (atlasPreview) {
                manifestPlaceholders["appLabel"] = "Pupilex Atlas"
                applicationIdSuffix = ".preview.atlas"
                versionNameSuffix = "-atlas"
            } else if (privatePreview) {
                manifestPlaceholders["appLabel"] = if (languagePreview) "Pupilex Languages" else "Pupilex Preview"
                applicationIdSuffix = if (languagePreview) ".preview.languages" else ".preview"
                versionNameSuffix = if (languagePreview) "-languages" else "-preview"
            }
        }
        release {
            signingConfig = if (hasReleaseKeys) signingConfigs.getByName("release") else null
        }
    }
    if (offlineStudy) {
        packaging.jniLibs.useLegacyPackaging = true
        buildTypes.configureEach {
            if (name == "debug" || name == "profile") {
                applicationIdSuffix = if (plusPreview) ".preview.plus" else ".preview.offline"
                versionNameSuffix = "-offline"
                manifestPlaceholders["appLabel"] = if (plusPreview) "Pupilex Plus" else "Pupilex"
                signingConfig = signingConfigs.getByName("debug")
            }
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
// Release assets and owner approval are independent of Android signing.
val verifyReleaseContent = tasks.register("verifyReleaseContent") {
    doLast {
        val projectRoot = rootProject.projectDir.parentFile
        val scopeFile = projectRoot.resolve("docs/v3/content_scope.json")
        val pubspecFile = projectRoot.resolve("pubspec.yaml")
        val visualFile = projectRoot.resolve("docs/v3/phase_g_visual_approval.json")
        val receiptFile = rootProject.file("release_approval.json")
        fun hash(file: java.io.File): String =
            MessageDigest.getInstance("SHA-256").digest(file.readBytes()).joinToString("") { "%02x".format(it) }
        fun record(file: java.io.File): Map<*, *> =
            JsonSlurper().parse(file) as? Map<*, *> ?: error("Invalid release evidence")
        check(scopeFile.isFile && pubspecFile.isFile && visualFile.isFile) {
            "Pupilex release blocked: reviewed scope or visual evidence missing."
        }
        val scope = record(scopeFile)
        check(scope["rightsStatus"] == "approved" && scope["reviewedCorpusAvailable"] == true &&
            (scope["approvedReleaseSenseCount"] as? Number)?.toInt()?.let { it > 0 } == true &&
            (scope["approvedCourseIds"] as? List<*>)?.toSet()?.size == 3 &&
            (scope["approvedRightsRecords"] as? List<*>)?.isNotEmpty() == true) {
            "Pupilex release blocked: independent content, course and rights review incomplete."
        }
        check(pubspecFile.readLines().none { Regex("^\\s*-\\s*(?:assets/generated_words|content/v3_pilot)(?:/|$)").containsMatchIn(it) }) {
            "Pupilex release blocked: development-preview raster assets are still declared."
        }
        check(receiptFile.isFile) {
            "Pupilex release blocked: local owner release approval missing."
        }
        val receipt = record(receiptFile)
        check(receipt["status"] == "owner-approved-for-release" &&
            (receipt["ownerReviewer"] as? String)?.isNotBlank() == true &&
            receipt["contentScopeSha256"] == hash(scopeFile) &&
            receipt["pubspecSha256"] == hash(pubspecFile) &&
            receipt["visualApprovalSha256"] == hash(visualFile) &&
            (receipt["signedCatalogManifestSha256"] as? String)?.matches(Regex("[0-9a-f]{64}")) == true &&
            (receipt["independentReviewEvidence"] as? String)?.isNotBlank() == true &&
            (receipt["engineeringCommit"] as? String)?.matches(Regex("[0-9a-f]{40}")) == true &&
            (receipt["exactHeadCiEvidence"] as? String)?.isNotBlank() == true) {
            "Pupilex release blocked: exact scope, assets or signed catalog approval missing."
        }
        // A production install must contain the exact owner-reviewed signed
        // transports. The app verifies the pinned index and each signature
        // before activating the catalog; no manual file import is required.
        val defines = providers.gradleProperty("dart-defines").orNull.orEmpty()
            .split(",").filter { it.isNotBlank() }.map { String(Base64.getDecoder().decode(it)) }
        fun define(name: String): String? = defines.filter { it.startsWith("$name=") }
            .singleOrNull()?.substringAfter("=")
        val bundleDir = projectRoot.resolve("assets/reviewed_courses")
        val indexFile = bundleDir.resolve("index.json")
        val pin = receipt["bundledCourseIndexSha256"] as? String
        check(define("PUPILEX_COURSE_ONLY") == "true" &&
            define("PUPILEX_COURSE_KEY_ID")?.isNotBlank() == true &&
            runCatching { Base64.getDecoder().decode(define("PUPILEX_COURSE_PUBLIC_KEY")).size == 32 }.getOrDefault(false) &&
            pin?.matches(Regex("[0-9a-f]{64}")) == true &&
            define("PUPILEX_BUNDLED_COURSE_INDEX_SHA256") == pin &&
            pubspecFile.readLines().any { it.trim() == "- assets/reviewed_courses/" } &&
            bundleDir.isDirectory && !Files.isSymbolicLink(bundleDir.toPath()) &&
            indexFile.isFile && !Files.isSymbolicLink(indexFile.toPath()) &&
            indexFile.length() in 1L..65536L && hash(indexFile) == pin) {
            "Pupilex release blocked: exact bundled course index or pinned trust missing."
        }
        val index = record(indexFile)
        val packs = index["packs"] as? List<*> ?: error("Invalid bundled course index")
        check(index.keys == setOf("format", "packs") && index["format"] == "pupilex-bundled-courses-v1" &&
            packs.size in 1..32) { "Invalid bundled course index" }
        val ids = mutableSetOf<String>()
        val filenames = mutableSetOf("index.json")
        var total = 0L
        for ((i, raw) in packs.withIndex()) {
            val pack = raw as? Map<*, *> ?: error("Invalid pack descriptor")
            val id = pack["packId"] as? String ?: error("Missing bundled pack identity")
            val ver = pack["version"] as? String ?: error("Missing bundled pack version")
            val name = "$id.$ver.pxpack"
            check(pack.keys == setOf("packId", "version", "asset", "bytes", "sha256", "manifestSha256") &&
                id.matches(Regex("[a-z0-9][a-z0-9._-]{0,79}")) && !id.endsWith(".") &&
                ver.matches(Regex("(0|[1-9][0-9]*)[.](0|[1-9][0-9]*)[.](0|[1-9][0-9]*)")) &&
                ver.split(".").all { it.toIntOrNull()?.let { n -> n <= 1000000 } == true } &&
                ids.add(id) && filenames.add(name) && pack["asset"] == "assets/reviewed_courses/$name" &&
                (id == "pupilex-course-catalog") == (i == packs.lastIndex)) {
                "Invalid bundled pack identity or catalog order"
            }
            val path = bundleDir.resolve(name)
            val size = (pack["bytes"] as? Number)?.toLong() ?: error("Invalid bundled pack size")
            check(size in 13L..(32L * 1024 * 1024) && path.isFile &&
                !Files.isSymbolicLink(path.toPath()) && path.length() == size &&
                pack["sha256"] == hash(path)) { "Bundled pack bytes differ from approved index" }
            total += size
            check(total <= 256L * 1024 * 1024) { "Bundled course size limit exceeded" }
            val manifestSha = DataInputStream(path.inputStream().buffered()).use { stream ->
                val magic = ByteArray(8).also { stream.readFully(it) }
                check(magic.contentEquals(byteArrayOf(80, 88, 80, 75, 49, 13, 10, 0))) { "Invalid pack transport" }
                val len = stream.readInt()
                check(len in 1..(8 * 1024 * 1024) && len.toLong()+12 < size) { "Invalid bundled manifest length" }
                val manifest = ByteArray(len).also { stream.readFully(it) }
                MessageDigest.getInstance("SHA-256").digest(manifest).joinToString("") { "%02x".format(it) }
            }
            check(pack["manifestSha256"] == manifestSha &&
                (i != packs.lastIndex || receipt["signedCatalogManifestSha256"] == manifestSha)) {
                "Bundled manifest differs from approved index or catalog receipt"
            }
        }
        check(bundleDir.list()?.toSet() == filenames) { "Unexpected file in bundled reviewed assets" }
        val ui = record(visualFile)
        val expected = listOf("light", "dark").flatMap { theme ->
            listOf("home", "topic", "correct", "wrong", "result", "progress").map { screen ->
                "pupliex/visual_tests/goldens/${theme}_${screen}.png"
            }
        }.toSet()
        val files = ui["files"] as? List<*> ?: emptyList<Any>()
        check(files.size == 12 && files.mapNotNull { (it as? Map<*, *>)?.get("path") as? String }.toSet() == expected &&
            files.all {
                val item = it as Map<*, *>
                val path = (item["path"] as String).removePrefix("pupliex/")
                val file = projectRoot.resolve(path)
                file.isFile && item["sha256"] == hash(file)
            }) {
            "Pupilex release blocked: approved screenshot bytes changed."
        }
        val deviceChecks = receipt["deviceChecks"] as? Map<*, *> ?: emptyMap<Any, Any>()
        val requiredDeviceChecks = listOf("fresh-install", "offline-course-import", "offline-bundled-course-setup", "offline-learning",
            "tts-en", "tts-bn", "tts-es", "speech-permission-denied", "talkback", "large-text",
            "rotation", "process-death-resume", "upgrade-keeps-progress", "startup-frame-memory-profile")
        check(requiredDeviceChecks.all { name ->
            val evidence = deviceChecks[name] as? Map<*, *>
            evidence?.get("status") == "pass" && (evidence?.get("evidence") as? String)?.isNotBlank() == true
        }) {
            "Pupilex release blocked: real-device evidence incomplete."
        }
        val legacyAssets = receipt["approvedLegacyAssets"] as? Map<*, *> ?: emptyMap<Any, Any>()
        for (name in listOf("pupilex.json", "approved_pictures.json")) {
            val file = projectRoot.resolve("assets/data/$name")
            check(!file.exists() || legacyAssets[name] == hash(file)) {
                "Pupilex release blocked: unauthorized legacy asset."
            }
        }
    }
}
tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    dependsOn(verifyReleaseSigning, verifyReleaseContent)
    doFirst { check(!offlineStudy) { "Offline study previews are for device tests only." } }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

