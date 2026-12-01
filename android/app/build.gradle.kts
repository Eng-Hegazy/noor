import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseSigningPropertiesFile = rootProject.file("key.properties")
val releaseSigningProperties = Properties().apply {
    if (releaseSigningPropertiesFile.exists()) {
        releaseSigningPropertiesFile.inputStream().use(::load)
    }
}

android {
    namespace = "org.noor.noor"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }

    signingConfigs {
        if (releaseSigningPropertiesFile.exists()) {
            create("release") {
                storeFile = file(releaseSigningProperties.getProperty("storeFile"))
                storePassword = releaseSigningProperties.getProperty("storePassword")
                keyAlias = releaseSigningProperties.getProperty("keyAlias")
                keyPassword = releaseSigningProperties.getProperty("keyPassword")
            }
        }
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "org.noor.noor"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Never sign a store artifact with the debug key. A local upload key is
            // configured through the ignored android/key.properties file.
            if (releaseSigningPropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

val verifyReleaseSigningConfig = tasks.register("verifyReleaseSigningConfig") {
    group = "verification"
    description = "Prevents release artifacts from being built without the private upload key."

    doLast {
        val required = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
        val missing = required.filter { releaseSigningProperties.getProperty(it).isNullOrBlank() }
        val keyPath = releaseSigningProperties.getProperty("storeFile")
        val keyFile = keyPath?.let { file(it) }
        if (!releaseSigningPropertiesFile.exists() || missing.isNotEmpty() || keyFile?.isFile != true) {
            throw GradleException(
                "NOOR STORE BUILD BLOCKED: configure a private upload key in android/key.properties. " +
                    "Required properties: storeFile, storePassword, keyAlias, keyPassword. " +
                    "The keystore file must exist locally. Never commit either file."
            )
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

val verifyReleaseLicensingGate = tasks.register("verifyReleaseLicensingGate") {
    group = "verification"
    description = "Enforces legal licensing clearance on bundled content before assembling any release artifact."

    doLast {
        val projectRoot = project.rootDir.parentFile
        val manifestFile = File(projectRoot, "licenses/content-sources.json")
        if (!manifestFile.exists()) {
            throw GradleException(
                "NOOR RELEASE LICENSING GATE: FAIL-CLOSED\n" +
                "licenses/content-sources.json not found at: ${manifestFile.absolutePath}"
            )
        }

        // Check if manifest contains unresolved or review-required status
        val manifestContent = manifestFile.readText()
        val isUnresolved = manifestContent.contains("LEGAL_REVIEW_REQUIRED") ||
            manifestContent.contains("NOT_AUTHORIZED_FOR_DISTRIBUTION") ||
            manifestContent.contains("COMMERCIAL_DISTRIBUTION_NOT_AUTHORIZED") ||
            manifestContent.contains("RESEARCH_COMPLETED — LEGAL_REVIEW_REQUIRED")

        if (isUnresolved) {
            val isWindows = System.getProperty("os.name").lowercase().contains("windows")
            val validatorScript = File(projectRoot, "tool/licensing/validate_release_licensing.dart")
            var diagnosticOutput = ""
            try {
                val procBuilder = if (isWindows) {
                    ProcessBuilder("cmd.exe", "/c", "dart", "run", validatorScript.absolutePath, "--mode=release")
                } else {
                    ProcessBuilder("dart", "run", validatorScript.absolutePath, "--mode=release")
                }
                procBuilder.directory(projectRoot)
                procBuilder.redirectErrorStream(true)
                val process = procBuilder.start()
                diagnosticOutput = process.inputStream.bufferedReader().use { it.readText() }
                process.waitFor()
            } catch (e: Exception) {
                diagnosticOutput = "Unable to execute Dart validator: ${e.message}"
            }

            throw GradleException(
                "\n" +
                "================================================================================\n" +
                "NOOR RELEASE LICENSING GATE: BUILD FAILED (RELEASE BLOCKED)\n" +
                "================================================================================\n" +
                "Commercial release builds are blocked fail-closed because bundled religious\n" +
                "content (Pickthall translation) requires formal legal review before distribution.\n\n" +
                diagnosticOutput.trim() + "\n" +
                "================================================================================\n"
            )
        }
    }
}

afterEvaluate {
    tasks.findByName("preReleaseBuild")?.dependsOn(verifyReleaseLicensingGate, verifyReleaseSigningConfig)
}
