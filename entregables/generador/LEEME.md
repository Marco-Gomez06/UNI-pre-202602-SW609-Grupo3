# Generador de entregables del TF1

Estos scripts arman los entregables de la carpeta `entregables/` a partir de los archivos `.md` del repositorio, en el orden del `README.md`. Úsalos después de completar los marcadores `[[PENDIENTE: …]]`, que en el Word aparecen resaltados en amarillo.

Requisitos: Node.js, Microsoft Word y PowerPoint (para actualizar la tabla de contenidos y exportar a PDF) y Microsoft Edge (para dibujar los diagramas Mermaid).

```powershell
cd entregables\generador
npm install
$R = (Resolve-Path ..\..).Path
$E = (Resolve-Path ..).Path
node mermaid_png.js $R
node informe_docx.js $R "$E\UNI-pre-202602-SW609--academicatech-report-tf1.docx"
.\word_pdf.ps1 -Docx "$E\UNI-pre-202602-SW609--academicatech-report-tf1.docx"
node participacion_docx.js "$E\UNI-pre-202602-SW609--academicatech-performance-tf1.docx"
.\word_pdf.ps1 -Docx "$E\UNI-pre-202602-SW609--academicatech-performance-tf1.docx"
node keynote.js $R "$E\UNI-pre-202602-SW609--academicatech-keynote-tf1.pptx"
.\ppt_pdf.ps1 -Pptx "$E\UNI-pre-202602-SW609--academicatech-keynote-tf1.pptx"
.\inventario_xlsx.ps1 -Salida "$E\RutaAcademica\RutaAcademica_06_InventarioObjetos.xlsx"
node evidencias_docx.js $R "$E\RutaAcademica\RutaAcademica_07_Evidencias.docx"
```

Antes de los dos últimos pasos deben ejecutarse `scripts\sql\ejecutar_todo.ps1` y `scripts\mongo\ejecutar_todo.ps1`: el inventario y las evidencias se leen del catálogo y de las salidas.

| Script | Qué hace |
|---|---|
| `mermaid_png.js` | Convierte a PNG (carpeta `mermaid/`) los diagramas Mermaid de las figuras 2 a 12 |
| `informe_docx.js` | Arma el informe en Word con formato APA 7: carátula, tabla de contenidos de 4 niveles, figuras, tablas y código |
| `participacion_docx.js` | Informe de participación (Anexo C del curso); cumplimiento a tiempo y calificación máxima para los cuatro integrantes |
| `keynote.js` | Presentación de 25 diapositivas con el contenido del guion (`docs/exposicion/guion-exposicion.md`), quién expone cada una y los resultados de las pruebas; las notas del orador se toman del guion. `apply_theme.js` aplica los colores del tema |
| `inventario_objetos.sql` / `inventario_xlsx.ps1` | Leen del catálogo de SQL Server y de MongoDB los objetos creados, comprueban cada nombre contra su script y arman el inventario en Excel (tabla, dos tablas dinámicas nativas, resumen con fórmulas y guía) |
| `evidencias_docx.js` | Arma el Word de evidencias con las salidas de `scripts/sql/salidas` y `scripts/mongo/salidas` y las capturas de `docs/evidencias` |
| `word_pdf.ps1` / `ppt_pdf.ps1` | Abren el archivo en Word o PowerPoint, actualizan los campos y exportan a PDF |

La carpeta `RutaAcademica/` sigue la estructura de archivos pedida por el docente:

| Archivo | Origen |
|---|---|
| `RutaAcademica_01.erd` | `diagramas/erd-editor/completo.erd.json` (ERD Editor) |
| `RutaAcademica_02.png` | `diagramas/erd-editor/png/completo.png` |
| `RutaAcademica_03_DDL.sql` | `scripts/sql/01_ddl.sql` |
| `RutaAcademica_04_DML.sql` | `scripts/sql/02_dml.sql` seguido de `02b_dml_complementario.sql` |
| `RutaAcademica_05_DQL.sql` | `scripts/sql/03_objetos.sql` seguido de `04_consultas_y_pruebas.sql` |
| `RutaAcademica_06_InventarioObjetos.xlsx` | `inventario_xlsx.ps1` |
| `RutaAcademica_07_Evidencias.docx` | `evidencias_docx.js` |

El archivo `UNI-pre-202602-SW609--academicatech-artifacts-tf1.zip` se arma comprimiendo `scripts/`, `diagramas/`, `docs/evidencias/` y `entregables/RutaAcademica/`.
