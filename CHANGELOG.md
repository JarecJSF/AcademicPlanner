# Cambios
## Sin publicar
Consolidación documental y esquema SQL candidato v1.

### 0.1.0-dev (desarrollo)
- Adaptado el candidato SQLite v1 y ampliada su suite en memoria: instantáneas por oferta, tareas con materia obligatoria, reglas de avisos separadas y operaciones externas recuperables. Sin integración Android.
- Recuperados y consolidados documentalmente 192 elementos históricos y 14 extensiones independientes. Se incorporan transcripción saneada, matriz individual y [registro semántico](docs/REQUIREMENTS_CHANGELOG.md). El esquema SQLite sigue siendo de referencia; no se implementaron funciones académicas en esta consolidación.
- Documentada la plantilla Android existente con un único módulo `:app`; MVP previsto para `0.4.0`.
- Desactivado el respaldo automático y declaradas exclusiones para nube y transferencia.
- Ampliadas las exclusiones de archivos locales, de firma y compilación.
- Confirmada la licencia GPL-3.0-only; incorporadas guía de agentes y matriz de trazabilidad pendiente de cotejo.
- Registrados los intervalos originales de requisitos y reglas sin atribuirles enunciados ni correspondencias; documentada la vigencia de una entrega hasta el fin de la clase en curso seleccionada.
- Retirada la etiqueta redundante de la actividad y los siete colores XML sin uso. Ampliadas las exclusiones selectivas para firma, credenciales y ajustes privados de agentes.
- Actualizada la guía de agentes y documentada la validación en Windows con JDK 25.0.4, incluida la limitación del detector de Lifecycle.
- Validación posterior a la limpieza: APK debug generado offline, prueba unitaria de plantilla y prueba SQLite en memoria aprobadas. Lint pasó de 12 a 4 advertencias, con 0 errores, sin supresiones ni cambios de dependencias.
