import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.library")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.pearemichael.frankenstein.localai"
    compileSdk = 36

    buildFeatures { buildConfig = true }
    androidResources { noCompress += "litertlm" }

    defaultConfig {
        minSdk = 24
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        manifestPlaceholders["godotPluginName"] = "FrankensteinLocalAI"
        manifestPlaceholders["godotPluginPackageName"] = "com.pearemichael.frankenstein.localai"
        buildConfigField("String", "GODOT_PLUGIN_NAME", "\"FrankensteinLocalAI\"")
        setProperty("archivesBaseName", "FrankensteinLocalAI")
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlin {
        compilerOptions { jvmTarget.set(JvmTarget.JVM_17) }
    }
}

dependencies {
    compileOnly("org.godotengine:godot:4.8.0.stable")
    compileOnly("com.google.ai.edge.litertlm:litertlm-android:0.20.1")
    compileOnly("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")

    androidTestImplementation("org.godotengine:godot:4.8.0.stable")
    androidTestImplementation("com.google.ai.edge.litertlm:litertlm-android:0.20.1")
    androidTestImplementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")
    androidTestImplementation("androidx.test:runner:1.6.2")
    androidTestImplementation("androidx.test.ext:junit:1.2.1")
    androidTestImplementation("junit:junit:4.13.2")
}
