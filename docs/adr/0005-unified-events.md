# ADR 0005: unified-events

Estado: decisión general aprobada; detalles de implementación sujetos a pruebas.

## Decisión
Tabla común, detalles de examen separados; subtareas independientes.

## Consecuencias
Mantener coherencia con requisitos y documentar cambios futuros mediante nuevos ADR.

**Alcance aclarado en la consolidación:** la unificación es de tareas, exámenes y recordatorios. Una clase no debe convertirse en un evento ficticio para programar su aviso. Al [duplicar una tarea](../REQUIREMENTS.md#rf-050) se revisa la copia antes de guardarla, con identidad y auditoría nuevas; no se cambia el original.
