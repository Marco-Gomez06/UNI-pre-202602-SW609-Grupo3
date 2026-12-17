> [Inicio](../README.md) › [Anexos](./anexos.md)

# Anexo C. Evidencias de instalación y ejecución

Las capturas de instalación de los dos gestores se presentan en el cuerpo del informe; las salidas completas de la ejecución de los scripts están en el repositorio.

| Evidencia | Dónde se presenta |
|---|---|
| SQL Server 2025 Express 17.0.1000.7: versión, edición, collation y nivel de compatibilidad | Figura 13, sección [4.1.1](../4/4.1/4.1.1/4.1.1.md) |
| Base `RutaAcademica` con sus 27 tablas en SSMS | Figura 14, sección [4.1.1](../4/4.1/4.1.1/4.1.1.md) |
| Base `ruta_academica` y sus colecciones en MongoDB Compass | Figura 15, sección [4.1.2](../4/4.1/4.1.2/4.1.2.md) |
| Validador `$jsonSchema` activo en `seguimiento_riesgo` | Figura 16, sección [4.1.2](../4/4.1/4.1.2/4.1.2.md) |
| Consulta Q-04 ejecutada en MongoDB Compass | Figura 17, sección [4.1.2](../4/4.1/4.1.2/4.1.2.md) |
| Diagramas físicos en ERD Editor (VS Code) | Figuras 18 a 23, sección [4.2.1](../4/4.2/4.2.1/4.2.1.md) |
| Modelos de documentos en Hackolade Studio | Figuras 25 y 27, sección [4.2.2](../4/4.2/4.2.2/4.2.2.md) |
| Verificación en el catálogo de los objetos creados, por script de origen (SSMS) | Sección [4.3.1](../4/4.3/4.3.1/4.3.1.md), Parte 3; [`docs/evidencias/sqlserver_ssms_catalogo.png`](../docs/evidencias/sqlserver_ssms_catalogo.png) |
| Rechazo de notas y asistencias de otra sección por las FK compuestas (SSMS) | Sección [4.3.1](../4/4.3/4.3.1/4.3.1.md), Parte 3; [`docs/evidencias/sqlserver_ssms_fk_seccion.png`](../docs/evidencias/sqlserver_ssms_fk_seccion.png) |
| Prueba de concurrencia con dos sesiones simultáneas | Sección [4.4.1.3](../4/4.4/4.4.1/4.4.1.3/4.4.1.3.md); [`scripts/sql/salidas/07_concurrencia.txt`](../scripts/sql/salidas/07_concurrencia.txt) |
| Salidas de la ejecución de los scripts relacionales | [`scripts/sql/salidas`](../scripts/sql/salidas/) |
| Salidas de la ejecución de los scripts no relacionales | [`scripts/mongo/salidas`](../scripts/mongo/salidas/) |

El documento `RutaAcademica_07_Evidencias.docx` de la entrega reúne estas evidencias con las salidas reales de la ejecución, y `RutaAcademica_06_InventarioObjetos.xlsx` lista los 367 objetos creados según el catálogo. Las imágenes originales están en [`docs/evidencias`](../docs/evidencias/), [`diagramas/erd-editor/png`](../diagramas/erd-editor/png/) y [`diagramas/hackolade/png`](../diagramas/hackolade/png/).

---

[⬅️ Anterior](./anexo-b.md) | [🏠 Home](../README.md)
