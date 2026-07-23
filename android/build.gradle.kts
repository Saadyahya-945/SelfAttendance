buildscript {
    extra.apply {
        set("compileSdkVersion", 36)
        set("targetSdkVersion", 34)
        set("minSdkVersion", 21)
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    val subproject = this
    val applyAndroidConfig = {
        val android = subproject.extensions.findByType(com.android.build.gradle.BaseExtension::class.java)
        android?.compileSdkVersion(36)
    }
    if (subproject.state.executed) {
        applyAndroidConfig()
    } else {
        subproject.afterEvaluate { applyAndroidConfig() }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
