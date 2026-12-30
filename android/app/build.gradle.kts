import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()

val keystorePropertiesFile = File(
    System.getProperty("user.home"),
    ".campuslost-signing/key.properties"
)

if (keystorePropertiesFile.isFile) {
    keystorePropertiesFile.inputStream().use {
        keystoreProperties.load(it)
    }
}

android {
    namespace = "et.edu.aau.campuslost"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "et.edu.aau.campuslost"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildFeatures {
        resValues = true
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let {
                file(it)
            }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    flavorDimensions += "environment"

    productFlavors {
        create("development") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "CampusLost Dev")

            signingConfig = signingConfigs.getByName("debug")
        }

        create("production") {
            dimension = "environment"
            resValue("string", "app_name", "CampusLost")

            signingConfig = signingConfigs.getByName("release")
        }
    }

    buildTypes {
        release {
            // Signing is selected by the product flavour.
            signingConfig = null
        }
    }
}

val missingSigningProperties = listOf(
    "storeFile",
    "storePassword",
    "keyAlias",
    "keyPassword"
).filter {
    keystoreProperties.getProperty(it).isNullOrBlank()
}

val releaseKeystoreFile =
    keystoreProperties.getProperty("storeFile")?.let { file(it) }

val verifyProductionReleaseSigning =
    tasks.register("verifyProductionReleaseSigning") {
        doLast {
            if (missingSigningProperties.isNotEmpty() ||
                releaseKeystoreFile?.isFile != true
            ) {
                throw GradleException(
                    "Production release signing requires a valid " +
                    "~/.campuslost-signing/key.properties file " +
                    "and release keystore."
                )
            }
        }
    }

tasks.configureEach {
    if (name in setOf(
        "validateSigningProductionRelease",
        "signProductionReleaseBundle",
        "assembleProductionRelease",
        "bundleProductionRelease",
        "packageProductionRelease"
    )) {
        dependsOn(verifyProductionReleaseSigning)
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
