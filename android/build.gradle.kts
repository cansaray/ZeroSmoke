val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    configurations.all {
        resolutionStrategy.eachDependency {
            if (requested.group == "androidx.work") {
                useVersion("2.9.1")
            }
        }
    }
}

subprojects {
    val fixNamespace: (Project) -> Unit = { p ->
        p.extensions.findByName("android")?.let { android ->
            val fallbackNamespace = p.group.toString().takeIf { it.isNotBlank() && it != "unspecified" }
                ?: "com.example.${p.name.replace("-", "_")}"
            
            try {
                // Use reflection to avoid ClassCastException or unresolved references across different AGP versions
                val getNamespace = android.javaClass.methods.find { it.name == "getNamespace" && it.parameterCount == 0 }
                val currentNamespace = getNamespace?.invoke(android)
                if (currentNamespace == null) {
                    val setNamespace = android.javaClass.methods.find { it.name == "setNamespace" && it.parameterCount == 1 && it.parameterTypes[0] == String::class.java }
                    setNamespace?.invoke(android, fallbackNamespace)
                }
            } catch (e: Exception) {
                // Ignore if it fails
            }
        }
    }

    plugins.withId("com.android.application") { fixNamespace(project) }
    plugins.withId("com.android.library") { fixNamespace(project) }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
