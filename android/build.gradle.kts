allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val projectBuildDirectory = rootProject.layout.projectDirectory.dir("../build")
rootProject.layout.buildDirectory.set(projectBuildDirectory)

subprojects {
    layout.buildDirectory.set(projectBuildDirectory.dir(name))
    evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
