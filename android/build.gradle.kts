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
    // Register this BEFORE evaluationDependsOn below, otherwise :app is already
    // evaluated by the time we try to register afterEvaluate on it.
    // Runs after each subproject's own build.gradle has been evaluated, otherwise
    // a plugin (e.g. isar_flutter_libs) overrides whatever we set here.
    afterEvaluate {
        val androidExt = project.extensions.findByName("android") ?: return@afterEvaluate
        try {
            val getNs = androidExt.javaClass.getMethod("getNamespace")
            val ns = getNs.invoke(androidExt)
            if (ns == null || ns.toString().isEmpty()) {
                val setNs = androidExt.javaClass.getMethod("setNamespace", String::class.java)
                val group = project.group.toString()
                setNs.invoke(androidExt, if (group.isNotEmpty()) group else "dev.isar.isar_flutter_libs")
            }
        } catch (e: Exception) {
            // ignore
        }
        try {
            // Force a compileSdk that has android:attr/lStar (API 31+) so older
            // plugins such as isar_flutter_libs link their resources correctly.
            // 36 also satisfies newer AndroidX deps (e.g. androidx.navigationevent).
            val setCompileSdk = androidExt.javaClass.getMethod(
                "compileSdkVersion",
                Int::class.javaPrimitiveType,
            )
            setCompileSdk.invoke(androidExt, 36)
        } catch (e: Exception) {
            // ignore
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
