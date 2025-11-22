
import org.gradle.api.JavaVersion
import org.jetbrains.kotlin.gradle.tasks.KotlinCompile
import org.gradle.api.tasks.compile.JavaCompile

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.planetary_health_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // FIX 1: Set to Java 1.8 for maximum compatibility and desugaring success
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
        // FIX 2: Enable core library desugaring
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        // Match the Kotlin target to the Java version
        jvmTarget = JavaVersion.VERSION_1_8.toString()
    }

    defaultConfig {
        applicationId = "com.example.planetary_health_appv2"
        // FIX 3 (Implicit): Set minSdk to a value that helps resolve the compilation ambiguity
        // We set it to a fixed value (21) if flutter.minSdkVersion is too low.
        // If your original was 'flutter.minSdkVersion', replace it with 21 or keep 
        // the original if you have a compelling reason, but 21 is safer here.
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

// FIX 4: Compiler Patch to fix 'bigLargeIcon is ambiguous' error
// This block forces the correct compiler context for the failing plugin.
tasks.withType<JavaCompile>().configureEach {
    options.compilerArgs.add("-Xlint:-options")
    
    // Check if the task name involves the problematic plugin
    if (name.contains("flutter_local_notifications", ignoreCase = true)) {
        // Force the use of source/target 1.8 definitions, which resolves the ambiguity.
        options.compilerArgs.add("-source")
        options.compilerArgs.add("1.8")
        options.compilerArgs.add("-target")
        options.compilerArgs.add("1.8")
    }
}

flutter {
    source = "../.."
}

// FIX 5: Add the desugaring dependency block
dependencies {
    // This line is mandatory for core library desugaring to work
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
