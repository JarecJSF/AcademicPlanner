# Especificación vigente de AcademicPlanner

**Alcance:** planificador nativo para Android 10+, español e inglés, offline-first. No incluye calificaciones, puntuaciones ni promedios; conserva anotaciones de texto. Sin publicidad, suscripciones, funciones bloqueadas mediante pagos, registro obligatorio ni telemetría. Versión de desarrollo `0.1.0-dev`; MVP previsto para `0.4.0`.

**Jerarquía normativa:** (1) decisiones explícitamente aprobadas por el propietario; (2) esta especificación vigente; (3) documentación técnica y ADR; (4) implementación y pruebas. La [SRS saneada](REQUIREMENTS_ORIGINAL.md) conserva la historia y no prevalece sobre decisiones posteriores. La [matriz](REQUIREMENTS_TRACEABILITY.md) enlaza fuentes, aceptación y evidencia; el [registro semántico](REQUIREMENTS_CHANGELOG.md) explica los cambios.

**Lectura:** cada fila contiene la obligación vigente, no una declaración de implementación. «Sustituido → vigente» identifica el reemplazo de la formulación histórica. Los porcentajes de asistencia están diferidos, no los recuentos. La sincronización es una posibilidad futura, no un compromiso del MVP.

## Índice de los 18 grupos consolidados

Los códigos sin guion agrupan requisitos: no son identificadores históricos. Los RNF transversales pueden afectar a todos los grupos.

| ID | Requisito |
|---|---|
| RF01 | Crear, activar, archivar y copiar semestres, materias y horarios sin actividades históricas |
| RF02 | Materias con nombre, abreviatura, color, aula, profesor, parciales y notas |
| RF03 | Profesores con foto y múltiples contactos |
| RF04 | Horario recurrente, historial de vigencias, vistas semanal gráfica, diaria y lista; impedir solapamientos |
| RF05 | Feriados manuales, vacaciones, cancelar y reprogramar sesiones; preguntar qué tareas mover |
| RF06 | Tareas, exámenes y recordatorios unificados; exámenes con fecha, otros sin fecha opcional |
| RF07 | Sugerir próxima sesión efectiva o elegir clase actual; la entrega asociada a la clase en curso permanece vigente hasta que finaliza. La fecha manual no se altera |
| RF08 | Subtareas independientes, categorías, notas, adjuntos, búsqueda y filtros |
| RF09 | Avisos múltiples absolutos o relativos; recuperar tras reinicio; permisos contextuales |
| RF10 | Inicio configurable, calendario y agenda agrupada |
| RF11 | Asistencia solo por incidencias justificables; estimaciones identificadas |
| RF12 | Grabar y reproducir M4A AAC, asociar materia, exportar y eliminar |
| RF13 | Respaldo ZIP JSON validado y restauración con copia preventiva |
| RF14 | Exportar horario PNG PDF ICS |
| RF15 | Widgets próxima clase, pendientes, horario diario, agenda semanal |
| RF16 | Tema claro oscuro sistema, dinámico desde Android 12, 12 colores y personalizados |
| RF17 | Personalización de horario, idioma, zona académica, inicio y calendario |
| RF18 | Asistente opcional, deshacer, accesibilidad y diseño adaptable |

## Períodos académicos

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-001"></a>RF-001 | Vigente | Crear períodos académicos. |
| <a name="rf-002"></a>RF-002 | Vigente | Editar y eliminar períodos. |
| <a name="rf-003"></a>RF-003 | Vigente | Definir fecha de inicio y finalización. |
| <a name="rf-004"></a>RF-004 | Vigente | Establecer un período académico activo. |
| <a name="rf-005"></a>RF-005 | Vigente | Crear subdivisiones, como parciales o quimestres. |
| <a name="rf-006"></a>RF-006 | Vigente | Asociar materias y horarios a un período. |
| <a name="rf-007"></a>RF-007 | Vigente | Archivar períodos finalizados. |
| <a name="rf-008"></a>RF-008 | Vigente | Consultar y restaurar períodos archivados. |
| <a name="rf-009"></a>RF-009 | Vigente | Filtrar información por período académico. |
| <a name="rf-010"></a>RF-010 | Vigente | Copiar materias y horarios de un período anterior sin copiar actividades históricas. |

