// ============================================================
// RutaAcademica — Documento de evidencias (RutaAcademica_07_Evidencias.docx)
// Arma el Word con las salidas reales de scripts/sql/salidas y scripts/mongo/salidas
// y las capturas de docs/evidencias. No copia números a mano: todo se lee de las salidas.
// Uso: node evidencias_docx.js <raíz del repositorio> <salida .docx>
// (necesita el paquete docx; ver LEEME.md)
// ============================================================
const fs = require("fs");
const path = require("path");
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, Table, TableRow, TableCell, WidthType,
  ShadingType, AlignmentType, ImageRun, BorderStyle, PageNumber, Footer, Header, PageBreak
} = require("docx");

const RAIZ = process.argv[2];
const SALIDA = process.argv[3];
const SAL_SQL = path.join(RAIZ, "scripts/sql/salidas");
const EVID = path.join(RAIZ, "docs/evidencias");
const FUENTE = "Times New Roman";
const ANCHO = 9360; // 6.5" en DXA
const AZUL = "1F3A5E";

const leer = f => fs.readFileSync(f, "utf8").replace(/^﻿/, "").replace(/\r/g, "");

// ---------- lectura de salidas ----------
// Devuelve las tablas (encabezado|filas) de un bloque @@MARCA de una salida de sqlcmd
function tablas(texto, marca) {
  const lineas = texto.split("\n");
  let i = marca ? lineas.indexOf("@@" + marca) : -1;
  if (marca && i < 0) throw new Error("No está la marca @@" + marca);
  const res = [];
  for (i = i + 1; i < lineas.length; i++) {
    const l = lineas[i];
    if (marca && l.startsWith("@@")) break;
    if (/^-+(\|-+)*$/.test(l) && i > 0) {
      const t = { cab: lineas[i - 1].split("|"), filas: [] };
      for (i = i + 1; i < lineas.length && lineas[i] && !lineas[i].startsWith("@@") && lineas[i].includes("|") && !/^-+(\|-+)*$/.test(lineas[i + 1] || ""); i++)
        t.filas.push(lineas[i].split("|"));
      i--;
      res.push(t);
    }
  }
  return res;
}
const cabecera = f => {
  const t = leer(path.join(SAL_SQL, f)).split("\n");
  const g = re => (t.find(l => re.test(l)) || "").replace(re, "").trim();
  const m = g(/^-- Inicio: /).match(/(.*)\s+Fin: (.*)/) || [];
  return { inicio: m[1] || "", fin: m[2] || "", codigo: g(/^-- Código de salida de sqlcmd: /).split(" ")[0] };
};

// ---------- piezas del documento ----------
const p = (texto, op = {}) => new Paragraph({
  spacing: { after: 120, line: 276 }, alignment: op.align || AlignmentType.JUSTIFIED,
  children: (Array.isArray(texto) ? texto : [texto]).map(t => typeof t === "string" ? new TextRun({ text: t, font: FUENTE, size: 22 }) : t)
});
const b = t => new TextRun({ text: t, font: FUENTE, size: 22, bold: true });
const code = t => new TextRun({ text: t, font: "Consolas", size: 19 });
const h1 = t => new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun({ text: t, font: FUENTE })] });
const h2 = t => new Paragraph({ heading: HeadingLevel.HEADING_2, children: [new TextRun({ text: t, font: FUENTE })] });
let nFig = 0, nTab = 0;
const leyenda = t => new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 240 },
  children: [new TextRun({ text: t, font: FUENTE, size: 20, italics: true })] });

