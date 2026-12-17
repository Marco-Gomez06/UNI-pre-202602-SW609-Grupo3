// Presentación del TF1 (keynote). Uso: node keynote.js <raiz repo> <salida.pptx>
const path = require("path");
const pptxgen = require("pptxgenjs");
const React = require("react");
const RDS = require("react-dom/server");
const sharp = require("sharp");
const fa = require("react-icons/fa");
const { applyTheme } = require("./apply_theme.js");

const RAIZ = process.argv[2];
const SALIDA = process.argv[3];
const R = p => path.join(RAIZ, p);
const MERMAID = p => path.join(__dirname, "mermaid", p);

const THEME = {
  name: "RutaAcademica",
  headFontFace: "Cambria",
  bodyFontFace: "Calibri",
  colors: {
    dk1: "1B2420", lt1: "FFFFFF", dk2: "12372A", lt2: "EDF3EF",
    accent1: "2E7D5B", accent2: "E8A33D", accent3: "5B8C7A", accent4: "B5502F",
    accent5: "8FB9A8", accent6: "3F5D52", hlink: "2E7D5B", folHlink: "3F5D52"
  }
};
const HEX = THEME.colors;

async function icono(Comp, color, size = 256) {
  const svg = RDS.renderToStaticMarkup(React.createElement(Comp, { color: "#" + color, size }));
  const png = await sharp(Buffer.from(svg)).png().toBuffer();
  return "image/png;base64," + png.toString("base64");
}

