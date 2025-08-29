plugins {
    id("com.android.library")
    kotlin("android")
}

android {
    namespace = "com.example.deviceapi"
    compileSdk = 34 // Aligns with modern Flutter projects
    defaultConfig {
        minSdk = 21 // Aligns with modern Flutter projects
    }
    buildTypes {
        release {
            isMinifyEnabled = false
        }
    }
    // This block is the critical fix
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    kotlinOptions {
        jvmTarget = "11"
    }
}

dependencies {
    implementation(files("classes.jar"))
}