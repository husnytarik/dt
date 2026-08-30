import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Signing secrets live in android/key.properties (git-ignored), never in this file.
// Resolution order for a release signing config:
//   1. android/key.properties               — local machine
//   2. Codemagic "Android code signing" env — CM_KEYSTORE_PATH / CM_KEYSTORE_PASSWORD /
//                                             CM_KEY_ALIAS / CM_KEY_PASSWORD
//   3. neither present                       — fall back to debug signing so
//                                             `assembleRelease` still runs (fresh clone / CI)
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasKeyPropertiesFile = keystorePropertiesFile.exists()
if (hasKeyPropertiesFile) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

val cmKeystorePath: String? = System.getenv("CM_KEYSTORE_PATH")
val hasCmKeystore = cmKeystorePath != null && file(cmKeystorePath).exists()

val hasKeystore = hasKeyPropertiesFile || hasCmKeystore

fun signingValue(propKey: String, envKey: String): String? =
    if (hasKeyPropertiesFile) keystoreProperties[propKey] as String? else System.getenv(envKey)

android {
    namespace = "com.larenea.disciplinetimer"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.larenea.disciplinetimer"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasKeystore) {
            create("release") {
                keyAlias = signingValue("keyAlias", "CM_KEY_ALIAS")
                keyPassword = signingValue("keyPassword", "CM_KEY_PASSWORD")
                storeFile = if (hasKeyPropertiesFile) {
                    (keystoreProperties["storeFile"] as String?)?.let { file(it) }
                } else {
                    cmKeystorePath?.let { file(it) }
                }
                storePassword = signingValue("storePassword", "CM_KEYSTORE_PASSWORD")
            }
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = if (hasKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}