## Materias

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-011"></a>RF-011 | Vigente | Crear y editar materias; priorizar archivarlas y permitir restaurarlas con su historial. La eliminación definitiva requiere confirmación explícita, respeto a los vínculos existentes y ninguna cascada indiscriminada. |
| <a name="rf-012"></a>RF-012 | Vigente | Asignar un color personalizado. |
| <a name="rf-013"></a>RF-013 | Vigente | Asociar un profesor. |
| <a name="rf-014"></a>RF-014 | Vigente | Registrar aula o ubicación. |
| <a name="rf-015"></a>RF-015 | Vigente | Asociar uno o varios períodos académicos. |
| <a name="rf-016"></a>RF-016 | Vigente | Añadir notas descriptivas. |
| <a name="rf-017"></a>RF-017 | Vigente | Consultar la próxima clase. |
| <a name="rf-018"></a>RF-018 | Vigente | Consultar el horario semanal de la materia. |
| <a name="rf-019"></a>RF-019 | Vigente | Consultar los eventos asociados. |
| <a name="rf-020"></a>RF-020 | Vigente | Definir un nombre abreviado para el horario. |

## Horario de clases

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-021"></a>RF-021 | Vigente | Crear, editar y eliminar bloques de clases. |
| <a name="rf-022"></a>RF-022 | Vigente | Seleccionar uno o varios días de la semana. |
| <a name="rf-023"></a>RF-023 | Vigente | Establecer hora de inicio y finalización. |
| <a name="rf-024"></a>RF-024 | Vigente | Asociar cada bloque con una materia. |
| <a name="rf-025"></a>RF-025 | Vigente | Permitir múltiples clases de una materia en un mismo día. |
| <a name="rf-026"></a>RF-026 | Vigente | Utilizar automáticamente el color de la materia. |
| <a name="rf-027"></a>RF-027 | Vigente | Mostrar el aula correspondiente. |
| <a name="rf-028"></a>RF-028 | Vigente | Mostrar una línea indicadora de la hora actual. |
| <a name="rf-029"></a>RF-029 | Vigente | Navegar entre semanas. |
| <a name="rf-030"></a>RF-030 | Vigente | Personalizar los días visibles. |
| <a name="rf-031"></a>RF-031 | Vigente | Personalizar hora inicial y final visibles e intervalos de representación, sin cambiar las horas reales de clase; conservar las demás preferencias de horario. |
| <a name="rf-032"></a>RF-032 | Vigente | Mostrar nombres completos o abreviados. |
| <a name="rf-033"></a>RF-033 | Vigente | Detectar superposiciones de sesiones efectivas y bloquear el guardado según RN-015. |
| <a name="rf-034"></a>RF-034 | Vigente | Registrar manualmente feriados y días sin clases. |
| <a name="rf-035"></a>RF-035 | Vigente | Cancelar solo la sesión elegida y preguntar qué tareas vinculadas desea reprogramar el usuario. No modificar sus entregas silenciosamente. |
| <a name="rf-036"></a>RF-036 | Vigente | Reprogramar una clase específica. |
| <a name="rf-037"></a>RF-037 | Vigente | Exportar el horario como imagen PNG; los otros formatos se recogen en RF-038 y EXT-POR-001. |
| <a name="rf-038"></a>RF-038 | Vigente | Exportar el horario en formato ICS. |

## Tareas

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-039"></a>RF-039 | Vigente | Crear, editar y eliminar tareas. |
| <a name="rf-040"></a>RF-040 | Vigente | Registrar título y descripción. |
| <a name="rf-041"></a>RF-041 | Vigente | Exigir una materia asociada para guardar una tarea; la fecha sigue siendo opcional. |
| <a name="rf-042"></a>RF-042 | Sustituido → vigente | Sugerir la próxima sesión efectiva de la materia o permitir elegir la clase en curso; en ese caso la entrega permanece vigente hasta el fin de la sesión elegida. Respetar RN-005 y RN-014. |
| <a name="rf-043"></a>RF-043 | Vigente | Modificar manualmente la fecha de entrega. |
| <a name="rf-044"></a>RF-044 | Vigente | Marcar tareas como completadas o pendientes. |
| <a name="rf-045"></a>RF-045 | Vigente | Identificar automáticamente tareas vencidas. |
| <a name="rf-046"></a>RF-046 | Vigente | Crear, editar y eliminar subtareas. |
| <a name="rf-047"></a>RF-047 | Vigente | Completar subtareas individualmente; su estado es independiente del estado de la actividad principal. |
| <a name="rf-048"></a>RF-048 | Vigente | Adjuntar imágenes, documentos y otros archivos. |
| <a name="rf-049"></a>RF-049 | Vigente | Configurar múltiples notificaciones. |
| <a name="rf-050"></a>RF-050 | Vigente | Duplicar mediante formulario de revisión antes del guardado. Asignar UUID nuevo; copiar título, materia, descripción y anotaciones; copiar subtareas pendientes y reiniciar la finalización de la tarea. Revisar o recalcular la entrega; copiar avisos relativos aplicables, no copiar automáticamente avisos absolutos obsoletos y ofrecer copia física opcional de adjuntos con nuevas identidades y rutas independientes. Generar nuevas fechas de auditoría y no modificar el original. |
| <a name="rf-051"></a>RF-051 | Vigente | Consultar el historial de tareas completadas. |

