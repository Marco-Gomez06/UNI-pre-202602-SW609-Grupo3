> [Inicio](../README.md) › [Anexos](./anexos.md)

# Anexo B. Scripts y modelos de la base de datos

Los scripts completos están en el repositorio y en el archivo .zip de la entrega. Las secciones 4.3 y 4.4 muestran su contenido y los resultados de su ejecución.

## Base de datos relacional (SQL Server 2025)

Carpeta [`scripts/sql`](../scripts/sql/). Se ejecutan en orden con `scripts/sql/ejecutar_todo.ps1`, que guarda las salidas en [`scripts/sql/salidas`](../scripts/sql/salidas/).

| Script | Contenido | Sección |
|---|---|---|
| [`00_reset.sql`](../scripts/sql/00_reset.sql) | Elimina la base `RutaAcademica` si existe | 4.3.1 |
| [`01_ddl.sql`](../scripts/sql/01_ddl.sql) | Base, 27 tablas, restricciones e índices | 4.3.1 |
| [`02_dml.sql`](../scripts/sql/02_dml.sql) | Datos base de prueba | 4.3.1 |
| [`02b_dml_complementario.sql`](../scripts/sql/02b_dml_complementario.sql) | Historial de ciclos, repitentes, reservas y evaluaciones | 4.3.1 |
| [`03_objetos.sql`](../scripts/sql/03_objetos.sql) | Vista, funciones, procedimientos almacenados y disparadores | 4.4.1 |
| [`04_consultas_y_pruebas.sql`](../scripts/sql/04_consultas_y_pruebas.sql) | Consultas C-01 a C-28 y pruebas de los disparadores | 4.4.1 |
| [`05_volumen.sql`](../scripts/sql/05_volumen.sql) | Carga sintética de volumen | 4.4.1 |
| [`06_planes_ejecucion.sql`](../scripts/sql/06_planes_ejecucion.sql) | Planes de ejecución antes y después de los índices (P-01 a P-04) | 4.4.1 |
| [`07_concurrencia.ps1`](../scripts/sql/07_concurrencia.ps1) y `07_concurrencia_*.sql` | Prueba con dos sesiones simultáneas (confirmación de la misma reserva y última vacante) | 4.4.1.3 |
| [`08_verificacion_catalogo.sql`](../scripts/sql/08_verificacion_catalogo.sql) | Objetos creados según el catálogo del sistema, con su script de origen | 4.3.1 |

## Base de datos no relacional (MongoDB 9.0)

Carpeta [`scripts/mongo`](../scripts/mongo/). Se ejecutan con `scripts/mongo/ejecutar_todo.ps1`, que guarda las salidas en [`scripts/mongo/salidas`](../scripts/mongo/salidas/).

| Script | Contenido | Sección |
|---|---|---|
| [`00_reset.js`](../scripts/mongo/00_reset.js) | Elimina la base `ruta_academica` | 4.3.2 |
| [`01_colecciones.js`](../scripts/mongo/01_colecciones.js) | Colecciones con validador `$jsonSchema`, collation e índices | 3.4.2, 4.3.2 |
| [`proyeccion.sql`](../scripts/mongo/proyeccion.sql) y [`generar_datos.js`](../scripts/mongo/generar_datos.js) | Proyección de los datos de SQL Server a documentos | 4.3.2 |
| [`02_datos.js`](../scripts/mongo/02_datos.js) | Documentos generados (5 de `sesiones_tutoria` y 13 de `seguimiento_riesgo`) | 4.3.2 |
| [`03_consultas.js`](../scripts/mongo/03_consultas.js) | Consultas Q-01 a Q-12 | 4.4.2 |
| [`04_pruebas_validacion.js`](../scripts/mongo/04_pruebas_validacion.js) | Pruebas de inserción rechazadas por el validador (V-01 a V-05) | 3.4.2 |

## Modelos de los diagramas

Carpeta [`diagramas`](../diagramas/); la guía para regenerarlos está en [`diagramas/LEEME.md`](../diagramas/LEEME.md).

| Archivo | Herramienta | Sección |
|---|---|---|
| [`diagramas/erd-editor/*.erd.json`](../diagramas/erd-editor/) | ERD Editor (VS Code): modelo completo y uno por módulo | 4.2.1 |
| [`diagramas/hackolade/*.hck.json`](../diagramas/hackolade/) | Hackolade Studio: un modelo por colección | 4.2.2 |

---

[⬅️ Anterior](./anexo-a.md) | [🏠 Home](../README.md) | [Siguiente ➡️](./anexo-c.md)