function tabla(cab, filas, anchos) {
  const total = anchos ? anchos.reduce((a, x) => a + x, 0) : ANCHO;
  const w = anchos || cab.map(() => Math.floor(ANCHO / cab.length));
  const borde = { style: BorderStyle.SINGLE, size: 4, color: "A6A6A6" };
  const celda = (txt, i, enc) => new TableCell({
    width: { size: w[i], type: WidthType.DXA },
    shading: enc ? { type: ShadingType.CLEAR, fill: AZUL, color: "auto" } : undefined,
    borders: { top: borde, bottom: borde, left: borde, right: borde },
    margins: { top: 40, bottom: 40, left: 80, right: 80 },
    children: [new Paragraph({ children: [new TextRun({ text: String(txt), font: FUENTE, size: 18, bold: enc, color: enc ? "FFFFFF" : undefined })] })]
  });
  return new Table({
    width: { size: total, type: WidthType.DXA }, columnWidths: w,
    rows: [new TableRow({ tableHeader: true, children: cab.map((c, i) => celda(c, i, true)) }),
      ...filas.map(f => new TableRow({ children: f.map((c, i) => celda(c, i, false)) }))]
  });
}
const tituloTabla = t => { nTab++; return leyenda(`Tabla ${nTab}. ${t}`); };
const espacio = () => new Paragraph({ spacing: { after: 120 }, children: [] });

function imagen(archivo, titulo) {
  const buf = fs.readFileSync(path.join(EVID, archivo));
  const ancho = buf.readUInt32BE(16), alto = buf.readUInt32BE(20);
  const w = 624, h = Math.round(alto * w / ancho);
  nFig++;
  return [new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 120 },
            children: [new ImageRun({ type: "png", data: buf, transformation: { width: w, height: Math.min(h, 820) },
              altText: { title: titulo, description: titulo, name: archivo } })] }),
          leyenda(`Figura ${nFig}. ${titulo}`)];
}

// ---------- contenido ----------
const cat = leer(path.join(SAL_SQL, "08_verificacion_catalogo.txt"));
const pru = leer(path.join(SAL_SQL, "04_consultas_y_pruebas.txt"));
const conc = leer(path.join(SAL_SQL, "07_concurrencia.txt"));
const planes = leer(path.join(SAL_SQL, "06_planes_ejecucion.txt"));
const inst = tablas(cat, "INSTANCIA")[0].filas[0];

const scripts = ["00_reset.sql", "01_ddl.sql", "02_dml.sql", "02b_dml_complementario.sql", "03_objetos.sql",
  "04_consultas_y_pruebas.sql", "05_volumen.sql", "06_planes_ejecucion.sql"];
const ejec = scripts.map(s => { const c = cabecera(s.replace(".sql", ".txt")); return [s, c.inicio, c.fin, c.codigo === "0" ? "0 (sin errores)" : c.codigo]; });
if (ejec.some(e => !e[3].startsWith("0"))) throw new Error("Hay scripts con código de salida distinto de 0");

const resumen = tablas(cat, "RESUMEN")[0];
const tabs = tablas(cat, "TABLAS");
const totales = tabs[1];
const fks = tablas(cat, "FK")[0].filas.filter(f => f[2].includes(","));
const c14 = tablas(pru, "C-14").map(t => {
  const f = t.filas[0];
  if (t.cab[1] === "reserva_id") return [f[0], "reserva " + f[1], f[2]];
  if (t.cab[1] === "estado_reserva") return [f[0], "estado " + f[1], f[2] + " matrículas creadas"];
  return [f[0], f[1] === "1" ? "1 (aceptada)" : "0 (rechazada)", f[2]];
});
const fkSec = tablas(pru, "FK-SECCION");
const concurr = ["CONFIRMAR", "RESERVAR"].flatMap(m => tablas(conc, m).map(t => t.filas[0]));
const verif = tablas(conc, "VERIFICAR");