## Exámenes

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-052"></a>RF-052 | Vigente | Crear, editar y eliminar exámenes. |
| <a name="rf-053"></a>RF-053 | Vigente | Registrar título, fecha válida y materia del examen. No guardar un examen sin fecha. |
| <a name="rf-054"></a>RF-054 | Vigente | Establecer hora y duración. |
| <a name="rf-055"></a>RF-055 | Vigente | Asignar una categoría de examen. |
| <a name="rf-056"></a>RF-056 | Vigente | Crear categorías personalizadas. |
| <a name="rf-057"></a>RF-057 | Vigente | Añadir notas y temario. |
| <a name="rf-058"></a>RF-058 | Vigente | Adjuntar archivos. |
| <a name="rf-059"></a>RF-059 | Vigente | Crear subtareas de preparación. |
| <a name="rf-060"></a>RF-060 | Vigente | Configurar múltiples notificaciones. |
| <a name="rf-061"></a>RF-061 | Vigente | Consultar exámenes próximos y realizados. |

## Recordatorios

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-062"></a>RF-062 | Vigente | Crear, editar y eliminar recordatorios. |
| <a name="rf-063"></a>RF-063 | Sustituido → vigente | Registrar título y permitir un recordatorio con fecha o sin ella; admitir avisos absolutos sin fecha de entrega. |
| <a name="rf-064"></a>RF-064 | Vigente | Asignar un color independiente. |
| <a name="rf-065"></a>RF-065 | Vigente | Añadir notas y archivos adjuntos. |
| <a name="rf-066"></a>RF-066 | Vigente | Crear subtareas. |
| <a name="rf-067"></a>RF-067 | Vigente | Marcar recordatorios como completados. |
| <a name="rf-068"></a>RF-068 | Vigente | Configurar notificaciones personalizadas. |
| <a name="rf-069"></a>RF-069 | Vigente | Crear recordatorios sin asociarlos a una materia. |

## Pantalla de inicio

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-070"></a>RF-070 | Vigente | Mostrar la fecha actual. |
| <a name="rf-071"></a>RF-071 | Vigente | Mostrar la clase en curso. |
| <a name="rf-072"></a>RF-072 | Vigente | Mostrar el tiempo restante de la clase. |
| <a name="rf-073"></a>RF-073 | Vigente | Mostrar una barra de progreso de la clase. |
| <a name="rf-074"></a>RF-074 | Vigente | Mostrar las próximas clases. |
| <a name="rf-075"></a>RF-075 | Vigente | Mostrar las tareas y exámenes del día. |
| <a name="rf-076"></a>RF-076 | Vigente | Mostrar eventos próximos. |
| <a name="rf-077"></a>RF-077 | Vigente | Mostrar un resumen gráfico de los próximos siete días. |
| <a name="rf-078"></a>RF-078 | Vigente | Proporcionar acceso rápido a los módulos principales. |
| <a name="rf-079"></a>RF-079 | Vigente | Permitir crear tareas, exámenes y recordatorios. |

## Agenda

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-080"></a>RF-080 | Vigente | Mostrar tareas, exámenes y recordatorios cronológicamente. |
| <a name="rf-081"></a>RF-081 | Vigente | Agrupar eventos por fecha. |
| <a name="rf-082"></a>RF-082 | Vigente | Mostrar los días restantes hasta un evento. |
| <a name="rf-083"></a>RF-083 | Vigente | Identificar eventos vencidos. |
| <a name="rf-084"></a>RF-084 | Vigente | Filtrar por materia. |
| <a name="rf-085"></a>RF-085 | Vigente | Filtrar por tipo de evento. |
| <a name="rf-086"></a>RF-086 | Vigente | Filtrar por estado de cumplimiento. |
| <a name="rf-087"></a>RF-087 | Vigente | Mostrar u ocultar eventos completados. |
| <a name="rf-088"></a>RF-088 | Vigente | Buscar actividades por título, descripción y anotaciones de texto. |
| <a name="rf-089"></a>RF-089 | Vigente | Editar y completar eventos desde la agenda. |
| <a name="rf-090"></a>RF-090 | Vigente | Navegar entre fechas. |

