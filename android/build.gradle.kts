allprojects {
    repositories {
        google()
        mavenCentral()
        // Lets Gradle resolve the AARs/jars bundled inside the exported Unity library.
        flatDir { dirs(file("${project(":unityLibrary").projectDir}/libs")) }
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
    project.evaluationDependsOn(":app")
}

subprojects {
    plugins.withId("com.android.library") {
        val androidExt = project.extensions.findByName("android")
        if (androidExt != null) {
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
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
