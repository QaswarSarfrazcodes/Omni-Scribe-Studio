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
fun applyCompileSdkOverride(p: Project) {
    val android = p.extensions.findByName("android") ?: return
    try {
        val compileSdkVersionMethod = android.javaClass.getMethod("compileSdkVersion", Int::class.javaPrimitiveType)
        compileSdkVersionMethod.invoke(android, 36)
    } catch (_: Exception) {
        try {
            val setCompileSdkVersionMethod = android.javaClass.getMethod("setCompileSdkVersion", Int::class.javaPrimitiveType)
            setCompileSdkVersionMethod.invoke(android, 36)
        } catch (_: Exception) {
            try {
                val setCompileSdkMethod = android.javaClass.getMethod("setCompileSdk", java.lang.Integer::class.java)
                setCompileSdkMethod.invoke(android, 36)
            } catch (_: Exception) {}
        }
    }
}

subprojects {
    if (project.name != "app") {
        if (project.state.executed) {
            applyCompileSdkOverride(project)
        } else {
            project.afterEvaluate {
                applyCompileSdkOverride(this)
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
