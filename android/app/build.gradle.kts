// build.gradle.kts (módulo :app)

import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("io.sentry.android.gradle") version "4.6.0" apply false 
}

// ---------- Carga opcional del keystore ----------
val keystoreProps = Properties()
val keystoreFile  = rootProject.file("key.properties")
if (keystoreFile.exists()) {
    FileInputStream(keystoreFile).use(keystoreProps::load)
}
val hasKeystore = keystoreFile.exists()
// -------------------------------------------------

android {
    namespace    = "ar.cetym.app.yerba_mate_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"
    //flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "ar.cetym.app.yerba_mate_app"
        minSdk        = flutter.minSdkVersion
        targetSdk     = flutter.targetSdkVersion
        versionCode   = flutter.versionCode
        versionName   = flutter.versionName
    }

    // ---------- Firmas ----------
    signingConfigs {
        // Solo se define si tenemos credenciales válidas
        if (hasKeystore) {
            create("release") {
                keyAlias      = keystoreProps["keyAlias"]      as String
                keyPassword   = keystoreProps["keyPassword"]   as String
                storeFile     = file(keystoreProps["storeFile"] as String)
                storePassword = keystoreProps["storePassword"] as String
            }
        }
        // El config "debug" lo crea automáticamente el plugin; no toques nada.
    }

    buildTypes {
        debug() {
            // Usa la firma debug por defecto
        }
        release {
            // Usa la firma release solo si existe; de lo contrario compilará
            // unsigned y fallará al generar el APK/AAB (seguridad ante todo).
            if (hasKeystore) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                println("⚠️  key.properties no encontrado – compilación release sin firmar.")
            }

            // Ejemplo de optimizaciones típicas:
            isMinifyEnabled       = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter { source = "../.." }
