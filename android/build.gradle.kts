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

// Ép toàn bộ các plugin sử dụng SDK 35 để tránh file android-34 bị hỏng
subprojects {
    afterEvaluate {
        val project = this
        if (project.hasProperty("android")) {
            val android = project.extensions.getByName("android")
            try {
                val method = android.javaClass.getMethod("compileSdkVersion", Object::class.java)
                method.invoke(android, 35) // Chuyển sang 35
                
                val targetMethod = android.javaClass.getMethod("targetSdkVersion", Object::class.java)
                // Một số plugin dùng property khác, check trước khi invoke
            } catch (e: Exception) {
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
