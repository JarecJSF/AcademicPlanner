# Guía de trabajo de AcademicPlanner

## Producto y alcance
AcademicPlanner es un planificador offline-first para Android 10+ bajo GPL-3.0-only. Se prevén horarios, agenda, avisos, asistencia, grabaciones, widgets y exportaciones. Se admiten notas de texto y comentarios; se excluyen calificaciones, puntuaciones y promedios. Consultar [visión](docs/PROJECT_OVERVIEW.md), [requisitos](docs/REQUIREMENTS.md) y [hoja de ruta](docs/ROADMAP.md).

## Arquitectura y datos
- **Existente:** un módulo Gradle `:app`, Kotlin, actividad Jetpack Compose y tema Material Design 3. La plantilla no implementa el planificador.
- **Diseño aprobado:** monolito modular, MVVM + Clean Architecture pragmática + UDF. Mantener responsabilidades separadas y evitar complejidad innecesaria. Se prevén Hilt para inyección, Coroutines y Flow para trabajo asíncrono y estado, Room como fuente única de verdad académica y DataStore para preferencias.
- Centralizar las reglas temporales en el futuro `AcademicCalendarEngine`. Respetar vigencias, excepciones y zona horaria académica del período. Consultar [arquitectura](docs/ARCHITECTURE.md), [base de datos](docs/DATABASE.md) y [ADR](docs/adr/) antes de modificar código.
- SQLite en `snake_case`, identificadores UUID, fechas locales ISO 8601, horas en minutos desde medianoche (1440 solo como fin) e instantes en milisegundos Unix. El SQL candidato no es un esquema exportado por Room. No usar migraciones destructivas en versiones distribuidas.

## Implementación y dependencias
- Antes de implementar cada módulo, comprobar su correspondencia en la [matriz de trazabilidad](docs/REQUIREMENTS_TRACEABILITY.md). Respetar el alcance autorizado y las decisiones aprobadas. No presentar datos ficticios como funcionalidad real; identificar ejemplos y fixtures.
- Código en inglés con las convenciones estándar de Kotlin; recursos de interfaz en español e inglés. Consultar [diseño de UI](docs/UI_DESIGN.md) y [glosario](docs/GLOSSARY.md).
- Usar `gradle/libs.versions.toml`. No añadir ni actualizar dependencias sin autorización. Justificar todo cambio de infraestructura y consultar el [entorno declarado](docs/DEVELOPMENT_SETUP.md).

## Privacidad
Sin publicidad, telemetría, registro obligatorio ni permiso INTERNET inicial. Usar almacenamiento privado, solicitar permisos en contexto y excluir los datos del respaldo automático en la nube y de la transferencia mediante las reglas de Android. No prometer bloqueo universal en todos los fabricantes. El [respaldo manual previsto](docs/BACKUP_FORMAT.md) requiere intervención del usuario.

## Validación y documentación
Aplicar la jerarquía de [REQUIREMENTS.md](docs/REQUIREMENTS.md): decisiones explícitas del propietario, especificación vigente, diseño técnico y ADR, implementación y pruebas. Mantener la transcripción histórica inalterada por decisiones posteriores; registrar cambios semánticos y actualizar su fila de trazabilidad. No publicar el archivo privado de origen ni copiar sus prototipos. La exclusión en `.git/info/exclude` solo protege el clon local.

En Windows, ejecutar Gradle con `.\gradlew.bat` y el JDK indicado por `JAVA_HOME`; no modificar el Java de SPSS. No suprimir errores ni advertencias para conseguir una compilación exitosa.

Distinguir funcionalidades planificadas, implementadas y verificadas. No inventar requisitos originales ni declarar cobertura funcional sin pruebas. Consultar la documentación y los ADR antes de implementar; no modificar decisiones arquitectónicas sin autorización.

Incorporar pruebas para lo implementado y verificar las reglas de negocio. Tras cambios relevantes, comprobar la compilación y ejecutar las pruebas aplicables de [TESTING.md](docs/TESTING.md). No declarar aprobada una prueba que no se ejecutó. Documentar bloqueos y comprobaciones pendientes. Actualizar los documentos afectados y registrar decisiones arquitectónicas mediante ADR. Si requisitos, documentación y código discrepan, informar; no resolver sin consulta contradicciones que requieran una decisión del propietario.

## Git y comunicación
No crear commits, hacer push, publicar ni modificar el historial sin autorización explícita. No usar comandos destructivos sin autorización explícita. Antes de cada commit, revisar los archivos que se incluirán; nunca versionar credenciales, secretos, información personal ni archivos privados. Ver [CONTRIBUTING.md](CONTRIBUTING.md).

Responder en español. Identificar los archivos modificados, explicar los cambios y detallar las pruebas realizadas y sus resultados reales. Informar sobre errores y limitaciones, separar hechos verificados de recomendaciones e identificar las decisiones que requieren aprobación.
