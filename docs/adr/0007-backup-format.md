# ADR 0007: backup-format

Estado: decisión general aprobada; detalles de implementación sujetos a pruebas.

## Decisión
Respaldo manual ZIP + JSON mediante Storage Access Framework, SHA-256, validación y copia preventiva. Pendiente de implementar; no depende del respaldo automático de Android.

## Consecuencias
Mantener coherencia con requisitos y documentar cambios futuros mediante nuevos ADR.

**Precisión posterior:** la validación y la copia preventiva no sustituyen la advertencia explícita antes de sobrescribir ([RF-144](../REQUIREMENTS.md#rf-144)). El [formato candidato](../BACKUP_FORMAT.md) conserva pendientes los límites de tamaño y el diseño del diario de recuperación.