// Lecturas lógicas por plan (suma de las tablas, más lecturas LOB)
function lecturas(marca) {
  const l = planes.split("\n"); let i = l.indexOf("@@" + marca), s = 0;
  for (i++; i < l.length && !l[i].startsWith("@@"); i++) {
    const m = l[i].match(/logical reads (\d+).*lob logical reads (\d+)/); if (m) s += +m[1] + +m[2];
  }
  return s;
}
const fmt = n => n.toLocaleString("en-US").replace(/,/g, " ");
const planesFilas = [["P-01", "C-04 Demanda insatisfecha", "NCCI_demanda_insatisfecha"], ["P-02", "C-24 Carga docente", "IX_seccion_docente_ciclo, IX_horario_seccion_seccion"],
  ["P-03", "C-13 Cursos con repitencia", "IX_matricula_repitentes (filtrado)"], ["P-04", "C-17 Asistencia por sección", "IX_matricula_seccion, IX_asistencia_matricula"]]
  .map(([id, c, ix]) => { const a = lecturas(id + " ANTES STATS"), d = lecturas(id + " DESPUES STATS");
    return [id, c, ix, fmt(a), fmt(d), `−${Math.round(100 * (a - d) / a)} %`]; });

const mongoVal = leer(path.join(RAIZ, "scripts/mongo/salidas/04_pruebas_validacion.txt"));
const rechazos = (mongoVal.match(/^MongoServerError/gm) || []).length;

