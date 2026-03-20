allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    val jvmTargetValue = when (project.name) {
        "share_plus" -> "17"
        "file_picker", "geolocator_android", "path_provider_android", "sqflite_android", "url_launcher_android" -> "11"
        "receive_sharing_intent" -> "1.8"
        else -> "1.8"
    }
    
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = jvmTargetValue
        targetCompatibility = jvmTargetValue
    }
    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        kotlinOptions {
            jvmTarget = jvmTargetValue
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
