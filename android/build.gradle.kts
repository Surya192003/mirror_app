import java.io.File

allprojects {
    buildscript {
        repositories {
            google()
            mavenCentral()
        }
        configurations.all {
            resolutionStrategy.eachDependency {
                if (requested.group == "com.android.tools.build" && requested.name == "gradle") {
                    // Ensures standard resolution pipelines remain functional
                }
            }
        }
    }
    repositories {
        google()
        mavenCentral()
    }
    
    project.ext.set("jcenter", object : Any() {
        fun call(): Any {
            return project.repositories.mavenCentral()
        }
    })
}

val sharedBuildDir = File(rootProject.projectDir, "../build")
rootProject.layout.buildDirectory.set(sharedBuildDir)

subprojects {
    val subprojectBuildDir = File(sharedBuildDir, project.name)
    project.layout.buildDirectory.set(subprojectBuildDir)

    // ✅ FORCE OVERRIDE: Tells Gradle to brute-force a minSdk of 26 on ALL plugins (including :health)
    afterEvaluate {
        if (plugins.hasPlugin("com.android.application") || plugins.hasPlugin("com.android.library")) {
            extensions.configure<com.android.build.api.dsl.CommonExtension<*, *, *, *, *, *>>("android") {
                defaultConfig {
                    minSdk = 26
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}