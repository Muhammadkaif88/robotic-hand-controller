allprojects {
    repositories {
        google()
        mavenCentral()
    }
}


// Default build directory will be used to avoid space-in-path issues.
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
