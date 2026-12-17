// Informe de participación del TF1 (Anexo C del curso). El Team Leader marca el cumplimiento y asigna la nota.
// Uso: node participacion_docx.js <salida.docx>
const fs = require("fs");
const d = require("docx");
const { Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell, WidthType, BorderStyle,
  ShadingType, AlignmentType, PageOrientation, VerticalAlign } = d;

const FUENTE = "Times New Roman";
const b = { style: BorderStyle.SINGLE, size: 4, color: "000000" };
const bordes = { top: b, bottom: b, left: b, right: b };
const azul = { type: ShadingType.CLEAR, fill: "D9E2F3", color: "auto" };

const integrantes = [
  ["Luis Gabriel Eustaquio Avila", [
    "Coordinar al equipo y revisar el informe final (Team Leader)",
    "Consultas C-01 a C-05 del Módulo 1 (estructura académica)",
    "Procedimientos C-21 (reporte con HAVING) y C-22 (cursor)",
    "Disparador T-01 de control de prerrequisitos circulares",
    "Plan de ejecución P-01 con índice propuesto",
    "Consultas MQL Q-01 a Q-03"]],
  ["Marco Sebastian Gomez Felix", [
    "Instalar SQL Server y MongoDB y automatizar la ejecución de los scripts",
    "Consultas C-06 a C-10 del Módulo 2 (docentes, secciones y aulas)",
    "Procedimientos C-23 (reporte con HAVING) y C-24 (cursor)",
    "Disparadores T-02 (control de aforo) y T-03 (histórico de ampliaciones)",
    "Plan de ejecución P-02 con índices propuestos",
    "Consultas MQL Q-04 a Q-06",
    "Diagramas en ERD Editor y Hackolade, evidencias e informe en Word"]],
  ["Pablo Antonio Muñoz Bolaños", [
    "Consultas C-11 a C-15 del Módulo 3 (estudiantes y matrícula)",
    "Procedimientos C-25 (reporte con HAVING) y C-26 (cursor)",
    "Disparador T-04 (histórico de matrículas)",
    "Plan de ejecución P-03 con índice propuesto",
    "Consultas MQL Q-07 a Q-09"]],
  ["Luis Antonio Paucar Ventura", [
    "Consultas C-16 a C-20 del Módulo 4 (evaluación, asistencia y riesgo)",
    "Procedimientos C-27 (reporte con HAVING) y C-28 (cursor)",
    "Disparadores T-05 y T-06 (recálculo del riesgo)",
    "Plan de ejecución P-04 con índice propuesto",
    "Consultas MQL Q-10 a Q-12"]]
];

// Columnas: Ítem | Estudiante | Responsabilidades | a tiempo | a destiempo | parcialmente | no cumplió | Calificación
const w = [600, 2300, 4900, 1100, 1100, 1100, 1100, 1660];
const total = w.reduce((a, c) => a + c, 0);
const p = (t, o = {}) => new Paragraph({ alignment: o.center ? AlignmentType.CENTER : AlignmentType.LEFT,
  children: [new TextRun({ text: t, bold: o.bold, size: o.size || 20, font: FUENTE })] });
const cel = (contenido, i, o = {}) => new TableCell({
  width: { size: o.ancho || w[i], type: WidthType.DXA }, borders: bordes, columnSpan: o.span, rowSpan: o.rowSpan,
  shading: o.sombra ? azul : undefined, verticalAlign: VerticalAlign.CENTER,
  margins: { top: 40, bottom: 40, left: 80, right: 80 },
  children: Array.isArray(contenido) ? contenido : [p(contenido, o)]
});

const filas = [];
// Encabezado del Anexo C
const enc = (a, b2, c, d2) => new TableRow({ children: [
  cel(a, 0, { ancho: w[0] + w[1], span: 2, bold: true, sombra: true }),
  cel(b2, 2, { ancho: w[2] }),
  cel(c, 3, { ancho: w[3] + w[4], span: 2, bold: true, sombra: true }),
  cel(d2, 5, { ancho: w[5] + w[6] + w[7], span: 3 })] });
filas.push(enc("Nombre de startup", "AcadémicaTech", "Nombre de producto", "RutaAcadémica"));
filas.push(enc("Entrega", "TF1", "Team Leader", "Eustaquio Avila, Luis Gabriel"));
filas.push(new TableRow({ tableHeader: true, children: [
  "Ítem", "Estudiante", "Responsabilidades", "Cumplió a tiempo", "Cumplió a destiempo",
  "Cumplió parcialmente", "No cumplió (cero)", "Calificación asignada"
].map((t, i) => cel(t, i, { bold: true, sombra: true, center: i !== 2 && i !== 1 })) }));

integrantes.forEach(([nombre, tareas], k) => {
  tareas.forEach((tarea, j) => {
    const celdas = [];
    if (j === 0) {
      celdas.push(cel(String(k + 1), 0, { rowSpan: tareas.length, center: true }));
      celdas.push(cel(nombre, 1, { rowSpan: tareas.length }));
    }
    celdas.push(cel(tarea, 2));
    for (let c = 3; c <= 6; c++) celdas.push(cel(c === 3 ? "X" : "", c, { center: true, bold: c === 3 }));
    if (j === 0) celdas.push(cel("20", 7, { rowSpan: tareas.length, center: true, bold: true, size: 24 }));
    filas.push(new TableRow({ cantSplit: true, children: celdas }));
  });
});

const doc = new Document({
  styles: { default: { document: { run: { font: FUENTE, size: 24 } } } },
  sections: [{
    properties: { page: { size: { width: 12240, height: 15840, orientation: PageOrientation.LANDSCAPE },
      margin: { top: 1080, bottom: 1080, left: 1080, right: 1080 } } },
    children: [
      new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 120 },
        children: [new TextRun({ text: "Informe de Participación", bold: true, size: 28 })] }),
      new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 240 },
        children: [new TextRun({ text: "UNI-pre-202602-SW609 · Sistemas de Gestión de Base de Datos · Trabajo final (TF1)", size: 22 })] }),
      new Table({ width: { size: total, type: WidthType.DXA }, columnWidths: w, rows: filas }),
      new Paragraph({ spacing: { before: 240 }, children: [new TextRun({ size: 20,
        text: "El Team Leader marcó con una X el cumplimiento a tiempo de cada responsabilidad y asignó a cada integrante la calificación máxima (20), porque todos cumplieron con lo asignado." })] }),
      new Paragraph({ spacing: { before: 600 }, alignment: AlignmentType.CENTER, children: [new TextRun({ text: "______________________________", size: 22 })] }),
      new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ text: "Luis Gabriel Eustaquio Avila — Team Leader", size: 22 })] })
    ]
  }]
});

Packer.toBuffer(doc).then(buf => { fs.writeFileSync(process.argv[2], buf); console.log(process.argv[2]); });
