# ADR 0009: academic-engine

Estado: decisión general aprobada; detalles de implementación sujetos a pruebas.

## Decisión
Motor central, vigencias, excepciones y conflictos; no cambios silenciosos.

Si se selecciona una clase que ya está en curso, la entrega asociada permanece vigente hasta la finalización de esa clase. La regla está aprobada; su implementación y prueba corresponden al futuro motor.

## Consecuencias
Mantener coherencia con requisitos y documentar cambios futuros mediante nuevos ADR.

**Precisión posterior:** [RN-014](../REQUIREMENTS.md#rn-014) conserva la oferta de fecha manual del borrador y la amplía: sin próxima sesión válida, las tareas y recordatorios también pueden quedar sin fecha; los exámenes no. El motor no inventa sesiones. [RN-015](../REQUIREMENTS.md#rn-015) sustituye la mera advertencia del borrador por la prohibición de guardar solapamientos.