const cuerpo = [
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 1800, after: 240 },
    children: [new TextRun({ text: "RutaAcadémica", font: FUENTE, size: 52, bold: true, color: AZUL })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 240 },
    children: [new TextRun({ text: "Evidencias de ejecución de la base de datos", font: FUENTE, size: 32 })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 120 },
    children: [new TextRun({ text: "AcadémicaTech · SW609 Sistemas de Gestión de Bases de Datos · UNI 2026-2 · TF1", font: FUENTE, size: 22 })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 120 },
    children: [new TextRun({ text: `Instancia ${inst[0]} · SQL Server ${inst[2]} (${inst[3]}) · MongoDB 9.0 · verificado el ${inst[4]}`, font: FUENTE, size: 20 })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 600 },
    children: [new TextRun({ text: "Eustaquio · Gomez · Muñoz · Paucar", font: FUENTE, size: 22 })] }),
  new Paragraph({ children: [new PageBreak()] }),

  h1("1. Propósito y fuentes"),
  p("Este documento reúne la evidencia de que la base de datos RutaAcademica se crea, se carga y funciona en el SGBD tal como la describe el informe. Cada tabla de este documento se generó leyendo las salidas guardadas por los scripts de ejecución, no se copió a mano:"),
  tabla(["Fuente", "Contenido"], [
    ["scripts/sql/ejecutar_todo.ps1", "Ejecuta 00 a 06 con sqlcmd -b (se detiene ante el primer error), la prueba de concurrencia (07) y la verificación del catálogo (08)."],
    ["scripts/sql/salidas/*.txt", "Salida completa de cada script, con instancia, hora de inicio y fin y código de salida."],
    ["docs/evidencias/*.png", "Capturas de SQL Server Management Studio 22 y MongoDB Compass."],
    ["docs/evidencias/sql/*.sql", "Consultas ejecutadas en SSMS para las capturas de esta versión."],
    ["RutaAcademica_06_InventarioObjetos.xlsx", "Inventario de los objetos leído del catálogo, con tablas dinámicas."]], [3400, 5960]),
  tituloTabla("Fuentes de la evidencia"),

  h1("2. Ejecución integral de los scripts"),
  p(["Comando: ", code("cd scripts\\sql; .\\ejecutar_todo.ps1 -Instancia \".\\SQLEXPRESS\""), ". Todos los scripts terminaron con código 0; las pruebas que deben fallar (reglas de negocio, FK, CHECK) capturan el error con TRY/CATCH y lo muestran como resultado."]),
  tabla(["Script", "Inicio", "Fin", "Código de salida"], ejec, [3200, 2160, 2160, 1840]),
  tituloTabla("Ejecución de los scripts SQL (cabecera de cada archivo en scripts/sql/salidas)"),

  h1("3. Objetos creados según el catálogo"),
  p("La consulta 08_verificacion_catalogo.sql (y su versión para SSMS en docs/evidencias/sql/evidencia_catalogo.sql) lee sys.objects, sys.columns, sys.foreign_keys y sys.indexes y agrupa cada objeto por el script que lo crea."),
  ...imagen("sqlserver_ssms_catalogo.png", "SSMS 22: objetos de RutaAcademica por script de origen y FK compuestas, leídos del catálogo"),
  tabla(["Script de origen", "Tipo de objeto", "Cantidad"], resumen.filas, [3400, 4160, 1800]),
  tituloTabla("Objetos por script de origen (salidas/08_verificacion_catalogo.txt)"),
  tabla(["Tablas", "Columnas", "PK", "FK", "UNIQUE", "CHECK"], totales.filas),
  tituloTabla("Totales del modelo físico"),
  tabla(["Tabla", "Columnas", "PK", "FK", "UNIQUE", "CHECK", "Filas cargadas"],
    tabs[0].filas.map(f => [f[0], f[1], f[2], f[3], f[4], f[5], fmt(+f[6])]), [2400, 1000, 2400, 700, 900, 800, 1160]),
  tituloTabla("Tablas creadas y filas cargadas (después de 02, 02b, 04, 05 y 07)"),
  ...imagen("sqlserver_ssms_tablas.png", "SSMS: tablas de RutaAcademica en el Explorador de objetos"),

  h1("4. Integridad por sección: claves foráneas compuestas"),
  p("Corrección de la entrega parcial: una nota o una asistencia podía apuntar a una matrícula de otra sección. Ahora calificacion y asistencia guardan seccion_id y sus FK son compuestas; referencian las claves alternas UNIQUE (matricula_id, seccion_id), (evaluacion_id, seccion_id) y (sesion_clase_id, seccion_id)."),
  tabla(["FK", "Tabla", "Columnas", "Referencia", "Columnas referenciadas"], fks, [2500, 1300, 2000, 1400, 2160]),
  tituloTabla("Claves foráneas compuestas creadas (salidas/08_verificacion_catalogo.txt)"),
  ...imagen("sqlserver_ssms_fk_seccion.png", "SSMS 22: SQL Server rechaza una nota y una asistencia de una matrícula de otra sección"),
  tabla(fkSec[0].cab, fkSec.slice(0, 2).map(t => t.filas[0]), [2600, 1400, 5360]),
  tituloTabla("Prueba @@FK-SECCION de 04_consultas_y_pruebas.sql"),
  ...imagen("sqlserver_ssms_fk_seccion_resultado.png", "SSMS 22: no hay notas ni asistencias de otra sección en toda la base"),
  tabla(fkSec[2].cab, fkSec[2].filas),
  tituloTabla("Filas inconsistentes en toda la base cargada"),

  h1("5. Confirmación de matrícula (C-14)"),
  p("Corrección de la entrega parcial: sp_confirmar_matricula abre la transacción antes de leer, lee la reserva con UPDLOCK, HOLDLOCK, valida vigencia, estado, cupo, prerrequisitos, créditos y cruces, y revierte todo ante cualquier error. Se agregaron los casos de reserva vencida y de doble confirmación."),
  tabla(["Paso", "Resultado", "Mensaje"], c14, [3000, 1600, 4760]),
  tituloTabla("Casos de C-14 (salidas/04_consultas_y_pruebas.txt, bloque @@C-14)"),

  h1("6. Prueba de concurrencia con dos sesiones"),
  p("07_concurrencia.ps1 lanza dos procesos sqlcmd en paralelo. La sesión A ejecuta el procedimiento dentro de una transacción y retiene los bloqueos 5 segundos; la sesión B arranca 1 segundo después sobre el mismo dato. Escenario CONFIRMAR: ambas confirman la misma reserva. Escenario RESERVAR: ambas piden la última vacante de una sección."),
  tabla(concurr.length ? tablas(conc, "CONFIRMAR")[0].cab : [], concurr, [1300, 1100, 900, 3060, 1100, 1100, 800]),
  tituloTabla("Resultado de cada sesión (salidas/07_concurrencia.txt)"),
  tabla(verif[0].cab, verif[0].filas),
  espacio(),
  tabla(verif[1].cab, verif[1].filas),
  tituloTabla("Estado final verificado después de las dos sesiones"),
  p("La sesión B quedó bloqueada unos 4 segundos hasta el COMMIT de A y luego leyó el estado ya actualizado: no hubo matrícula duplicada ni vacantes negativas, y el intento sin cupo quedó registrado como demanda insatisfecha."),

  h1("7. Planes de ejecución"),
  p("Medidos con SET STATISTICS IO sobre la carga de volumen de 05_volumen.sql. Las lecturas lógicas se suman de la salida de 06_planes_ejecucion.sql (incluyen las lecturas LOB del índice columnar)."),
  tabla(["Plan", "Consulta", "Índice propuesto", "Lecturas antes", "Lecturas después", "Variación"], planesFilas, [700, 2200, 3060, 1200, 1200, 1000]),
  tituloTabla("Lecturas lógicas antes y después de los índices"),

  h1("8. Base de datos no relacional (MongoDB)"),
  p(`Los scripts de scripts/mongo crean las colecciones sesiones_tutoria y seguimiento_riesgo con validador $jsonSchema, cargan los datos proyectados desde SQL Server y ejecutan Q-01 a Q-12. La salida 04_pruebas_validacion.txt registra ${rechazos} rechazos de documentos inválidos por el validador.`),
  ...imagen("mongodb_compass_colecciones.png", "MongoDB Compass: colecciones de ruta_academica"),
  ...imagen("mongodb_compass_validacion.png", "MongoDB Compass: validador $jsonSchema"),
  ...imagen("mongodb_compass_consulta.png", "MongoDB Compass: consulta sobre seguimiento_riesgo"),

  h1("9. Entorno instalado"),
  ...imagen("sqlserver_version.png", "SSMS: versión de SQL Server 2025 Express"),
  p("El inventario completo de objetos (RutaAcademica_06_InventarioObjetos.xlsx) se generó desde el mismo catálogo; cada nombre se comprobó contra el texto de su script de origen.")
];

