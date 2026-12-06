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

Los [criterios individuales](REQUIREMENTS_TRACEABILITY.md) son escenarios por ejecutar, no resultados. Priorizar RF-050 (copia revisada sin alterar el original), RF-111 (hora del hecho distinta de creación), RF-116 (recuentos sin presencias inferidas), RF-131 (sesiones efectivas sin avisos duplicados), RF-144 (cancelar sin sobrescribir) y RN-014 (sin sesión válida). Para RNF-009, revisar activaciones y trabajo en segundo plano antes de definir una metodología cuantitativa.

### Candidato relacional v1 adaptado

`python -X utf8 -I -B schema/test_schema.py` crea una base en memoria por caso. La suite comprueba también `foreign_key_check` e `integrity_check` al final de cada caso. Las 18 tablas y seis rechazos citados en la evidencia histórica más abajo corresponden al candidato anterior: se conserva su cobertura aplicable, se sustituyen IDs abreviados por UUID, TASK por HOMEWORK y la antigua modalidad relativa por cuatro modalidades con precisión explícita. No se conserva como invariante el antiguo número de tablas.

Pendientes: pruebas de creación/reapertura/migración instrumentadas en API 29 y una API reciente; comparar constraints, FK, defaults, triggers e índices parciales con el candidato y repetir las escrituras negativas. Probar concurrencia al versionar, resolución temporal con reloj controlado, recálculo de reglas ante traslado/cancelación y pruebas A–L. Inyectar fallos antes y después de commit, copia física, acuse de alarma y cada fase de restauración incluyendo sustitución de BD. Comparar archivos, identidades, preferencias y alarmas reales tras recuperación. Nada de esto se acredita con SQLite de escritorio.

Resultado de la validación del candidato adaptado: Python 3.13.0, SQLite 3.45.3, 35 casos satisfactorios; 0 fallos, errores u omisiones. `integrity_check`: `ok`; `foreign_key_check`: ninguna fila.

Las regresiones incluyen el INSERT recíproco sin filas parciales, 17 UUID sin hijos, las dos direcciones de edición de vigencias, purga por destino y rollback de revisión temporal. La restauración lógica compara todas las filas de las 19 tablas académicas en memoria, con tres versiones consecutivas; un ciclo revierte la importación y la cola operativa queda fuera.

Los casos de transacción ejercitan el protocolo de escritura con fixtures: las reglas copiadas reciben nuevos UUID y la cancelación de una ocurrencia deja la regla habilitada y la orden recuperable. No hay un servicio de versionado, consumidor de la cola ni importador implementados. El respaldo restaurará las identidades suministradas, sin disparar una segunda copia automática de reglas.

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

### <a name="aceptacion-avisos"></a>RF-128: aceptación futura de avisos

Escenarios sintéticos con reloj controlado. Son resultados esperados de la [política aprobada](REQUIREMENTS.md#politica-avisos); no son pruebas funcionales ejecutadas.

| Escenario | Preparación y acción | Resultado esperado |
|---|---|---|
| A · Calendario y duración | Entrega el 09-12-2026 a las 16:00 en `America/Guayaquil`. Elegir un día natural a las 10:00, 24 horas o 60 minutos antes. | Respectivamente: 08-12 a las 10:00, 08-12 a las 16:00 y 09-12 a las 15:00, hora académica. |
| B · Solo fecha | Guardar una entrega sin hora; elegir cada modalidad. | Aceptar el día anterior a las 10:00 y el absoluto; impedir horas y minutos exactos. Al releer sigue sin hora de entrega. |
| C · Sin fecha | Crear tarea, recordatorio y examen sin fecha. | Tarea y recordatorio permiten solo absolutos; rechazar el examen sin fecha. |
| D · Retirar fecha | Quitar la fecha de una tarea con relativos y absolutos. | Identificar los relativos y pedir eliminarlos o sustituirlos explícitamente por absolutos. No convertirlos automáticamente; los absolutos existentes conservan instante e identidad. |
| E · Retirar hora | Quitar solo la hora con avisos en las cuatro modalidades. | Mantener días naturales y absolutos válidos. Ofrecer la misma revisión de D únicamente para horas y minutos exactos. |
| F · Aviso pasado | Crear o editar un aviso cuyo instante ya pasó para una actividad futura. | Advertir, permitir modificar o descartar y no programar como futuro; la actividad no pasa a vencida. |
| G · Reinicio | Mezclar avisos futuros válidos, deshabilitados, pendientes de revisión y pasados; reiniciar y repetir la reconciliación. | Restaurar una sola vez los futuros válidos habilitados. No disparar avisos atrasados en ráfaga. |
| H · Viaje | Cambiar la zona del teléfono sin editar la del período. | Se conservan la hora académica y el instante del aviso. |
| I · Nueva zona académica | Cambiar la zona del período con relativos y absolutos, incluyendo un relativo que pase al pasado. | Recalcular los relativos, revisar los inválidos o pasados y conservar el instante de cada absoluto. |
| J · Cambio estacional | Resolver las 02:30 en `Europe/Madrid` el 29-03-2026 y el 25-10-2026. | En marzo no existe esa hora; en octubre hay dos instantes posibles (00:30 y 01:30 UTC). Exigir resolución explícita o dejar pendiente; no desplazar la hora ni elegir un instante silenciosamente. |
| K · Sesión efectiva | Cancelar una clase y reprogramar otra dentro de vigencia; repetir con feriado y fin de período. | Cancelar los avisos de sesiones suprimidas; recalcular solo para sesiones efectivas. No crear actividades ficticias ni aplicarles el preajuste. |
| L · Independencia | Aplicar dos veces el preajuste inicial; personalizarlo, desactivarlo y cambiar el valor global. Editar y deshabilitar uno de varios avisos. | Inicialmente un día natural a las 10:00, sin duplicados ni aviso obligatorio. El ajuste global se aplica al configurar un nuevo aviso; los demás conservan identidad, modalidad, parámetros y habilitación. |

### Antecedentes históricos

En la primera consolidación, el wrapper no pudo descargar Gradle con la JVM IBM Java 8 (`PKIX path building failed`); otro intento no pudo aprovisionar el JDK 25. El alias de Python tampoco proporcionaba un intérprete. El manifiesto disponible entonces era anterior (`1.0`, `allowBackup="true"`). Esos resultados describen el entorno previo a la validación, no la configuración vigente.
