import java.util.Properties
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val keys = Properties()
val signingFile = rootProject.file("key.properties")
if (signingFile.exists()) signingFile.inputStream().use { keys.load(it) }
val adsApp = providers.gradleProperty("K3_ADMOB_APP").orNull
val sampleApp = "ca-app-pub-3940256099942544~3347511713"

android {
    namespace = "com.games.kosakatakita"
    compileSdk = 36
    ndkVersion = "27.0.12077973"
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = JavaVersion.VERSION_17.toString() }
    defaultConfig {
        applicationId = "com.games.kosakatakita"
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = sampleApp
    }
    signingConfigs {
        if(signingFile.exists()) create("studio") {
            storeFile = rootProject.file(keys.getProperty("storeFile"))
            storePassword = keys.getProperty("storePassword")
            keyAlias = keys.getProperty("keyAlias")
            keyPassword = keys.getProperty("keyPassword")
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("studio")
            if (adsApp != null) manifestPlaceholders["admobAppId"] = adsApp
        }
    }
}
gradle.taskGraph.whenReady {
    if (allTasks.any { it.path.startsWith(":app:") && it.name.contains("Release") }) {
        check(signingFile.exists()) { "Signing khusus K3 belum tersedia" }
        check(adsApp != null && adsApp != sampleApp && adsApp.matches(Regex("ca-app-pub-[0-9]{16}~[0-9]{10}"))) { "ID aplikasi AdMob belum siap" }
        check(providers.gradleProperty("K3_RELEASE_VERIFIED").orNull == "true") { "Periksa docs/release.md dahulu" }
    }
}
flutter { source = "../.." }