## Calendario

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-091"></a>RF-091 | Vigente | Mostrar un calendario mensual. |
| <a name="rf-092"></a>RF-092 | Vigente | Identificar los días con eventos mediante indicadores de color. |
| <a name="rf-093"></a>RF-093 | Vigente | Consultar las clases de un día seleccionado. |
| <a name="rf-094"></a>RF-094 | Vigente | Consultar los eventos de un día seleccionado. |
| <a name="rf-095"></a>RF-095 | Vigente | Navegar entre meses y años. |
| <a name="rf-096"></a>RF-096 | Vigente | Regresar rápidamente a la fecha actual. |
| <a name="rf-097"></a>RF-097 | Vigente | Crear eventos desde una fecha seleccionada. |
| <a name="rf-098"></a>RF-098 | Vigente | Identificar feriados y días sin clases. |

## Profesores

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-099"></a>RF-099 | Vigente | Crear, editar y eliminar profesores. |
| <a name="rf-100"></a>RF-100 | Vigente | Registrar nombres y apellidos. |
| <a name="rf-101"></a>RF-101 | Vigente | Añadir una fotografía. |
| <a name="rf-102"></a>RF-102 | Vigente | Registrar múltiples números telefónicos. |
| <a name="rf-103"></a>RF-103 | Vigente | Registrar múltiples correos electrónicos. |
| <a name="rf-104"></a>RF-104 | Vigente | Registrar direcciones. |
| <a name="rf-105"></a>RF-105 | Vigente | Registrar horarios de atención. |
| <a name="rf-106"></a>RF-106 | Vigente | Registrar sitios web. |
| <a name="rf-107"></a>RF-107 | Vigente | Consultar las materias asociadas. |
| <a name="rf-108"></a>RF-108 | Vigente | Abrir aplicaciones de llamadas, correo o navegación desde los datos registrados. |

## Asistencia

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-109"></a>RF-109 | Vigente | Registrar faltas, atrasos y salidas anticipadas. |
| <a name="rf-110"></a>RF-110 | Vigente | Asociar un registro a una materia. |
| <a name="rf-111"></a>RF-111 | Sustituido → vigente | Exigir la fecha de la incidencia; su hora efectiva es opcional. Cuando exista, persistirla en minutos desde medianoche. No utilizar created_at como sustituto de la hora del hecho. |
| <a name="rf-112"></a>RF-112 | Vigente | Indicar si una ausencia está justificada. |
| <a name="rf-113"></a>RF-113 | Vigente | Añadir observaciones. |
| <a name="rf-114"></a>RF-114 | Vigente | Editar y eliminar registros. |
| <a name="rf-115"></a>RF-115 | Vigente | Consultar el historial de asistencia. |
| <a name="rf-116"></a>RF-116 | Vigente; porcentajes diferidos | Mostrar recuentos de faltas, atrasos y salidas anticipadas por materia, período, tipo y justificación. Diferir porcentajes de asistencia; la ausencia de una incidencia no acredita presencia verificada. |
| <a name="rf-117"></a>RF-117 | Vigente | Filtrar por período académico. |

## Grabaciones de audio

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-118"></a>RF-118 | Vigente | Grabar audio utilizando el micrófono. |
| <a name="rf-119"></a>RF-119 | Vigente | Pausar y reanudar grabaciones. |
| <a name="rf-120"></a>RF-120 | Vigente | Guardar grabaciones localmente. |
| <a name="rf-121"></a>RF-121 | Vigente | Asociar grabaciones a materias. |
| <a name="rf-122"></a>RF-122 | Vigente | Renombrar grabaciones. |
| <a name="rf-123"></a>RF-123 | Vigente | Reproducir grabaciones. |
| <a name="rf-124"></a>RF-124 | Vigente | Mostrar duración y fecha de grabación. |
| <a name="rf-125"></a>RF-125 | Vigente | Compartir archivos de audio. |
| <a name="rf-126"></a>RF-126 | Vigente | Eliminar grabaciones. |

