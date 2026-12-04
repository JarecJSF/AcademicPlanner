# AcademicPlanner

Alternativa abierta e independiente a School Planner, centrada en horarios y fechas automáticas de tareas. Android nativo desde Android 10, offline-first, GPL-3.0-only. Se prevén español e inglés, notas de texto y observaciones, sin gestión de calificaciones.

La base actual es una plantilla Compose/Material 3 de un módulo (`:app`), con `applicationId` y `namespace` `app.jarecjsf.planner`. La versión `0.1.0-dev` identifica el desarrollo, no una entrega estable. Existe un esquema SQLite de referencia; las pantallas académicas, el motor y la persistencia Android están pendientes. El MVP se mantiene en `0.4.0`.

El repositorio Git local está inicializado en `main` para la línea base técnica `0.1.0-dev`. No hay remoto configurado y la publicación en GitHub sigue pendiente. Ver [requisitos](REQUIREMENTS.md), [hoja de ruta](ROADMAP.md) y [decisiones](adr/).
