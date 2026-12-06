# ADR 0012: candidato relacional anterior a Room

**Estado:** diseño aprobado por el propietario; DDL y pruebas de escritorio en v1. Complementa 0004, 0005, 0006, 0007 y 0009. No implementa servicios Android. En el proyecto no hay evidencia de BD de usuario ni de un formato de respaldo distribuido; el candidato anterior permanece en Git (`daf2357`). No hay migración ficticia 1→2.

Las etiquetas P1–P8 de la auditoría eran locales a sus apartados. La correspondencia siguiente usa los temas de la propuesta final y, en adelante, nombres únicos:

| Contrato | Requisitos | Decisión física y límite |
|---|---|---|
| ACT (P1) | RF-040/041/053/055/057/088, EXT-AGE-001 | Tarea con materia obligatoria y fecha opcional; examen con título, materia y fecha, hora y duración opcionales. Texto de descripción, anotaciones y temario independiente. Categoría genérica o del mismo tipo, incluso si se modifica la categoría. |
| ASI (P2) | RF-109–117 | Minuto efectivo entero opcional; fecha del hecho independiente de creación. Contar incidencias por oferta y período, no presencias. |
| AVI (P3) | RF-127–135/159, RN-011 | Dos propietarios con FK reales. Conservar las cuatro modalidades de actividad. Múltiples reglas independientes por bloque; cero minutos significa al inicio. Al versionar se copian con UUID nuevos y se reconcilian las ocurrencias. Personalización de regla para una sola sesión diferida. |
| CAL (P4) | RF-003–007/021–036, RN-012/013/015, EXT-MOT-001/002 | Calendario canónico, intervalos discretos, versiones enlazadas y fecha original inmutable de excepción. SQL protege referencias nominales, no decide conflictos, consentimiento ni efectividad de sesiones. |
| VEN (P5) | RF-035/042/043, RN-003/005/006/014 | Solo la tarea admite asignación inteligente. Instante efectivo del vencimiento vinculado y fecha civil original son distintos. Al mantener una entrega tras cancelar, pasar explícitamente a manual y retirar vínculo e instante vinculado. |
| HIS (P6) | RF-008/010–016/020, RN-009/010 | La oferta conserva nombre, abreviatura, color, identidad y nombre mostrado del profesor y aula. El enlace al contacto vivo es opcional. Corregir una instantánea histórica es una acción explícita, nunca una propagación automática. |
| ARC (P7) | RF-048/050/101/120–126/138–144, EXT-SEG-001 | Adjuntos duplicados solo por elección, con UUID, ruta y contenido físicamente independientes. Exportar datos académicos; no reinyectar órdenes operativas desde un ZIP. |
| IDX (P8) | RNF-009, EXT-ARQ-001 | Conservar índices de FK; optimizar consultas identificadas, no imponer un número de tablas ni duplicar índices de unicidad. |
| OPS (transversal) | RF-035/050/131/133–135/144, EXT-ARQ-001 | Registrar efectos externos de forma duradera en la transacción que cambia datos. El diario de sustitución de la BD debe vivir fuera de la propia BD sustituida. |

Se prefirieron instantáneas por oferta a clonar la identidad global; reglas por bloque a materializar todas las sesiones; copias físicas a compartir rutas; y una cola operativa sin FK al propietario a una cascada que perdería las cancelaciones. SQL de escritorio prueba solo persistencia. Dominio, motor, almacenamiento privado, preferencias y servicios tienen responsabilidades distintas. Antes de adoptar Room se exige paridad de creación y migración en **API 29 y una API reciente**. Véanse el [diccionario](../DATABASE.md), el [respaldo](../BACKUP_FORMAT.md) y las [pruebas](../TESTING.md).
