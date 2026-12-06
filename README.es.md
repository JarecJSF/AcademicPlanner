# AcademicPlanner

[English](README.md) · Español

AcademicPlanner es un proyecto Android nativo para estudiantes que organizan su trabajo en torno al horario de clases. Su primer objetivo es sugerir una fecha de entrega a partir de la próxima clase que realmente se impartirá, teniendo en cuenta feriados, cancelaciones y reprogramaciones.

> **Desarrollo temprano · `0.1.0-dev` · No está preparado para uso cotidiano.** La aplicación abre una pantalla de ejemplo. Todavía no permite guardar un horario ni llevar el seguimiento de tareas.

## Qué funciona hoy

El único módulo `:app` (`app.jarecjsf.planner`) usa Kotlin, Jetpack Compose y Material 3 para mostrar un saludo con tema claro u oscuro según el sistema. Es compatible desde **Android 10 (API 29)**. El proyecto incluye un [esquema SQLite de referencia (19 tablas académicas y una de operaciones locales)](schema/schema_v1.sql) y una [prueba en memoria con Python](schema/test_schema.py). La aplicación aún no usa ese esquema.

## Funcionalidades y arquitectura previstas

- Gestionar semestres, materias, profesores y clases recurrentes. Vincular una tarea a una clase o conservar una fecha de entrega manual. Si el estudiante elige una clase en curso, la entrega permanece vigente hasta que esa clase termina.
- Organizar tareas, exámenes y recordatorios con notas de texto, subtareas, adjuntos y avisos. **Se excluyen las calificaciones, puntuaciones y promedios académicos; se conservan las anotaciones de texto.**
- Añadir registros de asistencia, grabaciones, vistas de calendario, widgets, exportación del horario y respaldos manuales. Se prevén español e inglés para la interfaz de la aplicación.

El diseño mantiene un único módulo Gradle y separa las responsabilidades de interfaz, dominio y datos: MVVM, Clean Architecture pragmática y flujo unidireccional de datos. **Room** para registros académicos, **DataStore** para preferencias, **Hilt** para inyección de dependencias y **`AcademicCalendarEngine`** para las reglas del horario están previstos, no implementados. El MVP sigue previsto para `0.4.0`.

## Privacidad

El diseño prioriza el funcionamiento sin conexión: sin cuenta, publicidad ni telemetría. El manifiesto de depuración verificado no solicita el permiso `INTERNET` y desactiva el respaldo automático de Android. Las reglas de extracción excluyen los datos de la aplicación de la copia en la nube y de la transferencia entre dispositivos; no se ha verificado el comportamiento real entre fabricantes. Está previsto el respaldo ZIP + JSON iniciado por el usuario mediante el selector de archivos del sistema.

## Compilar la aplicación de depuración

Abrir la raíz del proyecto en Android Studio con Android SDK 37 y JDK 25 disponibles. En Windows, apuntar `JAVA_HOME` al JDK 25 y ejecutar el wrapper incluido desde la raíz:

```powershell
.\gradlew.bat assembleDebug
```

En macOS o Linux, usar `./gradlew assembleDebug`. El APK se genera en `app/build/outputs/apk/debug/app-debug.apk`. Si las dependencias necesarias ya están en caché, se puede añadir `--offline`. Consultar el [entorno de desarrollo](docs/DEVELOPMENT_SETUP.md) y las [pruebas](docs/TESTING.md).

## Documentación y contribuciones

La línea base técnica `0.1.0-dev` está disponible en `main` en el repositorio público de GitHub. La publicación del código no convierte la aplicación en una versión estable.

Consultar la [visión del proyecto](docs/PROJECT_OVERVIEW.md), los [requisitos vigentes](docs/REQUIREMENTS.md) y la [hoja de ruta](docs/ROADMAP.md). La [especificación histórica saneada](docs/REQUIREMENTS_ORIGINAL.md) conserva 192 enunciados originales. La [matriz de trazabilidad](docs/REQUIREMENTS_TRACEABILITY.md) enlaza cada uno con su tratamiento actual y criterio de aceptación; el [registro de cambios de requisitos](docs/REQUIREMENTS_CHANGELOG.md) explica las decisiones posteriores. Las extensiones se registran por separado. Para los detalles técnicos, consultar la [arquitectura](docs/ARCHITECTURE.md), el [diseño de datos](docs/DATABASE.md) y los [registros de decisiones](docs/adr/).

Antes de proponer cambios, leer la [guía de contribución](CONTRIBUTING.md) y las [instrucciones del proyecto](AGENTS.md).

## Licencia

AcademicPlanner se distribuye bajo [GPL-3.0-only](LICENSE): exclusivamente la versión 3 de la Licencia Pública General de GNU.
