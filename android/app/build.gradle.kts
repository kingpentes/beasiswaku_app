plugins {
    id("com.android.application")
    id("kotlin-android")
    // Terapkan plugin google-services di sini (tanpa versi)
    id("com.google.gms.google-services")
    // Plugin Flutter harus setelah plugin Android & Kotlin.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.beasiswaku_app" // Anda bisa sesuaikan ini
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // PERBAIKAN: Gunakan format ID aplikasi yang valid. Sesuaikan jika perlu.
        applicationId = "com.example.beasiswaku_app"
        minSdk = 23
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

// TAMBAHAN: Blok dependensi untuk Firebase
dependencies {
    // Gunakan Firebase Bill of Materials (BoM) untuk mengelola versi secara otomatis
    implementation(platform("com.google.firebase:firebase-bom:33.1.1"))

    // Tambahkan produk Firebase yang Anda butuhkan tanpa menyebutkan versi
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-firestore")
    implementation("com.google.firebase:firebase-storage")
    // Tambahkan yang lain jika perlu...
}