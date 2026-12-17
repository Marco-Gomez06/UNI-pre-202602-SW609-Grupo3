# Diagramas y evidencias (Fase 5)

Esta carpeta guarda los modelos hechos con las herramientas que pide el curso (ERD Editor en VS Code y Hackolade), los scripts que los generan y las imágenes exportadas. Las imágenes ya están insertadas en el informe:

| Imagen | Herramienta | Figura | Sección |
|---|---|---|---|
| `../docs/evidencias/sqlserver_version.png` | SSMS | 13 | 4.1.1 |
| `../docs/evidencias/sqlserver_ssms_tablas.png` | SSMS | 14 | 4.1.1 |
| `../docs/evidencias/mongodb_compass_colecciones.png` | MongoDB Compass | 15 | 4.1.2 |
| `../docs/evidencias/mongodb_compass_validacion.png` | MongoDB Compass | 16 | 4.1.2 |
| `../docs/evidencias/mongodb_compass_consulta.png` | MongoDB Compass | 17 | 4.1.2 |
| `erd-editor/png/completo.png` | ERD Editor | 18 | 4.2.1 |
| `erd-editor/png/modulo1_estructura_academica.png` | ERD Editor | 19 | 4.2.1.1 |
| `erd-editor/png/modulo2_docentes_secciones_aulas.png` | ERD Editor | 20 | 4.2.1.2 |
| `erd-editor/png/modulo3_estudiantes_matricula.png` | ERD Editor | 21 | 4.2.1.3 |
| `erd-editor/png/modulo4_evaluacion_asistencia_riesgo.png` | ERD Editor | 22 | 4.2.1.4 |
| `erd-editor/png/modulo5_seguridad_auditoria.png` | ERD Editor | 23 | 4.2.1.5 |
| `hackolade/png/sesiones_tutoria.png` | Hackolade Studio | 25 | 4.2.2 |
| `hackolade/png/seguimiento_riesgo.png` | Hackolade Studio | 27 | 4.2.2 |

En 4.2.1 los diagramas Mermaid se conservan como versión en texto, dentro de un bloque desplegable. En 4.2.2 los diagramas en árbol siguen siendo las Figuras 24 y 26.

---

## Si cambia el modelo

Los modelos se generan desde los scripts del proyecto, así que no hay que redibujarlos a mano. Desde la raíz del repositorio:

```powershell
node diagramas/generar_diagramas.js
```

```powershell
node diagramas/erd-editor/generar_erd.js
```

```powershell
node diagramas/hackolade/generar_modelos.js
```

1. `generar_diagramas.js` lee `scripts/sql/01_ddl.sql` y `scripts/mongo/01_colecciones.js`. Escribe el DDL simplificado de cada vista (`erd-editor/*.sql`, sin `CHECK`, `DEFAULT` ni `IDENTITY`) y el JSON Schema de cada colección (`hackolade/*.schema.json`). Cada `.sql` se probó en SQL Server: el completo crea 27 tablas y 41 FK.
2. `erd-editor/generar_erd.js` convierte cada `.sql` en un modelo de ERD Editor (`*.erd.json`, formato v3). Incluye columnas, tipos, PK, FK y relaciones. Ubica las tablas sin que se encimen y agrupa el modelo completo por módulo. También anota en `ventanas.json` el tamaño de ventana necesario para ver cada modelo entero.
3. `hackolade/generar_modelos.js` convierte cada `*.schema.json` en un modelo de Hackolade (`*.hck.json`), a partir de `plantilla.hck.json`. Reemplaza los `.hck.json` guardados desde Hackolade: después hay que abrirlos de nuevo, aplicar *View → Resize All ERD Boxes* y guardar.

Después de regenerar, hay que volver a tomar las capturas de los diagramas que cambiaron.

## ERD Editor (VS Code)

- Extensión: **ERD Editor** de dineug (`dineug.vuerd-vscode`, versión 4.3.1).
- Al abrir un `.erd.json` en VS Code se abre directamente el lienzo de ERD Editor; ahí se puede mover tablas, editar columnas y exportar desde el menú de la extensión.
- Los modelos usan el zoom guardado en el archivo: 100 % para los módulos y 80 % para el completo. Por debajo de ~72 % ERD Editor solo dibuja el nombre de cada tabla.
- Las imágenes son capturas de la ventana de VS Code con el modelo abierto, agrandada al tamaño de `ventanas.json` para que el diagrama entre completo.

## Hackolade Studio

- Edición **Community 9.0.4**. Esta edición no permite hacer ingeniería inversa ni exportar imágenes, y admite como máximo 50 objetos por modelo (cada campo cuenta como objeto). Por eso hay un modelo por colección: `sesiones_tutoria.hck.json` (34 objetos) y `seguimiento_riesgo.hck.json` (35 objetos).
- Cada modelo se abrió en Hackolade, se ajustó con *View → Resize All ERD Boxes* y se guardó desde la aplicación. Las imágenes son capturas de la ventana de Hackolade.

## Capturas de evidencia

Están en `docs/evidencias/` y son capturas de ventana (1920 × 1020) de SSMS 22 y MongoDB Compass 1.53.4 con la instancia `MARCO\SQLEXPRESS` y el servidor local `localhost:27017`. La consulta de Compass es Q-04 (`scripts/mongo/03_consultas.js`), ejecutada sobre los datos base de `02_datos.js`.
