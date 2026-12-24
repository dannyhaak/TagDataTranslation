import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.dsl.KotlinVersion

plugins {
    id("com.android.library") version "8.13.0"
    id("org.jetbrains.kotlin.android") version "2.2.20"
    id("maven-publish")
}

// folder with arm64-v8a and x86_64, made by scripts/build-android-native.sh
val engineDir = file(providers.gradleProperty("engineDir").get())
val engineAbis = listOf("arm64-v8a", "x86_64")

android {
    namespace = "nl.mimasu.tdt"
    compileSdk = 36
    ndkVersion = "27.3.13750724"

    defaultConfig {
        minSdk = 24
        consumerProguardFiles("consumer-rules.pro")
        ndk { abiFilters += engineAbis }
        externalNativeBuild {
            // google play requires libraries that work with 16 KB memory pages
            cmake { arguments += "-DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON" }
        }
    }

    externalNativeBuild {
        cmake {
            path = file("src/main/cpp/CMakeLists.txt")
            version = "3.31.5"
        }
    }

    sourceSets["main"].jniLibs.setSrcDirs(listOf(engineDir))

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    publishing {
        singleVariant("release") { withSourcesJar() }
    }
}

kotlin {
    explicitApi()
    // apps with an older kotlin compiler can use the package too
    coreLibrariesVersion = "2.0.21"
    compilerOptions {
        jvmTarget = JvmTarget.JVM_11
        languageVersion = KotlinVersion.KOTLIN_2_0
        apiVersion = KotlinVersion.KOTLIN_2_0
    }
}

val checkEngine by tasks.registering {
    doLast {
        engineAbis.forEach { abi ->
            val engine = engineDir.resolve("$abi/libtagdatatranslation.so")
            check(engine.length() > 0) { "Engine not found: $engine" }
        }
    }
}
tasks.named("preBuild") { dependsOn(checkEngine) }

publishing {
    publications {
        register<MavenPublication>("release") {
            groupId = "nl.mimasu"
            artifactId = "tag-data-translation"
            version = providers.gradleProperty("packageVersion").get()
            afterEvaluate { from(components["release"]) }
            pom {
                name = "TagDataTranslation"
                description = "GS1 EPC Tag Data Translation for Android and RAIN (UHF) RFID"
                url = "https://github.com/dannyhaak/TagDataTranslation"
                licenses {
                    license {
                        name = "Business Source License 1.1"
                        url = "https://github.com/dannyhaak/TagDataTranslation/blob/master/LICENSING.md"
                    }
                }
                scm { url = "https://github.com/dannyhaak/TagDataTranslation" }
            }
        }
    }
    repositories {
        // only a local folder, publishing to a registry is a separate step
        maven {
            name = "local"
            url = uri(rootProject.layout.buildDirectory.dir("repository"))
        }
    }
}