(async () => {
  const pres = new pptxgen();
  pres.layout = "LAYOUT_WIDE"; // 13.33 x 7.5
  pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
  pres.title = "RutaAcadémica — Trabajo final SW609";
  pres.author = "AcadémicaTech";
  const C = pres.SchemeColor;
  const W = 13.333;

  // ---------------- layouts
  pres.defineSlideMaster({
    title: "PORTADA", background: { color: C.text2 },
    objects: [
      { placeholder: { options: { name: "title", type: "title", x: 0.8, y: 2.3, w: 11.7, h: 1.4, fontSize: 48, bold: true, color: C.background1, fontFace: THEME.headFontFace, align: "left", valign: "bottom", margin: 0 }, text: "" } },
      { placeholder: { options: { name: "body", type: "body", x: 0.8, y: 3.85, w: 11.7, h: 1.0, fontSize: 20, color: C.accent5, align: "left", valign: "top", margin: 0 }, text: "" } }
    ]
  });
  pres.defineSlideMaster({
    title: "CONTENIDO", background: { color: C.background1 },
    margin: [0.5, 0.6, 0.6, 0.6],
    objects: [
      { placeholder: { options: { name: "title", type: "title", x: 0.6, y: 0.4, w: 12.1, h: 0.9, fontSize: 36, bold: true, color: C.text2, fontFace: THEME.headFontFace, align: "left", valign: "middle", margin: 0 }, text: "" } },
      { text: { text: "RutaAcadémica · SW609 · TF1", options: { x: 0.6, y: 7.0, w: 6, h: 0.3, fontSize: 10, color: C.accent3, margin: 0 } } }
    ],
    slideNumber: { x: 12.2, y: 7.0, w: 0.5, h: 0.3, fontSize: 10, color: C.accent3, align: "right" }
  });

  const contenido = (titulo, seccion) => {
    const s = pres.addSlide({ masterName: "CONTENIDO", sectionTitle: seccion });
    s.addText(titulo, { placeholder: "title" });
    return s;
  };
  const caja = (s, x, y, w, h, fill, nombre) => s.addShape(pres.shapes.ROUNDED_RECTANGLE,
    { x, y, w, h, rectRadius: 0.12, fill: { color: fill }, line: { color: fill }, objectName: nombre });
  const txt = (s, t, o) => s.addText(t, { isTextBox: true, margin: 0, valign: "top", fontSize: 14, color: C.text1, ...o });
  const circuloIcono = async (s, Comp, x, y, d, fondo, color, nombre) => {
    s.addShape(pres.shapes.OVAL, { x, y, w: d, h: d, fill: { color: fondo }, line: { color: fondo }, objectName: nombre + " fondo" });
    s.addImage({ data: await icono(Comp, color), x: x + d * 0.25, y: y + d * 0.25, w: d * 0.5, h: d * 0.5, objectName: nombre });
  };
  const imagenAjustada = (s, archivo, pw, ph, x, y, w, h, nombre) => {
    let iw = w, ih = w * ph / pw;
    if (ih > h) { ih = h; iw = h * pw / ph; }
    s.addImage({ path: archivo, x: x + (w - iw) / 2, y: y + (h - ih) / 2, w: iw, h: ih, objectName: nombre });
  };

  // ================= 1. Portada
  pres.addSection({ title: "Inicio" });
  let s = pres.addSlide({ masterName: "PORTADA", sectionTitle: "Inicio" });
  txt(s, "UNIVERSIDAD NACIONAL DE INGENIERÍA · SISTEMAS DE GESTIÓN DE BASE DE DATOS (SW609) · 2026-2",
    { x: 0.8, y: 0.7, w: 11.7, h: 0.4, fontSize: 13, color: C.accent2, bold: true, charSpacing: 1 });
  s.addText("RutaAcadémica", { placeholder: "title" });
  s.addText("Matrícula por turnos y seguimiento académico con SQL Server y MongoDB", { placeholder: "body" });
  txt(s, [
    { text: "Startup AcadémicaTech · Trabajo final (TF1)", options: { breakLine: true, bold: true } },
    { text: "Docente: Mg. Richard Leonardo Berrocal Navarro", options: { breakLine: true } },
    { text: "Diciembre de 2026" }
  ], { x: 0.8, y: 5.6, w: 8, h: 1.1, fontSize: 15, color: C.background1, paraSpaceAfter: 4 });
  await circuloIcono(s, fa.FaRoute, 10.9, 5.2, 1.5, HEX.accent1, HEX.lt1, "Icono de ruta");
  s.addNotes("Presentación del producto RutaAcadémica de la startup AcadémicaTech para el trabajo final del curso.");

  // ================= 2. Equipo
  pres.addSection({ title: "Equipo y problema" });
  s = contenido("El equipo AcadémicaTech", "Equipo y problema");
  const equipo = [
    ["LE", "Luis Gabriel Eustaquio Avila", "20240206G", "Team Leader", "Módulo 1 · Estructura académica"],
    ["MG", "Marco Sebastian Gomez Felix", "20241353G", "Integrante", "Módulo 2 · Docentes, secciones y aulas"],
    ["PM", "Pablo Antonio Muñoz Bolaños", "20242090F", "Integrante", "Módulo 3 · Estudiantes y matrícula"],
    ["LP", "Luis Antonio Paucar Ventura", "20240124K", "Integrante", "Módulo 4 · Evaluación, asistencia y riesgo"]];
  equipo.forEach(([ini, nombre, cod, rol, mod], i) => {
    const x = 0.6 + i * 3.1;
    caja(s, x, 1.6, 2.85, 4.9, HEX.lt2, "Tarjeta " + nombre);
    s.addShape(pres.shapes.OVAL, { x: x + 0.72, y: 1.95, w: 1.4, h: 1.4, fill: { color: i === 0 ? C.accent2 : C.accent1 }, line: { color: C.background1, width: 2 }, objectName: "Foto " + nombre });
    txt(s, ini, { x: x + 0.72, y: 1.95, w: 1.4, h: 1.4, fontSize: 30, bold: true, color: C.background1, align: "center", valign: "middle", fontFace: THEME.headFontFace });
    txt(s, nombre, { x: x + 0.2, y: 3.6, w: 2.45, h: 0.8, fontSize: 16, bold: true, color: C.text2, align: "center" });
    txt(s, cod, { x: x + 0.2, y: 4.4, w: 2.45, h: 0.3, fontSize: 13, color: C.accent6, align: "center" });
    txt(s, rol, { x: x + 0.2, y: 4.8, w: 2.45, h: 0.35, fontSize: 14, bold: true, color: i === 0 ? C.accent4 : C.accent1, align: "center" });
    txt(s, mod, { x: x + 0.2, y: 5.3, w: 2.45, h: 0.8, fontSize: 14, color: C.text1, align: "center" });
  });
  s.addNotes("Los círculos con iniciales se reemplazan por la foto de cada integrante. Cada uno fue responsable de un módulo del modelo.");

  // ================= 3. Problema
  s = contenido("Cinco problemas de la matrícula por turnos", "Equipo y problema");
  const problemas = [
    [fa.FaServer, "P1", "Saturación del portal", "Muchos estudiantes consultan las vacantes a la vez"],
    [fa.FaUserMinus, "P2", "Vacantes que desaparecen", "La vacante se pierde al confirmar y hay que rehacer el horario"],
    [fa.FaHourglassHalf, "P3", "\"Campeo\" de vacantes", "Cursos retenidos sin confirmar a la espera de una ampliación"],
    [fa.FaPuzzlePiece, "P4", "Carga difícil de armar", "Prerrequisitos, créditos y cruces se revisan tarde"],
    [fa.FaChartLine, "P5", "Seguimiento disperso", "Notas, asistencia y tutorías separadas: el riesgo se ve tarde"]];
  for (let i = 0; i < problemas.length; i++) {
    const [Ic, cod, t, d] = problemas[i];
    const x = 0.6 + i * 2.48;
    caja(s, x, 1.7, 2.28, 4.6, HEX.lt2, "Problema " + cod);
    await circuloIcono(s, Ic, x + 0.69, 2.0, 0.9, HEX.accent1, HEX.lt1, "Icono " + cod);
    txt(s, cod, { x: x + 0.15, y: 3.1, w: 1.98, h: 0.4, fontSize: 16, bold: true, color: C.accent4, align: "center" });
    txt(s, t, { x: x + 0.15, y: 3.5, w: 1.98, h: 0.8, fontSize: 17, bold: true, color: C.text2, align: "center", fontFace: THEME.headFontFace });
    txt(s, d, { x: x + 0.15, y: 4.4, w: 1.98, h: 1.7, fontSize: 14, color: C.text1, align: "center" });
  }
  txt(s, "Fuente: entrevistas a estudiantes, docentes y personal de gestión (sección 2.1) y Reglamento de matrícula UNI (2018).",
    { x: 0.6, y: 6.5, w: 12, h: 0.3, fontSize: 11, italic: true, color: C.accent6 });

  // ================= 4. Segmentos y entrevistas
  s = contenido("A quién atiende y cómo lo validamos", "Equipo y problema");
  const segmentos = [
    [fa.FaUserGraduate, "Estudiantes de pregrado", "Arman su carga y compiten por vacantes en su turno"],
    [fa.FaChalkboardTeacher, "Docentes y tutores", "Registran notas y asistencia; acompañan a quien está en riesgo"],
    [fa.FaUniversity, "Gestión académica", "Programan secciones, aprueban ampliaciones y vigilan el proceso"]];
  for (let i = 0; i < 3; i++) {
    const y = 1.65 + i * 1.6;
    await circuloIcono(s, segmentos[i][0], 0.6, y, 1.0, HEX.accent1, HEX.lt1, "Segmento " + (i + 1));
    txt(s, segmentos[i][1], { x: 1.85, y: y + 0.05, w: 5.4, h: 0.45, fontSize: 20, bold: true, color: C.text2, fontFace: THEME.headFontFace });
    txt(s, segmentos[i][2], { x: 1.85, y: y + 0.5, w: 5.4, h: 0.6, fontSize: 15 });
  }
  caja(s, 7.8, 1.65, 4.9, 4.7, HEX.dk2, "Resumen de entrevistas");
  txt(s, "6", { x: 8.2, y: 1.9, w: 4.1, h: 1.3, fontSize: 72, bold: true, color: C.accent2, fontFace: THEME.headFontFace });
  txt(s, "entrevistas semiestructuradas", { x: 8.2, y: 3.2, w: 4.1, h: 0.4, fontSize: 18, bold: true, color: C.background1 });
  txt(s, [
    { text: "Confirmaron los cinco problemas (P1 a P5)", options: { bullet: true, breakLine: true } },
    { text: "Validaron las tres hipótesis (H1 a H3)", options: { bullet: true, breakLine: true } },
    { text: "Perder la vacante al confirmar fue la principal queja", options: { bullet: true } }
  ], { x: 8.2, y: 3.8, w: 4.2, h: 2.2, fontSize: 15, color: C.background1, paraSpaceAfter: 8 });

  // ================= 5. Requisitos
  pres.addSection({ title: "Diseño" });
  s = contenido("De las entrevistas a los requisitos", "Diseño");
  const req = [["22", "requisitos funcionales", "RF-01 a RF-22"], ["9", "requisitos no funcionales", "RNF-01 a RNF-09"], ["12", "reglas de negocio", "RN-01 a RN-12"]];
  req.forEach(([n, t, r], i) => {
    const x = 0.6 + i * 4.1;
    caja(s, x, 1.7, 3.8, 2.6, HEX.lt2, "Cifra " + t);
    txt(s, n, { x: x + 0.3, y: 1.85, w: 3.2, h: 1.3, fontSize: 66, bold: true, color: C.accent1, fontFace: THEME.headFontFace });
    txt(s, t, { x: x + 0.3, y: 3.2, w: 3.2, h: 0.45, fontSize: 18, bold: true, color: C.text2 });
    txt(s, r, { x: x + 0.3, y: 3.65, w: 3.2, h: 0.35, fontSize: 14, color: C.accent6 });
  });
  txt(s, "Ejemplos que guían el modelo", { x: 0.6, y: 4.65, w: 12, h: 0.4, fontSize: 20, bold: true, color: C.text2, fontFace: THEME.headFontFace });
  txt(s, [
    { text: "RN-01: el turno de matrícula se asigna por orden de mérito (promedio ponderado)", options: { bullet: true, breakLine: true } },
    { text: "RN-09: una reserva no confirmada vence y libera la vacante", options: { bullet: true, breakLine: true } },
    { text: "RNF-08: toda ampliación y matrícula queda registrada con su autor (auditoría)", options: { bullet: true } }
  ], { x: 0.6, y: 5.1, w: 12, h: 1.5, fontSize: 16, paraSpaceAfter: 6 });

  // ================= 6. Modelo lógico
  s = contenido("Modelo entidad-relación: 27 tablas en 5 módulos", "Diseño");
  imagenAjustada(s, MERMAID("figura-06.png"), 9272, 5830, 0.6, 1.45, 8.6, 5.4, "Diagrama lógico");
  const mods = ["M1 Estructura académica", "M2 Docentes, secciones y aulas", "M3 Estudiantes y matrícula", "M4 Evaluación, asistencia y riesgo", "Transversal: seguridad y auditoría"];
  mods.forEach((m, i) => {
    caja(s, 9.5, 1.55 + i * 1.03, 3.2, 0.85, i === 4 ? HEX.lt2 : HEX.accent1, "Módulo " + (i + 1));
    txt(s, m, { x: 9.7, y: 1.55 + i * 1.03, w: 2.8, h: 0.85, fontSize: 14, bold: true, color: i === 4 ? C.text2 : C.background1, valign: "middle" });
  });

  // ================= 7. SGBD
  pres.addSection({ title: "Implementación" });
  s = contenido("Dos motores, cada uno para lo que hace mejor", "Implementación");
  const sgbd = [
    [fa.FaDatabase, "SQL Server 2025 Express", "Fuente de verdad: matrícula, notas y asistencia", [
      "Transacciones para reservar la última vacante sin conflictos",
      "Restricciones, procedimientos y disparadores",
      "Planes de ejecución para medir mejoras"]],
    [fa.FaLeaf, "MongoDB 9.0", "Panel del tutor: lecturas rápidas en un solo documento", [
      "Proyección de los datos de SQL Server",
      "Validación con $jsonSchema",
      "Consultas de agregación MQL"]]];
  for (let i = 0; i < 2; i++) {
    const [Ic, t, sub, items] = sgbd[i];
    const x = 0.6 + i * 6.15;
    caja(s, x, 1.6, 5.9, 3.9, i === 0 ? HEX.lt2 : "F4F7F5", "Motor " + t);
    await circuloIcono(s, Ic, x + 0.35, 1.9, 1.0, i === 0 ? HEX.dk2 : HEX.accent1, HEX.lt1, "Icono " + t);
    txt(s, t, { x: x + 1.6, y: 1.95, w: 4.1, h: 0.5, fontSize: 22, bold: true, color: C.text2, fontFace: THEME.headFontFace });
    txt(s, sub, { x: x + 1.6, y: 2.45, w: 4.1, h: 0.6, fontSize: 14, italic: true, color: C.accent6 });
    txt(s, items.map((it, k) => ({ text: it, options: { bullet: true, breakLine: k < items.length - 1 } })),
      { x: x + 0.4, y: 3.4, w: 5.1, h: 2.8, fontSize: 17, paraSpaceAfter: 10 });
  }

  txt(s, "SQL Server es la fuente de verdad; MongoDB recibe una proyección de sus datos.", { x: 0.6, y: 5.85, w: 12.1, h: 0.5, fontSize: 18, bold: true, italic: true, color: C.accent4, align: "center" });

  // ================= 8. ER físico
  s = contenido("Modelo físico en SQL Server", "Implementación");
  imagenAjustada(s, R("diagramas/erd-editor/png/completo.png"), 3499, 1686, 0.6, 1.4, 12.1, 5.2, "Diagrama físico completo");
  txt(s, "Diagrama elaborado en ERD Editor a partir de los scripts DDL. Cada módulo tiene además su vista detallada en el informe (sección 4.2.1).",
    { x: 0.6, y: 6.6, w: 12.1, h: 0.3, fontSize: 11, italic: true, color: C.accent6 });

  // ================= 9. MongoDB
  s = contenido("Colecciones y patrones en MongoDB", "Implementación");
  imagenAjustada(s, R("docs/evidencias/mongodb_compass_colecciones.png"), 1920, 1020, 0.6, 1.5, 6.2, 4.8, "Evidencia MongoDB Compass");
  const patrones = [
    ["Embedded Document", "Las sesiones van dentro del documento del estudiante tutorado"],
    ["Subset", "Solo las últimas notas y asistencias que el tutor necesita ver"],
    ["Extended Reference", "Datos del curso y la sección copiados junto a la referencia"],
    ["Computed", "Indicador de riesgo calculado por SQL Server y totales con $inc"]];
  patrones.forEach(([p, d], i) => {
    const y = 1.5 + i * 1.25;
    caja(s, 7.1, y, 5.6, 1.1, HEX.lt2, "Patrón " + p);
    txt(s, p, { x: 7.3, y: y + 0.1, w: 5.2, h: 0.4, fontSize: 17, bold: true, color: C.accent1 });
    txt(s, d, { x: 7.3, y: y + 0.5, w: 5.2, h: 0.55, fontSize: 14 });
  });
  txt(s, "Colecciones sesiones_tutoria y seguimiento_riesgo en MongoDB Compass", { x: 0.6, y: 6.45, w: 6.2, h: 0.3, fontSize: 11, italic: true, color: C.accent6, align: "center" });

  // ================= 10. Scripts y ejecución
  s = contenido("Todo se ejecutó y midió en ambos motores", "Implementación");
  const stats = [["28", "consultas y procedimientos T-SQL (C-01 a C-28)"], ["6", "disparadores de control e histórico"], ["4", "planes de ejecución con índice propuesto"], ["12", "consultas MQL en MongoDB (Q-01 a Q-12)"]];
  stats.forEach(([n, t], i) => {
    const y = 1.55 + i * 1.25;
    txt(s, n, { x: 0.6, y, w: 1.5, h: 1.0, fontSize: 48, bold: true, color: C.accent1, fontFace: THEME.headFontFace, valign: "middle" });
    txt(s, t, { x: 2.15, y, w: 3.6, h: 1.0, fontSize: 16, valign: "middle" });
  });
  imagenAjustada(s, R("docs/evidencias/sqlserver_ssms_tablas.png"), 1920, 1020, 6.1, 1.5, 6.6, 3.6, "Evidencia SSMS");
  txt(s, [
    { text: "scripts/sql: ", options: { bold: true } }, { text: "reset, DDL, datos, objetos, consultas, volumen y planes", options: { breakLine: true } },
    { text: "scripts/mongo: ", options: { bold: true } }, { text: "colecciones, datos proyectados, consultas y pruebas de validación" }
  ], { x: 6.1, y: 5.3, w: 6.6, h: 1.0, fontSize: 14, paraSpaceAfter: 4 });

  // ================= 11. Planes de ejecución (gráfico)
  s = contenido("Los índices propuestos redujeron las lecturas lógicas", "Implementación");
  s.addChart(pres.charts.BAR, [
    { name: "Antes", labels: ["P-01 · C-04 (Eustaquio)", "P-02 · C-24 (Gomez)", "P-03 · C-13 (Muñoz)", "P-04 · C-17 (Paucar)"], values: [334, 12228, 849, 1280] },
    { name: "Con índice", labels: ["P-01 · C-04 (Eustaquio)", "P-02 · C-24 (Gomez)", "P-03 · C-13 (Muñoz)", "P-04 · C-17 (Paucar)"], values: [49, 1829, 50, 22] }
  ], {
    x: 0.6, y: 1.45, w: 8.2, h: 5.2, barDir: "bar", barGrouping: "clustered", barGapWidthPct: 60,
    chartColors: [HEX.accent5, HEX.accent1], showValue: true, dataLabelPosition: "outEnd", dataLabelFontSize: 12, dataLabelFormatCode: "0",
    dataLabelFontFace: "+mn-lt", dataLabelColor: C.text1,
    catAxisLabelFontFace: "+mn-lt", catAxisLabelFontSize: 13, catAxisLabelColor: C.text1, catAxisOrientation: "maxMin",
    valAxisHidden: true, valGridLine: { style: "none" }, catGridLine: { style: "none" },
    showLegend: true, legendPos: "t", legendFontFace: "+mn-lt", legendFontSize: 13, legendColor: C.text1,
    showTitle: true, title: "Lecturas lógicas por consulta", titleFontFace: "+mn-lt", titleFontSize: 15, titleColor: C.text2
  });
  const mejoras = [["−85 %", "P-01 · índice columnar"], ["−85 %", "P-02 · dos índices"], ["−94 %", "P-03 · índice filtrado"], ["−98 %", "P-04 · dos índices"]];
  mejoras.forEach(([n, t], i) => {
    const y = 1.55 + i * 1.27;
    caja(s, 9.2, y, 3.5, 1.1, i % 2 ? HEX.lt2 : "F4F7F5", "Mejora " + t);
    txt(s, n, { x: 9.4, y: y + 0.08, w: 3.1, h: 0.6, fontSize: 28, bold: true, color: C.accent4, fontFace: THEME.headFontFace });
    txt(s, t, { x: 9.4, y: y + 0.68, w: 3.1, h: 0.35, fontSize: 14 });
  });

  // ================= 12. Aportes por integrante
  s = contenido("Lo que implementó cada integrante", "Implementación");
  const aportes = [
    ["Eustaquio · M1", ["Consultas C-01 a C-05", "C-21 cuellos de botella", "C-22 malla con cursor", "T-01 prerrequisitos circulares", "P-01 · Q-01 a Q-03"]],
    ["Gomez · M2", ["Consultas C-06 a C-10", "C-23 secciones críticas", "C-24 carga docente", "T-02 aforo · T-03 ampliaciones", "P-02 · Q-04 a Q-06"]],
    ["Muñoz · M3", ["Consultas C-11 a C-15", "Reserva atómica de vacante", "C-25 repitencia · C-26 reservas", "T-04 histórico de matrícula", "P-03 · Q-07 a Q-09"]],
    ["Paucar · M4", ["Consultas C-16 a C-20", "Vista del indicador de riesgo", "C-27 riesgo · C-28 alertas", "T-05 y T-06 recálculo", "P-04 · Q-10 a Q-12"]]];
  aportes.forEach(([n, items], i) => {
    const x = 0.6 + i * 3.1;
    caja(s, x, 1.6, 2.85, 0.75, HEX.dk2, "Encabezado " + n);
    txt(s, n, { x: x + 0.15, y: 1.6, w: 2.55, h: 0.75, fontSize: 18, bold: true, color: C.background1, valign: "middle", align: "center", fontFace: THEME.headFontFace });
    caja(s, x, 2.5, 2.85, 3.1, HEX.lt2, "Aportes " + n);
    txt(s, items.map((it, k) => ({ text: it, options: { bullet: true, breakLine: k < items.length - 1 } })),
      { x: x + 0.15, y: 2.65, w: 2.6, h: 2.85, fontSize: 14, paraSpaceAfter: 8 });
  });

  txt(s, "Cada integrante diseñó, implementó y midió las consultas de su módulo en SQL Server y en MongoDB.", { x: 0.6, y: 5.85, w: 12.1, h: 0.5, fontSize: 16, italic: true, color: C.accent6 });

  // ================= 13. Conclusiones
  pres.addSection({ title: "Cierre" });
  s = contenido("Cada problema tiene respuesta en la base de datos", "Cierre");
  const sol = [
    ["P1 y P2", "Reserva y confirmación en transacciones con bloqueo: probado con dos sesiones simultáneas, nadie obtiene la última vacante dos veces"],
    ["P3", "Las reservas vencen (15 min) y sp_liberar_reservas_vencidas las devuelve; T-03 registra cada ampliación"],
    ["P4", "Prerrequisitos, créditos y tope por turno se validan antes de confirmar la matrícula"],
    ["P5", "T-05 y T-06 recalculan el riesgo con cada nota o asistencia y C-28 genera alertas para el tutor"]];
  sol.forEach(([p, d], i) => {
    const y = 1.6 + i * 1.2;
    s.addShape(pres.shapes.OVAL, { x: 0.6, y: y + 0.05, w: 0.9, h: 0.9, fill: { color: C.accent1 }, line: { color: C.accent1 }, objectName: "Marca " + p });
    txt(s, p, { x: 0.6, y: y + 0.05, w: 0.9, h: 0.9, fontSize: 14, bold: true, color: C.background1, align: "center", valign: "middle" });
    txt(s, d, { x: 1.75, y, w: 10.9, h: 1.0, fontSize: 17, valign: "middle" });
  });
  txt(s, "SQL Server es la fuente de verdad; MongoDB recibe una proyección para el panel del tutor.",
    { x: 0.6, y: 6.4, w: 12.1, h: 0.4, fontSize: 16, italic: true, bold: true, color: C.accent4 });

  // ================= 14. Recomendaciones
  s = contenido("Recomendaciones y trabajo futuro", "Cierre");
  const rec = [
    [fa.FaTachometerAlt, "Pruebas de carga", "Simular cientos de matrículas simultáneas antes de implementarlo"],
    [fa.FaSyncAlt, "Sincronización automática", "Proceso programado o captura de cambios de SQL Server a MongoDB"],
    [fa.FaUserShield, "Seguridad por rol", "Inicios de sesión y roles por perfil, conexiones cifradas"],
    [fa.FaBrain, "Modelos predictivos", "Anticipar el riesgo académico con el historial de notas y asistencia"]];
  for (let i = 0; i < 4; i++) {
    const [Ic, t, d] = rec[i];
    const x = 0.6 + (i % 2) * 6.15, y = 1.65 + Math.floor(i / 2) * 2.5;
    caja(s, x, y, 5.9, 2.2, HEX.lt2, "Recomendación " + t);
    await circuloIcono(s, Ic, x + 0.35, y + 0.5, 1.1, HEX.accent1, HEX.lt1, "Icono " + t);
    txt(s, t, { x: x + 1.75, y: y + 0.45, w: 3.9, h: 0.5, fontSize: 20, bold: true, color: C.text2, fontFace: THEME.headFontFace });
    txt(s, d, { x: x + 1.75, y: y + 1.0, w: 3.9, h: 0.9, fontSize: 15 });
  }

  // ================= 15. Cierre
  s = pres.addSlide({ masterName: "PORTADA", sectionTitle: "Cierre" });
  s.addText("Gracias", { placeholder: "title" });
  s.addText("AcadémicaTech · RutaAcádemica".replace("Acádemica", "Académica"), { placeholder: "body" });
  txt(s, "Eustaquio Avila · Gomez Felix · Muñoz Bolaños · Paucar Ventura", { x: 0.8, y: 5.6, w: 9, h: 0.5, fontSize: 16, color: C.background1 });
  await circuloIcono(s, fa.FaRoute, 10.9, 5.2, 1.5, HEX.accent1, HEX.lt1, "Icono de ruta");

  await pres.writeFile({ fileName: SALIDA });
  await applyTheme(SALIDA, THEME);
  console.log("ok", SALIDA);
})().catch(e => { console.error(e); process.exit(1); });
