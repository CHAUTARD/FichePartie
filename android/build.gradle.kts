// build.gradle.kts (Racine)

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// ... Autres configurations ...

// Déplacez la tâche clean ici pour une meilleure pratique
tasks.register<Delete>("clean") {
    // Utilisation de .get() car le répertoire est déjà configuré
    delete(rootProject.layout.buildDirectory.get())
}