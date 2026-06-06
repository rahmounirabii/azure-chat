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
    project.evaluationDependsOn(":app")
}

// Certains plugins (zego_express_engine) déclarent un compileSdk ancien ;
// on aligne toutes les libs Android sur le compileSdk de l'app, APRÈS leur
// propre configuration (certains sous-projets sont déjà évalués à cause de
// evaluationDependsOn(":app") → on gère les deux cas).
subprojects {
    fun overrideCompileSdk(p: Project) {
        p.extensions
            .findByType(com.android.build.gradle.LibraryExtension::class.java)
            ?.apply { compileSdk = 36 }
    }
    if (state.executed) {
        overrideCompileSdk(this)
    } else {
        afterEvaluate { overrideCompileSdk(this) }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
