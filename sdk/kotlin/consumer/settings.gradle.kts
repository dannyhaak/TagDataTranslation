pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositories {
        // the package under test, as published by the library project
        maven {
            url = uri("../build/repository")
            content { includeGroup("nl.mimasu") }
        }
        google()
        mavenCentral()
    }
}

rootProject.name = "tdt-check"
include(":app")