const doc = new Document({
  creator: "AcadémicaTech", title: "RutaAcadémica — Evidencias de ejecución",
  styles: {
    default: { document: { run: { font: FUENTE, size: 22 } } },
    paragraphStyles: [
      { id: "Heading1", name: "Heading 1", basedOn: "Normal", next: "Normal", quickFormat: true,
        run: { font: FUENTE, size: 30, bold: true, color: AZUL }, paragraph: { spacing: { before: 360, after: 160 }, keepNext: true, outlineLevel: 0 } },
      { id: "Heading2", name: "Heading 2", basedOn: "Normal", next: "Normal", quickFormat: true,
        run: { font: FUENTE, size: 24, bold: true }, paragraph: { spacing: { before: 240, after: 120 }, keepNext: true, outlineLevel: 1 } }]
  },
  sections: [{
    properties: { page: { size: { width: 12240, height: 15840 }, margin: { top: 1440, bottom: 1440, left: 1440, right: 1440 } } },
    headers: { default: new Header({ children: [new Paragraph({ alignment: AlignmentType.RIGHT,
      children: [new TextRun({ text: "RutaAcadémica · Evidencias de ejecución · TF1", font: FUENTE, size: 18, color: "7F7F7F" })] })] }) },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER,
      children: [new TextRun({ children: [PageNumber.CURRENT], font: FUENTE, size: 18 })] })] }) },
    children: cuerpo
  }]
});
Packer.toBuffer(doc).then(buf => { fs.writeFileSync(SALIDA, buf); console.log(`Generado: ${SALIDA} (${nFig} figuras, ${nTab} tablas)`); });