## Notificaciones

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-127"></a>RF-127 | Vigente | Configurar una hora predeterminada de notificación. |
| <a name="rf-128"></a>RF-128 | Vigente | Para actividades con fecha, ofrecer inicialmente un día natural antes a las 10:00 de la zona académica. Aplicar la [política de avisos](#politica-avisos) según modalidad, precisión del vencimiento y zona. |
| <a name="rf-129"></a>RF-129 | Vigente | Seleccionar fechas y horas personalizadas. |
| <a name="rf-130"></a>RF-130 | Vigente | Configurar múltiples notificaciones por evento. |
| <a name="rf-131"></a>RF-131 | Vigente | Permitir avisos propios antes del inicio de sesiones efectivas; respetar feriados, cancelaciones, reprogramaciones, vigencias y fin del período. No crear eventos ficticios. Implementación funcional prevista en 0.6.0. Permitir múltiples reglas por bloque, incluso al inicio; copiarlas con nuevos UUID al versionarlo y reconciliar las ocurrencias. Personalización por sesión diferida. |
| <a name="rf-132"></a>RF-132 | Vigente | Activar o desactivar notificaciones individualmente. |
| <a name="rf-133"></a>RF-133 | Vigente | Reprogramar notificaciones cuando se edite un evento. |
| <a name="rf-134"></a>RF-134 | Vigente | Cancelar notificaciones de eventos completados o eliminados. |
| <a name="rf-135"></a>RF-135 | Vigente | Tras reiniciar el teléfono, restaurar solo las notificaciones futuras válidas y habilitadas, sin emitir una ráfaga de avisos vencidos. |
| <a name="rf-136"></a>RF-136 | Vigente | Abrir el evento correspondiente al pulsar una notificación. |
| <a name="rf-137"></a>RF-137 | Vigente | Comprobar los permisos necesarios para las notificaciones. |

## Copias de seguridad

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-138"></a>RF-138 | Vigente | Exportar una copia de seguridad completa. |
| <a name="rf-139"></a>RF-139 | Vigente | Incluir materias, horarios y eventos. |
| <a name="rf-140"></a>RF-140 | Vigente | Incluir archivos adjuntos y grabaciones. |
| <a name="rf-141"></a>RF-141 | Vigente | Incluir preferencias de configuración. |
| <a name="rf-142"></a>RF-142 | Vigente | Importar una copia de seguridad. |
| <a name="rf-143"></a>RF-143 | Vigente | Validar la integridad de la copia antes de restaurarla. |
| <a name="rf-144"></a>RF-144 | Vigente | Advertir explícitamente antes de sobrescribir datos; validar antes de restaurar, crear copia preventiva, restaurar de forma segura y reconciliar los efectos externos. |
| <a name="rf-145"></a>RF-145 | Vigente | Permitir seleccionar la ubicación de almacenamiento. |
| <a name="rf-146"></a>RF-146 | Vigente | Identificar la versión del formato de respaldo. |

## Widgets de Android

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-147"></a>RF-147 | Vigente | Mostrar en el widget la próxima clase efectiva. |
| <a name="rf-148"></a>RF-148 | Vigente | Proporcionar un widget de tareas pendientes. |
| <a name="rf-149"></a>RF-149 | Vigente | Proporcionar un widget de horario diario; la agenda semanal es un widget distinto. |
| <a name="rf-150"></a>RF-150 | Vigente | Actualizar los widgets cuando cambien los datos. |
| <a name="rf-151"></a>RF-151 | Vigente | Abrir la sección correspondiente al pulsar un widget. |
| <a name="rf-152"></a>RF-152 | Vigente | Adaptar los widgets al tamaño disponible. |
| <a name="rf-153"></a>RF-153 | Vigente | Adaptar los widgets al tema del sistema. |

## Configuración y personalización

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rf-154"></a>RF-154 | Vigente | Seleccionar tema claro, oscuro o del sistema. |
| <a name="rf-155"></a>RF-155 | Vigente | Utilizar colores dinámicos de Android en dispositivos compatibles. |
| <a name="rf-156"></a>RF-156 | Vigente | Seleccionar formato horario de 12 o 24 horas. |
| <a name="rf-157"></a>RF-157 | Vigente | Configurar el primer día de la semana. |
| <a name="rf-158"></a>RF-158 | Vigente | Configurar las preferencias del horario. |
| <a name="rf-159"></a>RF-159 | Vigente | Configurar notificaciones predeterminadas. |
| <a name="rf-160"></a>RF-160 | Vigente | Seleccionar el idioma de la aplicación. |
| <a name="rf-161"></a>RF-161 | Vigente | Consultar la versión instalada. |
| <a name="rf-162"></a>RF-162 | Vigente | Consultar la licencia de código abierto. |
| <a name="rf-163"></a>RF-163 | Vigente | Acceder al repositorio del proyecto. |

## Requisitos no funcionales

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rnf-001"></a>RNF-001 | Vigente | Funcionamiento sin Internet. |
| <a name="rnf-002"></a>RNF-002 | Vigente | No exigir cuentas de usuario. |
| <a name="rnf-003"></a>RNF-003 | Vigente | No incorporar rastreadores publicitarios. |
| <a name="rnf-004"></a>RNF-004 | Vigente | Conservar datos después de cerrar la aplicación. |
| <a name="rnf-005"></a>RNF-005 | Vigente | Evitar registros inconsistentes o referencias inválidas. |
| <a name="rnf-006"></a>RNF-006 | Vigente | Interfaz basada en Material Design 3. |
| <a name="rnf-007"></a>RNF-007 | Vigente | Compatibilidad con tamaños de texto y lectores de pantalla. |
| <a name="rnf-008"></a>RNF-008 | Vigente | Código modular y documentado. |
| <a name="rnf-009"></a>RNF-009 | Vigente | Minimizar procesos innecesarios en segundo plano; evitar consultas continuas y sondeos injustificados. Usar programación adecuada a Android. No fijar objetivos cuantitativos sin metodología de medición. |
| <a name="rnf-010"></a>RNF-010 | Vigente | Permitir instalación mediante APK. |
| <a name="rnf-011"></a>RNF-011 | Vigente | Publicar el código en el repositorio público de GitHub bajo GPL-3.0-only. |
| <a name="rnf-012"></a>RNF-012 | Vigente | Conservar los datos al instalar nuevas versiones. |
| <a name="rnf-013"></a>RNF-013 | Vigente | Solicitar únicamente permisos necesarios. |
| <a name="rnf-014"></a>RNF-014 | Vigente | No depender de servicios externos para funciones esenciales. |

## Reglas de negocio

| ID | Estado normativo | Obligación vigente |
|---|---|---|
| <a name="rn-001"></a>RN-001 | Vigente | Una clase debe tener una hora de finalización posterior a su hora de inicio. |
| <a name="rn-002"></a>RN-002 | Vigente | Una materia puede tener múltiples bloques de clases. |
| <a name="rn-003"></a>RN-003 | Sustituido → vigente | La sugerencia automática usa la próxima clase efectiva de la materia; el usuario puede elegir la clase en curso. En ese caso la entrega permanece vigente hasta que termina. |
| <a name="rn-004"></a>RN-004 | Vigente | Los feriados y cancelaciones se excluirán del cálculo de próximas clases. |
| <a name="rn-005"></a>RN-005 | Vigente | Una fecha de entrega modificada manualmente no deberá sobrescribirse automáticamente. |
| <a name="rn-006"></a>RN-006 | Vigente | Ninguna actividad completada aparece como vencida. Calcular dinámicamente los estados temporales conforme al reloj, zona académica y reglas de vencimiento. |
| <a name="rn-007"></a>RN-007 | Vigente | Los recordatorios podrán existir sin materia asociada. |
| <a name="rn-008"></a>RN-008 | Vigente | Una actividad asociada hereda por defecto el color de su materia; permitir personalizar su color. Una actividad sin materia puede tener color independiente. |
| <a name="rn-009"></a>RN-009 | Vigente | El archivado de un período conservará sus registros históricos. |
| <a name="rn-010"></a>RN-010 | Vigente | Exigir confirmación explícita antes de una eliminación definitiva y preservar integridad referencial. No aplicar cascadas indiscriminadas; priorizar archivo y restauración de materias con historial. |
| <a name="rn-011"></a>RN-011 | Vigente | Los cambios de fecha deberán actualizar las notificaciones correspondientes. |
| <a name="rn-012"></a>RN-012 | Vigente | Una clase cancelada no eliminará las demás clases recurrentes. |
| <a name="rn-013"></a>RN-013 | Vigente | Las clases recurrentes respetarán las fechas del período académico. |
| <a name="rn-014"></a>RN-014 | Vigente | Si no existe próxima sesión efectiva válida, ofrecer una fecha manual. Permitir tareas y recordatorios sin fecha, pero exigir una fecha válida para exámenes. No inventar sesiones ni asignar fechas fuera de las reglas académicas. |
| <a name="rn-015"></a>RN-015 | Sustituido → vigente | Informar del conflicto e impedir guardar clases superpuestas. Comparar sesiones efectivas, incluidas excepciones, y conservar la validez de bloques consecutivos. |

### <a name="politica-avisos"></a>Política temporal de avisos de actividades (RF-127–RF-135, RF-159 y RN-011)

| Modalidad seleccionada | Referencia mínima | Cálculo |
|---|---|---|
| Días naturales antes | Fecha de entrega | Restar fechas de calendario en la zona académica y combinar el resultado con la hora local elegida. Un día natural no equivale necesariamente a 24 horas. |
| Horas exactas antes | Fecha y hora de entrega | Restar las horas de tiempo transcurrido al instante efectivo de vencimiento. |
| Minutos exactos antes | Fecha y hora de entrega | Restar los minutos de tiempo transcurrido al mismo instante efectivo. |
| Fecha y hora absoluta personalizada | Ningún vencimiento | Conservar el instante elegido, independiente de la entrega. |

El preajuste inicial es **un día natural antes a las 10:00**: configurable globalmente, modificable por aviso y desactivable. Aplicarlo no añade un aviso obligatorio ni duplica los existentes. Cada aviso de una actividad conserva identidad, modalidad, configuración y habilitación independientes.

Con fecha y hora están disponibles las cuatro modalidades. Con solo fecha se permiten días naturales y absolutos; nunca se asigna una hora artificial al vencimiento. Sin fecha solo se permiten absolutos; tareas y recordatorios pueden carecer de fecha, los exámenes no.

Al retirar la fecha, identificar los relativos afectados, informar al usuario y permitir eliminarlos o sustituirlos explícitamente por absolutos; conservar los absolutos existentes. Al retirar solo la hora, aplicar la misma revisión a horas y minutos exactos y mantener los demás avisos válidos. No convertir avisos automáticamente.

Al crear o editar, si el instante ya pasó, advertir y ofrecer modificar o descartar el aviso; no programarlo silenciosamente como futuro. Que haya pasado un aviso no implica que la actividad haya vencido. Al reiniciar, restaurar los avisos futuros válidos y habilitados; ni el reinicio ni la reconciliación emiten ráfagas de avisos pasados.

Los relativos usan la zona del período: un cambio de zona del dispositivo no desplaza las horas académicas. Al cambiar explícitamente la zona académica, recalcular los relativos afectados, mantener los instantes absolutos y revisar resultados inválidos o pasados. Una hora local inexistente o repetida exige resolución explícita: sin ella el aviso queda pendiente de revisión, sin ajuste silencioso.

RF-131 programa avisos propios de sesiones efectivas según vigencias, feriados, cancelaciones, reprogramaciones y fin del período. No crea eventos ficticios ni hereda el preajuste de actividades. El [candidato físico](DATABASE.md) representa estos contratos; el cálculo y la programación Android están pendientes.

## Extensiones aprobadas (serie independiente)

Son cláusulas complementarias, no elementos históricos adicionales. Los criterios son de aceptación futura, no resultados de pruebas.

### <a name="ext-dat-001"></a>EXT-DAT-001 · Representación de datos

Usar UUID para identificadores de entidades y snake_case en SQLite. Guardar fechas locales ISO 8601, instantes Unix en milisegundos, horas en minutos desde medianoche y enumeraciones como texto. Asociar la zona académica al período.

La oferta académica conserva instantáneas por período del nombre, abreviatura, color, identidad y presentación del profesor y aula predeterminada. Editar los datos globales no corrige la historia: una corrección histórica requiere una acción explícita. Al copiar una estructura no se copian actividades históricas. Ver [ADR 0012](adr/0012-relational-candidate.md).

**Aceptación:** Inspeccionar tipos y conversiones; probar ida y vuelta de fecha, minuto, instante y zona sin confundir hora local con instante. Ver [detalle técnico](DATABASE.md).

### <a name="ext-mot-001"></a>EXT-MOT-001 · Identidad e historial

Identificar sesión por bloque y fecha original incluso tras reprogramar. Versionar bloques por vigencias y ejecutar lectura, validación y escritura en una transacción.

**Aceptación:** Cambiar la vigencia: el pasado sigue consultable; reprogramar conserva la identidad; un fallo no deja media actualización. Ver [detalle técnico](DATABASE.md).

### <a name="ext-mot-002"></a>EXT-MOT-002 · Límites del horario

No admitir inicialmente bloques que crucen medianoche; 1440 solo como fin. Exigir autorización explícita al reprogramar hacia un feriado.

**Aceptación:** Rechazar un bloque que atraviesa dos días; probar el destino feriado con y sin autorización. Ver [detalle técnico](DATABASE.md).

### <a name="ext-mot-003"></a>EXT-MOT-003 · Motor temporal

Centralizar sesiones y vencimientos en AcademicCalendarEngine con reloj inyectable y zona del período. Una fecha sin hora vence al finalizar el día académico; aplicar RN-006.

**Aceptación:** Con reloj controlado, cruzar fin de sesión y fin de día sin editar registros; comparar las agrupaciones antes y después. Ver [detalle técnico](ARCHITECTURE.md).

### <a name="ext-age-001"></a>EXT-AGE-001 · Actividades y avisos

Unificar tareas, exámenes y recordatorios con detalles de examen separados. Admitir tareas y recordatorios sin fecha con avisos absolutos. Una entrega sin hora admite días naturales con hora local configurable y absolutos; solo una entrega con fecha y hora admite anticipos exactos. Ver [política de avisos](#politica-avisos).

**Aceptación:** Crear cada tipo sin fecha; solo el examen se rechaza. Probar avisos absolutos y relativos con y sin vencimiento. Ver [detalle técnico](DATABASE.md).

### <a name="ext-ux-001"></a>EXT-UX-001 · Navegación e Inicio

Ofrecer Inicio, Horario, Agenda, Calendario y Más; adaptar navegación en pantallas grandes. Permitir activar, desactivar y reordenar tarjetas de Inicio.

**Aceptación:** Abrir los cinco destinos en ambos tamaños; ocultar, recuperar y mover una tarjeta. Ver [detalle técnico](UI_DESIGN.md).

### <a name="ext-ux-002"></a>EXT-UX-002 · Horario, color y agenda

Ofrecer horario semanal gráfico, diario y lista semanal; configurar días, densidad, intervalos 15/30/60, aulas, profesores y línea actual. Ofrecer doce colores y colores personalizados. Agrupar agenda en vencidas, hoy, mañana, próximamente, sin fecha y completadas; gestos rápidos sin borrado directo.

**Aceptación:** Alternar tres vistas y preferencias sin editar bloques; elegir color personalizado; contrastar seis grupos; ningún gesto rápido elimina directamente. Ver [detalle técnico](UI_DESIGN.md).

### <a name="ext-ux-003"></a>EXT-UX-003 · Interacción contextual

Formularios progresivos con creación contextual. Calendario con eventos y feriados inicialmente visibles y clases opcionales. Ficha de materia con General, Horario, Actividades, Asistencia y Audios. Asistente opcional de cuatro pasos y acciones reversibles cuando corresponda.

**Aceptación:** Crear desde una materia, cambiar clases visibles, recorrer cinco pestañas, omitir o terminar cuatro pasos y deshacer una acción reversible. Ver [detalle técnico](UI_DESIGN.md).

### <a name="ext-asi-001"></a>EXT-ASI-001 · Asistencia por incidencias

Registrar solo incidencias; distinguir las estimaciones de los hechos verificados. Aplicar RF-111 y RF-116; no tratar ausencia de datos como asistencia.

**Aceptación:** Comparar un período sin registros con otro con incidencias: ninguno justifica inferir presencia verificada. Ver [detalle técnico](DATABASE.md).

### <a name="ext-por-001"></a>EXT-POR-001 · Portabilidad

Grabar M4A con AAC; exportar horarios PNG, PDF e ICS respetando excepciones y zona. Ofrecer cuatro widgets: próxima clase, tareas pendientes, horario diario y agenda semanal.

**Aceptación:** Inspeccionar contenedor y códec; abrir cada formato; distinguir los cuatro widgets y sus contenidos. Ver [detalle técnico](TESTING.md).

### <a name="ext-seg-001"></a>EXT-SEG-001 · Respaldo manual

ZIP + JSON mediante SAF, manifiesto e inventario versionados, SHA-256 por entrada según el formato. Validar antes de restaurar, rechazar rutas inseguras, duplicados y tamaños excesivos; respaldo preventivo y recuperación ante interrupción; reconciliar alarmas y widgets.

**Aceptación:** Alterar una entrada o introducir traversal: rechazar sin reemplazar datos. Interrumpir una restauración y comprobar recuperación de datos, preferencias y multimedia. Ver [detalle técnico](BACKUP_FORMAT.md).

### <a name="ext-seg-002"></a>EXT-SEG-002 · Privacidad

Sin cuenta obligatoria, publicidad, suscripciones, funciones bloqueadas mediante pagos ni telemetría. Offline-first, sin INTERNET ni respaldo automático inicialmente. Almacenamiento privado sin contraseña interna ni cifrado adicional inicial. Multimedia fuera de SQLite, rutas relativas; permisos contextuales. Sincronización entre dispositivos solo como posibilidad futura.

**Aceptación:** Inspeccionar manifiesto, rutas y modelo; probar flujos esenciales offline sin cuenta ni pagos y solicitar permisos solo al usar la función. Ver [detalle técnico](ARCHITECTURE.md).

### <a name="ext-arq-001"></a>EXT-ARQ-001 · Arquitectura Android

Android 10+, Kotlin, Compose y Material 3. Un módulo Gradle principal, MVVM, Clean pragmática y UDF. Room para datos, Hilt para inyección, DataStore para preferencias, Coroutines y Flow; sin migraciones destructivas en versiones distribuidas. AlarmManager para avisos y WorkManager para procesos diferibles.

**Aceptación:** Revisar límites de responsabilidades y flujo de estado; probar migración conservando datos; diferenciar alarma y reconciliación diferible. Ver [detalle técnico](ARCHITECTURE.md).

### <a name="ext-dev-001"></a>EXT-DEV-001 · Desarrollo y entrega

Desarrollo incremental; código en inglés, interfaz prevista en español e inglés, dependencias en libs.versions.toml. Documentación Markdown y ADR versionados; licencia GPL-3.0-only, repositorio público, línea base 0.1.0-dev y MVP previsto en 0.4.0.

**Aceptación:** Inspeccionar catálogo, fuentes, documentación, licencia y hoja de ruta; distinguir hito planificado de entrega verificada. Ver [detalle técnico](ROADMAP.md).
