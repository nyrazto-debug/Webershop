plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services") // 👈 Necesario para Firebase
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.zaremgrup.wbershopapp"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "23.1.7779620" // ✅ Agregado para resolver advertencia del NDK

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
        isCoreLibraryDesugaringEnabled = true // ✅ Desugaring habilitado
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_1_8.toString()
    }

    defaultConfig {
        applicationId = "com.zaremgrup.wbershopapp"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("com.google.firebase:firebase-analytics-ktx") // Puedes quitarla si no usas analytics
    implementation("com.google.firebase:firebase-auth-ktx")
    implementation("com.google.firebase:firebase-firestore-ktx")

    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3") // ✅ Dependencia necesaria
}
