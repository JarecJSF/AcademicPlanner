# Pruebas y aceptación
Desde la raíz en Windows:

```powershell
.\gradlew.bat clean --offline
.\gradlew.bat assembleDebug --offline
.\gradlew.bat testDebugUnitTest --offline
.\gradlew.bat lintDebug --offline
python -I -B schema/test_schema.py
```

Si no existe un intérprete `python`, comprobar `py`. El script solo prueba SQLite en memoria; no acredita compatibilidad con Room. La prueba unitaria Android actual comprueba una suma. La instrumentada de plantilla comprueba el paquete y requiere autorización para ejecutarse en dispositivo. Los criterios siguientes se refieren al producto previsto.

| Área | Aceptación pendiente en Android |
|---|---|
| Offline | Crear y consultar en modo avión, reiniciar sin pérdida |
| Horario | Rechazar solapamiento, permitir consecutivas, vigencias disjuntas, excepciones y feriados; conservar historial |
| Motor | Próxima clase; entrega vigente hasta el fin de la clase en curso seleccionada; fin de semestre, cambio de zona, reprogramación y cancelación selectiva |
| Agenda | Sin fecha, examen obligatorio, subtareas independientes, deshacer y avisos |
| Notificaciones | Múltiples, reinicio, permiso denegado, cambios de fecha y hora |
| Datos | Archivar sin pérdida, copia de semestre, migraciones Room sin destrucción |
| Respaldo | Round trip, corrupción, ZIP traversal, interrupción y restauración preventiva |
| Multimedia | AAC M4A, adjuntos, permisos, falta de espacio |
| Exportación | PNG PDF ICS válidos; excepciones y zonas correctas |
| UI | Idiomas, temas, personalización persistente, TalkBack, fuente grande y rotación |
| Widgets | Actualización tras cambios y reinicio |
| Privacidad | Sin INTERNET, respaldo automático, cuenta ni telemetría; se permiten anotaciones de texto |

Pruebas unitarias del motor, integración DAO y migraciones, instrumentación Compose y pruebas manuales API29 y versiones recientes. No se han ejecutado todavía.

Tras compilar, inspeccionar el manifiesto combinado de depuración: paquete, versión, `allowBackup="false"`, referencias a ambos XML y ausencia de `android.permission.INTERNET`. Un manifiesto de una compilación anterior no valida los cambios. Pendiente en dispositivos: comprobar respaldo/restauración del sistema en API 29–30 y, desde API 31, nube y transferencia entre dispositivos en fabricantes representativos. El comportamiento de una herramienta de migración del fabricante no se puede garantizar solo por inspección del XML.

### Validación de 0.1.0-dev

**Entorno validado:** `JAVA_HOME` persistente de usuario apunta al JBR de Android Studio. En Windows el wrapper arrancó con JDK 25.0.4; `java -version` del shell siguió resolviendo al Java 8 de SPSS, que se conserva. La compilación limpia de depuración en modo offline generó el APK. El XML JUnit confirmó una prueba de plantilla ejecutada y aprobada (`ExampleUnitTest.addition_isCorrect`).

**Antes de la limpieza de recursos:** lint informó 0 errores y 12 advertencias: 7 colores XML sin uso, 1 etiqueta redundante, 3 avisos de dependencias y 1 detector incompatible. El detector procede del artefacto **resuelto** `androidx.lifecycle:lifecycle-runtime-android:2.9.4`. Se omitieron `UnsafeLifecycleWhenUsage` y `RepeatOnLifecycleWrongUsage`. Investigar la compatibilidad por separado antes de introducir funcionalidades académicas dependientes del ciclo de vida; una tarea lint exitosa no acredita esas dos comprobaciones.

**Privacidad y datos:** el manifiesto debug empaquetado no solicita `android.permission.INTERNET`, declara `allowBackup="false"` y referencia las reglas de respaldo y extracción para nube y transferencia. El script SQLite en memoria pasó para las 18 tablas del esquema de referencia. Room todavía no está implementado. Siguen sin verificarse la variante release, la instrumentación y la transferencia real entre dispositivos.

**Después de la limpieza:** tras `clean --offline`, las tres tareas debug finalizaron con código 0. Se generó `app/build/outputs/apk/debug/app-debug.apk`. El informe JUnit volvió a registrar 1 prueba ejecutada y aprobada, sin errores ni omisiones. `app/build/reports/lint-results-debug.html` registró **0 errores y 4 advertencias**: 3 `GradleDependency` y 1 `ObsoleteLintCustomCheck`. Desaparecieron `RedundantLabel` y los 7 `UnusedResources` sin introducir supresiones. El manifiesto empaquetado conservó la configuración de privacidad y `MainActivity` heredó la etiqueta de la aplicación. La prueba SQLite terminó con código 0 (18 tablas, 6 rechazos esperados, cascadas, subtareas independientes e integridad).

### Antecedentes históricos

En la primera consolidación, el wrapper no pudo descargar Gradle con la JVM IBM Java 8 (`PKIX path building failed`); otro intento no pudo aprovisionar el JDK 25. El alias de Python tampoco proporcionaba un intérprete. El manifiesto disponible entonces era anterior (`1.0`, `allowBackup="true"`). Esos resultados describen el entorno previo a la validación, no la configuración vigente.
