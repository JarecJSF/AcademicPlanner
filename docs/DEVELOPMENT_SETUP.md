# Entorno de desarrollo

Abrir la raíz existente de AcademicPlanner en Android Studio; no crear otro proyecto. En Windows se usa `gradlew.bat`. El módulo `:app` declara `app.jarecjsf.planner` como identificador y espacio de nombres.

| Configuración declarada | Fuente |
|---|---|
| Gradle 9.6.0 | `gradle/wrapper/gradle-wrapper.properties` |
| AGP 9.5.3; Kotlin 2.2.10 para el plugin Compose; Compose BOM 2026.02.01; Activity Compose 1.8.0 | `gradle/libs.versions.toml` (Material 3 y Compose UI usan la BOM) |
| JVM del daemon 25; compatibilidad Java del módulo 11 | `gradle/gradle-daemon-jvm.properties`, `app/build.gradle.kts` |
| compileSdk 37, targetSdk 37, minSdk 29 (Android 10); versión 0.1.0-dev, código 1 | `app/build.gradle.kts` |

Se necesita un entorno con JVM compatible para lanzar el wrapper, la JVM del daemon y el SDK Android correspondiente. Platform Tools y un dispositivo son pertinentes para pruebas posteriores. `local.properties` es local. Las versiones declaradas no acreditan que el entorno esté instalado o que la sincronización haya concluido. Usar las tareas de [TESTING.md](TESTING.md); no instalar ni actualizar dependencias como corrección automática. Git no es requisito para esas pruebas.
