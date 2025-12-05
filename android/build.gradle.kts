import org.gradle.api.tasks.Delete

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val sharedBuildDir = rootProject.layout.buildDirectory.dir("../../build")

subprojects {
    layout.buildDirectory.set(
        sharedBuildDir.map { it.dir(name) }
    )
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}