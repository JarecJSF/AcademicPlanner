# ADR 0004: room-database

Estado: decisión general aprobada; detalles de implementación sujetos a pruebas.

## Decisión
Room SQLite, DataStore, migraciones no destructivas.

## Consecuencias
Mantener coherencia con requisitos y documentar cambios futuros mediante nuevos ADR.

**Aclaración posterior del propietario:** la decisión de usar Room no resuelve la representación de la hora opcional del hecho (RF-111) ni la de los avisos de sesiones (RF-131). Ambas adaptaciones y la verificación de borrados con historial se mantienen como [deuda previa a Room](../DATABASE.md).
