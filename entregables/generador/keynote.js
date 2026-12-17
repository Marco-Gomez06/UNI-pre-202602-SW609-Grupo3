// Presentación del TF1 (keynote). Uso: node keynote.js <raiz repo> <salida.pptx>
// Cada diapositiva lleva el contenido del guion (docs/exposicion/guion-exposicion.md) y quién la expone.
// Las notas del orador se toman del guion: el texto citado (>) bajo cada marca **[Diapositiva N]**.
// Los resultados de las pruebas se copian de scripts/sql/salidas y de la demostración de MongoDB,
// para no tener que ejecutar los scripts durante la exposición.
const fs = require("fs");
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
const SUAVE = "F4F7F5";
const ROJO_SUAVE = "F8E6E0";
const VERDE_SUAVE = "DDEFE5";

// ---------- notas del orador desde el guion
const GUION = R("docs/exposicion/guion-exposicion.md");
const textoGuion = fs.existsSync(GUION) ? fs.readFileSync(GUION, "utf8").replace(/\r/g, "") : "";
function notasDe(n) {
  const lineas = textoGuion.split("\n");
  const marca = new RegExp("^\\*\\*\\[Diapositiva " + n + "(\\]|[ ·:,])");
  const i = lineas.findIndex(l => marca.test(l));
  if (i < 0) return "";
  const out = [];
  for (let k = i + 1; k < lineas.length; k++) {
    const l = lineas[k];
    if (/^\*\*\[Diapositiva /.test(l) || /^#{2,3} /.test(l) || /^---/.test(l)) break;
    if (l.startsWith(">")) out.push(l.replace(/^>\s?/, "").replace(/\*\*|\*|`/g, ""));
  }
  return out.join("\n").replace(/\n{3,}/g, "\n\n").trim();
}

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
      { placeholder: { options: { name: "title", type: "title", x: 0.6, y: 0.35, w: 10.0, h: 0.85, fontSize: 30, bold: true, color: C.text2, fontFace: THEME.headFontFace, align: "left", valign: "middle", margin: 0 }, text: "" } },
    ],
    slideNumber: { x: 12.2, y: 7.05, w: 0.5, h: 0.3, fontSize: 10, color: C.accent3, align: "right" }
  });

  let numero = 0;
  const conNotas = (s) => { numero++; const n = notasDe(numero); if (n) s.addNotes(n); return s; };
  const NOMBRE_COMPLETO = { Eustaquio: "LUIS GABRIEL EUSTAQUIO AVILA", Gomez: "MARCO SEBASTIAN GOMEZ FELIX", "Muñoz": "PABLO ANTONIO MUÑOZ BOLAÑOS", Paucar: "LUIS ANTONIO PAUCAR VENTURA" };
  // pie de página: nombre del curso y, en mayúsculas, quien expone la diapositiva
  const pie = (s, expositor, oscuro) => s.addText([
    { text: "RutaAcadémica · SW609 · TF1  ·  " },
    { text: NOMBRE_COMPLETO[expositor], options: { bold: true, color: oscuro ? HEX.accent2 : COLOR_EXPOSITOR[expositor] } }
  ], { isTextBox: true, x: 0.6, y: 7.05, w: 9, h: 0.3, fontSize: 10, color: oscuro ? C.accent5 : C.accent3, margin: 0, objectName: "Pie de página" });
  const COLOR_EXPOSITOR = { Eustaquio: HEX.accent2, Gomez: HEX.accent1, "Muñoz": HEX.accent6, Paucar: HEX.accent4 };
  const contenido = (titulo, seccion, expositor) => {
    const s = pres.addSlide({ masterName: "CONTENIDO", sectionTitle: seccion });
    s.addText(titulo, { placeholder: "title" });
    if (expositor) {
      const col = COLOR_EXPOSITOR[expositor];
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 10.85, y: 0.5, w: 1.85, h: 0.5, rectRadius: 0.25, fill: { color: col }, line: { color: col }, objectName: "Expone " + expositor });
      s.addText("Expone: " + expositor, { isTextBox: true, x: 10.85, y: 0.5, w: 1.85, h: 0.5, margin: 0, fontSize: 13, bold: true, color: C.background1, align: "center", valign: "middle" });
      pie(s, expositor, false);
    }
    return conNotas(s);
  };
  const caja = (s, x, y, w, h, fill, nombre) => s.addShape(pres.shapes.ROUNDED_RECTANGLE,
    { x, y, w, h, rectRadius: 0.1, fill: { color: fill }, line: { color: fill }, objectName: nombre });
  const txt = (s, t, o) => s.addText(t, { isTextBox: true, margin: 0, valign: "top", fontSize: 15, color: C.text1, ...o });
  const vinetas = (items, extra = {}) => items.map((it, k) => {
    const fin = k === items.length - 1;
    if (Array.isArray(it)) return [
      { text: it[0] + " ", options: { bold: true, color: HEX.accent1, bullet: true, ...extra } },
      { text: it[1], options: { breakLine: !fin } }];
    return [{ text: it, options: { bullet: true, breakLine: !fin, ...extra } }];
  }).flat();
  const circuloIcono = async (s, Comp, x, y, d, fondo, color, nombre) => {
    s.addShape(pres.shapes.OVAL, { x, y, w: d, h: d, fill: { color: fondo }, line: { color: fondo }, objectName: nombre + " fondo" });
    s.addImage({ data: await icono(Comp, color), x: x + d * 0.25, y: y + d * 0.25, w: d * 0.5, h: d * 0.5, objectName: nombre });
  };
  const imagenAjustada = (s, archivo, pw, ph, x, y, w, h, nombre) => {
    let iw = w, ih = w * ph / pw;
    if (ih > h) { ih = h; iw = h * pw / ph; }
    s.addImage({ path: archivo, x: x + (w - iw) / 2, y: y + (h - ih) / 2, w: iw, h: ih, objectName: nombre });
  };
  const codigo = (s, texto, x, y, w, h, nombre, fontSize = 13) => {
    caja(s, x, y, w, h, HEX.dk2, nombre);
    txt(s, texto, { x: x + 0.2, y: y + 0.12, w: w - 0.4, h: h - 0.24, fontFace: "Consolas", fontSize, color: C.background1, valign: "middle" });
  };
  const etiqueta = (s, texto, x, y, w, color) => txt(s, texto, { x, y, w, h: 0.35, fontSize: 14, bold: true, color, charSpacing: 1 });
  // tabla de resultados: filas[0] es el encabezado
  const tabla = (s, filas, x, y, colW, opciones = {}) => {
    const fs = opciones.fontSize || 14;
    const rows = filas.map((f, i) => f.map(c => {
      const celda = typeof c === "object" ? c : { text: String(c) };
      const o = i === 0
        ? { bold: true, color: HEX.lt1, fill: { color: HEX.accent1 } }
        : { color: HEX.dk1, fill: { color: i % 2 ? HEX.lt1 : HEX.lt2 } };
      return { text: celda.text, options: { ...o, ...(celda.options || {}) } };
    }));
    s.addTable(rows, { x, y, w: colW.reduce((a, b) => a + b, 0), colW, fontSize: fs, fontFace: THEME.bodyFontFace,
      border: { type: "solid", pt: 0.75, color: HEX.accent5 }, valign: "middle", margin: [3, 6, 3, 6], autoPage: false, ...opciones.extra });
  };
  const rechazo = { options: { bold: true, color: HEX.accent4 } };
  const ok = { options: { bold: true, color: HEX.accent1 } };

  // ---------------- plantilla de módulo: objetos a la izquierda, resultados a la derecha
  const moduloSlide = (titulo, expositor, encabezado, objetos, pregunta, resultados) => {
    const s = contenido(titulo, "Módulos", expositor);
    caja(s, 0.6, 1.45, 3.5, 0.6, HEX.dk2, "Encabezado objetos");
    txt(s, encabezado, { x: 0.75, y: 1.45, w: 3.2, h: 0.6, fontSize: 16, bold: true, color: C.background1, valign: "middle" });
    caja(s, 0.6, 2.15, 3.5, 4.65, HEX.lt2, "Objetos del módulo");
    txt(s, vinetas(objetos), { x: 0.8, y: 2.3, w: 3.15, h: 4.4, fontSize: 14, paraSpaceAfter: 6 });
    let y = 1.45;
    if (pregunta) {
      txt(s, pregunta, { x: 4.4, y, w: 8.3, h: 0.55, fontSize: 17, italic: true, bold: true, color: C.accent4, valign: "middle" });
      y += 0.7;
    }
    const alto = (6.8 - y - (resultados.length - 1) * 0.15) / resultados.length;
    resultados.forEach(([lead, desc], i) => {
      const yy = y + i * (alto + 0.15);
      caja(s, 4.4, yy, 8.3, alto, i % 2 ? SUAVE : HEX.lt2, "Resultado " + lead);
      txt(s, lead, { x: 4.6, y: yy, w: 2.2, h: alto, fontSize: 16, bold: true, color: C.accent1, valign: "middle", fontFace: THEME.headFontFace });
      txt(s, desc, { x: 6.9, y: yy, w: 5.6, h: alto, fontSize: 15, valign: "middle" });
    });
    return s;
  };

  // ================= 1. Portada (Eustaquio)
  pres.addSection({ title: "Inicio" });
  let s = conNotas(pres.addSlide({ masterName: "PORTADA", sectionTitle: "Inicio" }));
  pie(s, "Eustaquio", true);
  txt(s, "UNIVERSIDAD NACIONAL DE INGENIERÍA · SISTEMAS DE GESTIÓN DE BASE DE DATOS (SW609) · 2026-2",
    { x: 0.8, y: 0.7, w: 11.7, h: 0.4, fontSize: 13, color: C.accent2, bold: true, charSpacing: 1 });
  s.addText("RutaAcadémica", { placeholder: "title" });
  s.addText("Matrícula por turnos y seguimiento académico con SQL Server (operación) y MongoDB (panel del tutor)", { placeholder: "body" });
  txt(s, [
    { text: "Startup AcadémicaTech · Trabajo final (TF1)", options: { breakLine: true, bold: true } },
    { text: "Docente: Mg. Richard Leonardo Berrocal Navarro", options: { breakLine: true } },
    { text: "Diciembre de 2026" }
  ], { x: 0.8, y: 5.6, w: 8, h: 1.1, fontSize: 15, color: C.background1, paraSpaceAfter: 4 });
  await circuloIcono(s, fa.FaRoute, 10.9, 5.2, 1.5, HEX.accent1, HEX.lt1, "Icono de ruta");

  // ================= 2. Equipo (Eustaquio)
  pres.addSection({ title: "Equipo y problema" });
  s = contenido("El equipo AcadémicaTech", "Equipo y problema", "Eustaquio");
  const equipo = [
    ["LE", "Luis Gabriel Eustaquio Avila", "20240206G", "Team Leader", "Módulo 1 · Estructura académica", "Planes, cursos, prerrequisitos y turnos"],
    ["MG", "Marco Sebastian Gomez Felix", "20241353G", "Integrante", "Módulo 2 · Docentes, secciones y aulas", "Carga docente, aforo y ampliaciones"],
    ["PM", "Pablo Antonio Muñoz Bolaños", "20242090F", "Integrante", "Módulo 3 · Estudiantes y matrícula", "Reserva, confirmación e historial"],
    ["LP", "Luis Antonio Paucar Ventura", "20240124K", "Integrante", "Módulo 4 · Evaluación, asistencia y riesgo", "Notas, asistencia, alertas y tutoría"]];
  equipo.forEach(([ini, nombre, cod, rol, mod, det], i) => {
    const x = 0.6 + i * 3.1;
    caja(s, x, 1.45, 2.85, 4.75, HEX.lt2, "Tarjeta " + nombre);
    s.addShape(pres.shapes.OVAL, { x: x + 0.77, y: 1.65, w: 1.3, h: 1.3, fill: { color: i === 0 ? C.accent2 : C.accent1 }, line: { color: C.background1, width: 2 }, objectName: "Foto " + nombre });
    txt(s, ini, { x: x + 0.77, y: 1.65, w: 1.3, h: 1.3, fontSize: 28, bold: true, color: C.background1, align: "center", valign: "middle", fontFace: THEME.headFontFace });
    txt(s, nombre, { x: x + 0.15, y: 3.1, w: 2.55, h: 0.7, fontSize: 16, bold: true, color: C.text2, align: "center" });
    txt(s, cod + " · " + rol, { x: x + 0.15, y: 3.85, w: 2.55, h: 0.35, fontSize: 14, bold: true, color: i === 0 ? C.accent4 : C.accent1, align: "center" });
    txt(s, mod, { x: x + 0.15, y: 4.35, w: 2.55, h: 0.75, fontSize: 15, bold: true, color: C.text1, align: "center" });
    txt(s, det, { x: x + 0.15, y: 5.15, w: 2.55, h: 0.8, fontSize: 14, color: C.accent6, align: "center" });
  });
  caja(s, 0.6, 6.35, 12.1, 0.5, HEX.dk2, "Nota del equipo");
  txt(s, "Cada integrante diseñó, implementó y midió su módulo · La parte transversal (seguridad y auditoría) la trabajamos entre todos",
    { x: 0.8, y: 6.35, w: 11.7, h: 0.5, fontSize: 15, color: C.background1, valign: "middle", align: "center" });

  // ================= 3. Problema (Eustaquio)
  s = contenido("Cinco problemas de la matrícula por turnos", "Equipo y problema", "Eustaquio");
  const problemas = [
    [fa.FaServer, "P1", "Saturación del portal", "Al abrir el turno, cientos de estudiantes consultan las vacantes a la vez y el portal se vuelve lento"],
    [fa.FaUserMinus, "P2", "Vacantes que desaparecen", "Arman el horario, ven vacante y al confirmar ya no hay: rehacen todo. La queja más repetida"],
    [fa.FaHourglassHalf, "P3", "\"Campeo\" de vacantes", "Se retienen vacantes que no se usarán, a la espera de una ampliación, y se perjudica a los demás"],
    [fa.FaPuzzlePiece, "P4", "Carga difícil de armar", "Prerrequisitos, tope de créditos y cruces se revisan tarde, a veces con la matrícula ya hecha"],
    [fa.FaChartLine, "P5", "Seguimiento disperso", "Notas, asistencia y tutorías en lugares distintos: el riesgo académico se detecta tarde"]];
  for (let i = 0; i < problemas.length; i++) {
    const [Ic, cod, t, d] = problemas[i];
    const x = 0.6 + i * 2.48;
    caja(s, x, 1.45, 2.28, 4.35, HEX.lt2, "Problema " + cod);
    await circuloIcono(s, Ic, x + 0.74, 1.65, 0.8, HEX.accent1, HEX.lt1, "Icono " + cod);
    txt(s, cod, { x: x + 0.15, y: 2.55, w: 1.98, h: 0.35, fontSize: 16, bold: true, color: C.accent4, align: "center" });
    txt(s, t, { x: x + 0.15, y: 2.9, w: 1.98, h: 0.75, fontSize: 17, bold: true, color: C.text2, align: "center", fontFace: THEME.headFontFace });
    txt(s, d, { x: x + 0.15, y: 3.7, w: 1.98, h: 2.0, fontSize: 14, color: C.text1, align: "center" });
  }
  caja(s, 0.6, 5.95, 12.1, 0.6, HEX.dk2, "Clasificación de los problemas");
  txt(s, [
    { text: "P1 a P4: ", options: { bold: true, color: HEX.accent2 } }, { text: "concurrencia e integridad de datos   ·   " },
    { text: "P5: ", options: { bold: true, color: HEX.accent2 } }, { text: "integración de información   →   por eso usamos dos motores" }
  ], { x: 0.8, y: 5.95, w: 11.7, h: 0.6, fontSize: 16, color: C.background1, valign: "middle", align: "center" });
  txt(s, "Fuente: entrevistas a estudiantes, docentes y personal de gestión (sección 2.1) y Reglamento de matrícula UNI (2018).",
    { x: 0.6, y: 6.65, w: 12, h: 0.3, fontSize: 11, italic: true, color: C.accent6 });

  // ================= 4. Segmentos y entrevistas (Eustaquio)
  s = contenido("A quién atiende y cómo lo validamos", "Equipo y problema", "Eustaquio");
  const segmentos = [
    [fa.FaUserGraduate, "Estudiantes de pregrado", "Arman su carga y compiten por vacantes en su turno"],
    [fa.FaChalkboardTeacher, "Docentes y tutores", "Registran notas y asistencia; acompañan a quien está en riesgo"],
    [fa.FaUniversity, "Gestión académica", "Programan secciones, aprueban ampliaciones y vigilan el proceso"]];
  for (let i = 0; i < 3; i++) {
    const y = 1.55 + i * 1.75;
    await circuloIcono(s, segmentos[i][0], 0.6, y, 1.0, HEX.accent1, HEX.lt1, "Segmento " + (i + 1));
    txt(s, segmentos[i][1], { x: 1.85, y: y + 0.05, w: 4.6, h: 0.45, fontSize: 20, bold: true, color: C.text2, fontFace: THEME.headFontFace });
    txt(s, segmentos[i][2], { x: 1.85, y: y + 0.5, w: 4.6, h: 0.75, fontSize: 15 });
  }
  caja(s, 6.8, 1.45, 5.9, 5.4, HEX.dk2, "Resumen de entrevistas");
  txt(s, "6", { x: 7.15, y: 1.55, w: 1.0, h: 1.0, fontSize: 60, bold: true, color: C.accent2, fontFace: THEME.headFontFace });
  txt(s, "entrevistas semiestructuradas a estudiantes, docentes y gestión (enlaces en el Anexo A)", { x: 8.2, y: 1.7, w: 4.3, h: 0.8, fontSize: 15, bold: true, color: C.background1, valign: "middle" });
  txt(s, [
    { text: "Confirmaron los cinco problemas (P1 a P5)", options: { bullet: true, breakLine: true } },
    { text: "Perder la vacante al confirmar fue la principal queja", options: { bullet: true } }
  ], { x: 7.15, y: 2.7, w: 5.35, h: 0.9, fontSize: 15, color: C.background1, paraSpaceAfter: 6 });
  txt(s, "Validaron las tres hipótesis", { x: 7.15, y: 3.75, w: 5.3, h: 0.4, fontSize: 17, bold: true, color: C.accent2, fontFace: THEME.headFontFace });
  [["H1", "Confirmar la vacante de forma segura"], ["H2", "Reservarla por un tiempo limitado"], ["H3", "Unir notas y asistencia para detectar el riesgo antes"]].forEach(([h, d], i) => {
    const y = 4.25 + i * 0.8;
    s.addShape(pres.shapes.OVAL, { x: 7.15, y, w: 0.62, h: 0.62, fill: { color: C.accent1 }, line: { color: C.accent1 }, objectName: "Hipótesis " + h });
    txt(s, h, { x: 7.15, y, w: 0.62, h: 0.62, fontSize: 14, bold: true, color: C.background1, align: "center", valign: "middle" });
    txt(s, d, { x: 7.95, y, w: 4.55, h: 0.62, fontSize: 15, color: C.background1, valign: "middle" });
  });

  // ================= 5. Requisitos (Muñoz)
  pres.addSection({ title: "Diseño" });
  s = contenido("De las entrevistas a los requisitos", "Diseño", "Muñoz");
  const req = [["22", "requisitos funcionales", "RF-01 a RF-22"], ["9", "requisitos no funcionales", "RNF-01 a RNF-09"], ["12", "reglas de negocio", "RN-01 a RN-12"]];
  req.forEach(([n, t, r], i) => {
    const x = 0.6 + i * 4.1;
    caja(s, x, 1.45, 3.8, 1.55, HEX.lt2, "Cifra " + t);
    txt(s, n, { x: x + 0.25, y: 1.5, w: 1.3, h: 1.45, fontSize: 54, bold: true, color: C.accent1, fontFace: THEME.headFontFace, valign: "middle" });
    txt(s, t, { x: x + 1.6, y: 1.7, w: 2.1, h: 0.7, fontSize: 17, bold: true, color: C.text2 });
    txt(s, r, { x: x + 1.6, y: 2.45, w: 2.1, h: 0.35, fontSize: 14, color: C.accent6 });
  });
  txt(s, "Cada requisito está trazado hasta las tablas y los objetos que lo implementan. Tres ejemplos guían el modelo:",
    { x: 0.6, y: 3.2, w: 12.1, h: 0.4, fontSize: 16, italic: true, color: C.accent6 });
  [["RN-01", "El turno de matrícula se asigna por mérito, según el promedio ponderado", "Por eso existe la tabla de turnos con rango de promedio y tope de créditos"],
   ["RN-09", "Una reserva que no se confirma vence en 15 minutos y libera la vacante", "Ataca directamente el «campeo» de vacantes (P3)"],
   ["RNF-08", "Toda matrícula y toda ampliación queda registrada con su autor", "Tabla de auditoría alimentada por disparadores"]].forEach(([c, r, e], i) => {
    const y = 3.75 + i * 1.03;
    caja(s, 0.6, y, 12.1, 0.9, i % 2 ? SUAVE : HEX.lt2, "Ejemplo " + c);
    txt(s, c, { x: 0.8, y, w: 1.3, h: 0.9, fontSize: 18, bold: true, color: C.accent4, valign: "middle", fontFace: THEME.headFontFace });
    txt(s, r, { x: 2.15, y, w: 5.4, h: 0.9, fontSize: 15, bold: true, valign: "middle" });
    txt(s, "→ " + e, { x: 7.7, y, w: 4.85, h: 0.9, fontSize: 15, color: C.accent6, valign: "middle" });
  });

  // ================= 6. Modelo lógico (Gomez)
  s = contenido("Modelo entidad-relación: 27 tablas", "Diseño", "Gomez");
  imagenAjustada(s, MERMAID("figura-06.png"), 9272, 5830, 0.6, 1.4, 7.6, 5.45, "Diagrama lógico");
  const mods = [
    ["M1 · Estructura académica · 7", "facultad, plan de estudios, curso, plan_curso, prerrequisito, ciclo y turno"],
    ["M2 · Docentes, secciones y aulas · 6", "docente, aula, sección, horario, ampliaciones y demanda insatisfecha"],
    ["M3 · Estudiantes y matrícula · 3", "estudiante, reserva de vacante y matrícula"],
    ["M4 · Evaluación, asistencia y riesgo · 8", "evaluación, calificación, sesión de clase, asistencia, indicador y alerta de riesgo, asignación y sesión de tutoría"],
    ["Transversal · 3", "usuario, parámetros del sistema y auditoría"]];
  let ym = 1.4;
  mods.forEach(([t, d], i) => {
    const h = i === 3 ? 1.3 : 1.0;
    caja(s, 8.45, ym, 4.25, h, i === 4 ? HEX.lt2 : (i % 2 ? SUAVE : HEX.lt2), "Módulo " + (i + 1));
    txt(s, t, { x: 8.6, y: ym + 0.07, w: 4.0, h: 0.35, fontSize: 14, bold: true, color: C.accent1 });
    txt(s, d, { x: 8.6, y: ym + 0.42, w: 4.0, h: h - 0.47, fontSize: 14 });
    ym += h + 0.08;
  });

  // ================= 7. Decisiones del modelo (Gomez)
  s = contenido("Dos decisiones clave del modelo", "Diseño", "Gomez");
  const decisiones = [
    [fa.FaClock, "1. Separar la reserva de la matrícula", [
      ["Reserva:", "temporal; vence a los 15 minutos"],
      ["Matrícula:", "el registro definitivo"],
      ["Por qué:", "el sistema retiene la vacante mientras valida prerrequisitos, créditos y cruces"]],
      "reserva_vacante → validar reglas → matricula"],
    [fa.FaClipboardList, "2. Guardar la demanda insatisfecha", [
      ["Qué:", "cada vez que un estudiante no encuentra vacante, queda registrado"],
      ["Para qué:", "la gestión sabe dónde abrir secciones nuevas"],
      ["Lo usan:", "C-04 (demanda por sección) y C-23 (secciones críticas)"]],
      "intento → demanda_insatisfecha → sección nueva"]];
  for (let i = 0; i < 2; i++) {
    const [Ic, t, items, flujo] = decisiones[i];
    const x = 0.6 + i * 6.15;
    caja(s, x, 1.45, 5.9, 5.4, i ? SUAVE : HEX.lt2, "Decisión " + (i + 1));
    await circuloIcono(s, Ic, x + 0.3, 1.65, 0.9, HEX.accent1, HEX.lt1, "Icono decisión " + (i + 1));
    txt(s, t, { x: x + 1.4, y: 1.65, w: 4.3, h: 0.9, fontSize: 21, bold: true, color: C.text2, fontFace: THEME.headFontFace, valign: "middle" });
    txt(s, vinetas(items), { x: x + 0.35, y: 2.85, w: 5.2, h: 2.6, fontSize: 16, paraSpaceAfter: 10 });
    codigo(s, flujo, x + 0.3, 5.75, 5.3, 0.75, "Flujo decisión " + (i + 1), 13);
  }

  // ================= 8. SGBD (Gomez)
  pres.addSection({ title: "Implementación" });
  s = contenido("Dos motores, cada uno para lo que hace mejor", "Implementación", "Gomez");
  const sgbd = [
    [fa.FaDatabase, "SQL Server 2025 Express", "Fuente de verdad: matrícula, notas y asistencia",
      "Necesitamos transacciones para que dos estudiantes no se queden con la misma vacante, y reglas que se cumplan dentro de la base", [
      "Transacciones para reservar la última vacante sin conflictos",
      "Restricciones, procedimientos y disparadores",
      "Planes de ejecución para medir mejoras"]],
    [fa.FaLeaf, "MongoDB 9.0", "Panel del tutor: una sola lectura",
      "El tutor necesita ver juntos riesgo, alertas, últimas notas y asistencia; en SQL Server eso exige unir unas 8 tablas", [
      "Proyección de los datos de SQL Server",
      "Validación con $jsonSchema en modo estricto",
      "Consultas de agregación MQL"]]];
  for (let i = 0; i < 2; i++) {
    const [Ic, t, sub, porque, items] = sgbd[i];
    const x = 0.6 + i * 6.15;
    caja(s, x, 1.45, 5.9, 4.6, i === 0 ? HEX.lt2 : SUAVE, "Motor " + t);
    await circuloIcono(s, Ic, x + 0.3, 1.65, 0.95, i === 0 ? HEX.dk2 : HEX.accent1, HEX.lt1, "Icono " + t);
    txt(s, t, { x: x + 1.45, y: 1.68, w: 4.3, h: 0.45, fontSize: 21, bold: true, color: C.text2, fontFace: THEME.headFontFace });
    txt(s, sub, { x: x + 1.45, y: 2.15, w: 4.3, h: 0.45, fontSize: 15, bold: true, color: C.accent1 });
    txt(s, [{ text: "Por qué: ", options: { bold: true } }, { text: porque }], { x: x + 0.35, y: 2.8, w: 5.25, h: 1.0, fontSize: 15, italic: true, color: C.accent6 });
    txt(s, vinetas(items), { x: x + 0.35, y: 3.95, w: 5.25, h: 1.9, fontSize: 16, paraSpaceAfter: 8 });
  }
  caja(s, 0.6, 6.2, 12.1, 0.65, HEX.dk2, "Mensaje motores");
  txt(s, "MongoDB no reemplaza a SQL Server: recibe una proyección de sus datos.",
    { x: 0.8, y: 6.2, w: 11.7, h: 0.65, fontSize: 17, bold: true, color: C.background1, align: "center", valign: "middle" });

  // ================= 9. ER físico (Gomez)
  s = contenido("Modelo físico en SQL Server", "Implementación", "Gomez");
  imagenAjustada(s, R("diagramas/erd-editor/png/completo.png"), 3499, 1686, 0.6, 1.4, 9.0, 4.35, "Diagrama físico completo");
  [["27", "claves primarias"], ["42", "claves foráneas (4 compuestas)"], ["20", "restricciones UNIQUE"], ["32", "restricciones CHECK"]].forEach(([n, t], i) => {
    const y = 1.4 + i * 1.1;
    caja(s, 9.85, y, 2.85, 0.98, i % 2 ? SUAVE : HEX.lt2, "Cifra " + t);
    txt(s, n, { x: 9.95, y, w: 0.95, h: 0.98, fontSize: 30, bold: true, color: C.accent1, fontFace: THEME.headFontFace, valign: "middle" });
    txt(s, t, { x: 10.9, y, w: 1.75, h: 0.98, fontSize: 14, valign: "middle" });
  });
  caja(s, 0.6, 5.95, 12.1, 0.9, ROJO_SUAVE, "Corrección de la entrega parcial");
  txt(s, [
    { text: "Corregido tras la entrega parcial: ", options: { bold: true, color: HEX.accent4 } },
    { text: "calificación y asistencia tienen FK compuestas (matricula_id, seccion_id); la base no acepta una nota ni una asistencia de otra sección. " },
    { text: "El diagrama se genera desde 01_ddl.sql con ERD Editor: diagrama y base no pueden diferir.", options: { italic: true } }
  ], { x: 0.8, y: 5.95, w: 11.7, h: 0.9, fontSize: 15, valign: "middle" });

  // ================= 10. MongoDB (Paucar)
  s = contenido("Colecciones y patrones en MongoDB", "Implementación", "Paucar");
  imagenAjustada(s, R("docs/evidencias/mongodb_compass_colecciones.png"), 1920, 1020, 0.6, 1.4, 5.6, 3.6, "Evidencia MongoDB Compass");
  txt(s, "sesiones_tutoria y seguimiento_riesgo en MongoDB Compass", { x: 0.6, y: 5.05, w: 5.6, h: 0.3, fontSize: 11, italic: true, color: C.accent6, align: "center" });
  caja(s, 0.6, 5.45, 5.6, 1.4, HEX.dk2, "Validador y proyección");
  txt(s, vinetas([["Validador $jsonSchema", "en modo estricto en cada colección"], ["Datos reales:", "un script los proyecta desde SQL Server (no se inventan)"]], { color: HEX.accent2 }),
    { x: 0.8, y: 5.55, w: 5.25, h: 1.2, fontSize: 15, color: C.background1, valign: "middle", paraSpaceAfter: 6 });
  const patrones = [
    ["Embedded Document", "Las sesiones de tutoría van dentro del documento de la asignación tutor–estudiante: un documento, toda la historia"],
    ["Subset", "Solo las asistencias y notas recientes que el tutor necesita; el historial completo sigue en SQL Server"],
    ["Extended Reference", "Código y nombre del curso y la sección copiados junto a la referencia, para no tener que buscarlos"],
    ["Computed", "El indicador de riesgo llega ya calculado desde SQL Server; los totales se actualizan con $inc"]];
  patrones.forEach(([p, d], i) => {
    const y = 1.4 + i * 1.38;
    caja(s, 6.5, y, 6.2, 1.25, i % 2 ? SUAVE : HEX.lt2, "Patrón " + p);
    txt(s, p, { x: 6.7, y: y + 0.08, w: 5.8, h: 0.4, fontSize: 17, bold: true, color: C.accent1 });
    txt(s, d, { x: 6.7, y: y + 0.48, w: 5.8, h: 0.72, fontSize: 14 });
  });

  // ================= 11. Resultado MongoDB (Paucar)
  s = contenido("MongoDB en acción: panel del tutor y validador", "Implementación", "Paucar");
  etiqueta(s, "1 · PANEL DEL TUTOR DE SW609-A: UNA CONSULTA, UN DOCUMENTO POR ESTUDIANTE", 0.6, 1.4, 12.1, HEX.accent1);
  codigo(s, 'db.seguimiento_riesgo.find({ "seccion.seccion_id": 1 }, { estudiante: 1, indicador: 1, alertas: 1, historial_asistencia_reciente: 1 })',
    0.6, 1.8, 12.1, 0.55, "Consulta panel", 13);
  tabla(s, [
    ["Estudiante", "Nivel de riesgo", "Nota parcial", "Asistencia", "Alertas", "Asistencias recientes"],
    ["Andrea Poma Chávez", { text: "MEDIO", options: { bold: true, color: HEX.accent2 } }, "sin notas", "33,33 %", "0", "3"],
    ["Rodrigo Silva Paredes", { text: "ALTO", ...rechazo }, "10,38", "57,14 %", "1", "7"],
    ["Gabriela Rojas Ccencho", { text: "BAJO", ...ok }, "15,00", "100 %", "0", "6"],
    ["Lucía Mendoza Torres", { text: "BAJO", ...ok }, "17,25", "100 %", "0", "6"]],
    0.6, 2.5, [3.3, 1.9, 1.7, 1.6, 1.4, 2.2]);
  txt(s, "Sin ninguna unión: todo lo que el tutor necesita está en el documento.", { x: 0.6, y: 4.55, w: 12.1, h: 0.35, fontSize: 14, italic: true, color: C.accent6 });
  etiqueta(s, "2 · EL VALIDADOR $jsonSchema RECHAZA UN NIVEL DE RIESGO QUE NO EXISTE", 0.6, 5.0, 12.1, HEX.accent4);
  codigo(s, 'db.seguimiento_riesgo.updateOne({ matricula_id: 2 },\n  { $set: { "indicador.nivel_riesgo": "CRITICO" } })', 0.6, 5.4, 6.3, 1.45, "Actualización inválida", 13);
  caja(s, 7.1, 5.4, 5.6, 1.45, ROJO_SUAVE, "Resultado del validador");
  txt(s, [
    { text: "MongoServerError 121: Document failed validation", options: { bold: true, color: HEX.accent4, breakLine: true } },
    { text: "El nivel guardado de la matrícula 2 sigue en ALTO.", options: { breakLine: true } },
    { text: "En el informe: 4 rechazos documentados (V-01 a V-04).", options: { italic: true, color: HEX.accent6 } }
  ], { x: 7.3, y: 5.4, w: 5.25, h: 1.45, fontSize: 15, valign: "middle", paraSpaceAfter: 4 });

  // ================= 12. Ejecución y verificación (Muñoz)
  s = contenido("Todo se ejecutó y se verificó en ambos motores", "Implementación", "Muñoz");
  [["28", "consultas y procedimientos T-SQL (C-01 a C-28)"], ["6", "disparadores de control e histórico"], ["4", "planes de ejecución con índice propuesto"], ["12", "consultas MQL en MongoDB (Q-01 a Q-12)"]].forEach(([n, t], i) => {
    const y = 1.45 + i * 1.12;
    caja(s, 0.6, y, 4.1, 1.0, i % 2 ? SUAVE : HEX.lt2, "Cifra " + t);
    txt(s, n, { x: 0.75, y, w: 1.1, h: 1.0, fontSize: 36, bold: true, color: C.accent1, fontFace: THEME.headFontFace, valign: "middle" });
    txt(s, t, { x: 1.9, y, w: 2.7, h: 1.0, fontSize: 15, valign: "middle" });
  });
  txt(s, "ejecutar_todo.ps1 recrea la base desde cero, en orden:", { x: 5.0, y: 1.45, w: 7.7, h: 0.4, fontSize: 16, bold: true, color: C.text2 });
  const pasos = ["00 reset", "01 tablas", "02 datos", "03 objetos", "04 pruebas", "05 volumen", "06 planes", "07 concurrencia", "08 catálogo"];
  pasos.forEach((p, i) => {
    const x = 5.0 + (i % 5) * 1.56, y = 1.95 + Math.floor(i / 5) * 0.68;
    s.addShape(pres.shapes.CHEVRON, { x, y, w: 1.5, h: 0.58, fill: { color: i < 7 ? HEX.accent1 : HEX.accent4 }, line: { color: HEX.lt1 }, objectName: "Paso " + p });
    txt(s, p, { x: x + 0.2, y, w: 1.15, h: 0.58, fontSize: 10, bold: true, color: C.background1, align: "center", valign: "middle" });
  });
  caja(s, 5.0, 3.45, 7.7, 3.4, HEX.lt2, "Verificación");
  txt(s, vinetas([
    ["Volumen realista:", "90 048 matrículas, 240 071 asistencias y 20 013 intentos sin vacante para medir los planes"],
    ["Salida completa:", "cada script guarda su salida y su código de salida; todos terminan en 0"],
    ["Catálogo del sistema:", "08 lista los objetos realmente creados y el script de donde sale cada uno"],
    ["Inventario:", "367 objetos en Excel con tablas dinámicas; 0 nombres distintos del script"]]),
    { x: 5.2, y: 3.6, w: 7.3, h: 3.1, fontSize: 15, paraSpaceAfter: 10, valign: "middle" });

  // ================= 13. Planes de ejecución (Paucar)
  s = contenido("Los índices propuestos redujeron las lecturas", "Implementación", "Paucar");
  s.addChart(pres.charts.BAR, [
    { name: "Antes", labels: ["P-01 · C-04 (Eustaquio)", "P-02 · C-24 (Gomez)", "P-03 · C-13 (Muñoz)", "P-04 · C-17 (Paucar)"], values: [334, 12228, 849, 1280] },
    { name: "Con índice", labels: ["P-01 · C-04 (Eustaquio)", "P-02 · C-24 (Gomez)", "P-03 · C-13 (Muñoz)", "P-04 · C-17 (Paucar)"], values: [49, 1829, 50, 22] }
  ], {
    x: 0.6, y: 1.35, w: 7.4, h: 4.7, barDir: "bar", barGrouping: "clustered", barGapWidthPct: 60,
    chartColors: [HEX.accent5, HEX.accent1], showValue: true, dataLabelPosition: "outEnd", dataLabelFontSize: 12, dataLabelFormatCode: "#,##0",
    dataLabelFontFace: "+mn-lt", dataLabelColor: C.text1,
    catAxisLabelFontFace: "+mn-lt", catAxisLabelFontSize: 13, catAxisLabelColor: C.text1, catAxisOrientation: "maxMin",
    valAxisHidden: true, valGridLine: { style: "none" }, catGridLine: { style: "none" },
    showLegend: true, legendPos: "t", legendFontFace: "+mn-lt", legendFontSize: 13, legendColor: C.text1,
    showTitle: true, title: "Lecturas lógicas por consulta", titleFontFace: "+mn-lt", titleFontSize: 15, titleColor: C.text2
  });
  const mejoras = [
    ["−85 %", "P-01 · índice columnar", "Un índice de filas subía las lecturas de la tabla de 115 a 327: se descartó"],
    ["−85 %", "P-02 · dos índices", "De 12 228 a 1 829 lecturas"],
    ["−94 %", "P-03 · índice filtrado", "Solo guarda a quienes llevan el curso 2 o más veces"],
    ["−98 %", "P-04 · dos índices", "De 1 280 a 22 lecturas"]];
  mejoras.forEach(([n, t, d], i) => {
    const y = 1.4 + i * 1.18;
    caja(s, 8.3, y, 4.4, 1.08, i % 2 ? HEX.lt2 : SUAVE, "Mejora " + t);
    txt(s, n, { x: 8.45, y, w: 1.45, h: 1.08, fontSize: 24, bold: true, color: C.accent4, fontFace: THEME.headFontFace, valign: "middle" });
    txt(s, [{ text: t, options: { bold: true, breakLine: true } }, { text: d, options: { color: HEX.accent6 } }], { x: 9.9, y, w: 2.7, h: 1.08, fontSize: 13, valign: "middle" });
  });
  caja(s, 0.6, 6.2, 12.1, 0.65, HEX.dk2, "Método de medición");
  txt(s, "Cada integrante midió con SET STATISTICS IO antes y después del índice. Medimos lecturas lógicas, no tiempo: el tiempo varía entre ejecuciones; las lecturas, no.",
    { x: 0.8, y: 6.2, w: 11.7, h: 0.65, fontSize: 15, color: C.background1, valign: "middle", align: "center" });

  // ================= 14. Módulo 1 (Eustaquio)
  pres.addSection({ title: "Módulos" });
  moduloSlide("Módulo 1 · Estructura académica", "Eustaquio", "Objetos de Eustaquio",
    ["C-01 a C-05: malla, secciones abiertas, turnos, demanda, prerrequisitos", "C-21 cursos cuello de botella", "C-22 revisión de la malla con cursor", "T-01 prerrequisitos circulares", "P-01 índice columnar", "Q-01 a Q-03 en MongoDB"],
    null, [
      ["C-05 Prerrequisitos", "Lucía ya aprobó SW604 → puede llevar SW609. Nicolás no aprobó SW502 → el procedimiento le niega SW603 y le indica el curso pendiente"],
      ["C-04 Demanda insatisfecha", "SW604-A y SW609-A concentran los intentos sin vacante del ciclo 2026-2: la gestión sabe dónde abrir secciones"],
      ["C-21 Cuello de botella", "SW501 y SW502 se aprueban al 66,67 % y son requisito de SW604 y SW603: un desaprobado retrasa toda la cadena"],
      ["T-01 Protección", "El objeto que más protege la base: impide prerrequisitos circulares (prueba en la siguiente diapositiva)"]]);

  // ================= 15. Prueba T-01 (Eustaquio)
  s = contenido("Prueba de T-01: prerrequisitos circulares", "Módulos", "Eustaquio");
  etiqueta(s, "CADENA ACTUAL DE PRERREQUISITOS", 0.6, 1.4, 6, HEX.accent1);
  ["SW501", "SW604", "SW609"].forEach((c, i) => {
    const x = 0.6 + i * 2.2;
    caja(s, x, 1.85, 1.6, 0.75, HEX.accent1, "Curso " + c);
    txt(s, c, { x, y: 1.85, w: 1.6, h: 0.75, fontSize: 18, bold: true, color: C.background1, align: "center", valign: "middle" });
    if (i < 2) txt(s, "→", { x: x + 1.6, y: 1.85, w: 0.6, h: 0.75, fontSize: 26, bold: true, color: C.accent1, align: "center", valign: "middle" });
  });
  caja(s, 7.3, 1.85, 5.4, 0.75, ROJO_SUAVE, "Intento circular");
  txt(s, "Intento: que SW501 exija SW609 ✗", { x: 7.45, y: 1.85, w: 5.1, h: 0.75, fontSize: 17, bold: true, color: C.accent4, valign: "middle" });
  txt(s, "Si se guardara, ningún estudiante podría matricularse nunca en esos tres cursos.", { x: 0.6, y: 2.75, w: 12.1, h: 0.4, fontSize: 15, italic: true, color: C.accent6 });
  etiqueta(s, "PRUEBA (04_consultas_y_pruebas.sql, bloque T-01)", 0.6, 3.3, 6, HEX.accent1);
  codigo(s, "BEGIN TRY\n  INSERT INTO prerrequisito\n    (curso_id, curso_requisito_id)\n  VALUES (2, 1);  -- SW501 exigiría SW609\nEND TRY\nBEGIN CATCH\n  SELECT ERROR_NUMBER(), ERROR_MESSAGE();\nEND CATCH;",
    0.6, 3.7, 5.9, 3.15, "Código T-01", 13);
  etiqueta(s, "RESULTADO", 6.8, 3.3, 5.9, HEX.accent4);
  tabla(s, [["Error", "Mensaje"], [{ text: "50201", ...rechazo }, "RF-02: la relación forma un ciclo de prerrequisitos que vuelve al curso SW501."]], 6.8, 3.7, [1.0, 4.9]);
  tabla(s, [["Relaciones SW501 → SW609 guardadas"], [{ text: "0", ...ok }]], 6.8, 4.95, [5.9]);
  caja(s, 6.8, 5.85, 5.9, 1.0, HEX.lt2, "Interpretación T-01");
  txt(s, "El disparador recorre la cadena con una CTE recursiva, detecta que vuelve a SW501 y rechaza la fila.", { x: 7.0, y: 5.85, w: 5.5, h: 1.0, fontSize: 15, valign: "middle" });

  // ================= 16. Módulo 2 (Gomez)
  moduloSlide("Módulo 2 · Docentes, secciones y aulas", "Gomez", "Objetos de Gomez",
    ["C-06 a C-10: carga horaria, ampliaciones, créditos, ocupación de aulas, registrar ampliación", "C-23 secciones críticas", "C-24 carga docente con cursor", "T-02 aforo del aula", "T-03 bitácora de ampliaciones", "P-02 dos índices", "Q-04 a Q-06 en MongoDB"],
    "Cuando falta cupo, ¿se amplía la sección o se abre otra?", [
      ["C-10 Ampliación", "SW603-C pasa de 35 a 40 vacantes en una transacción; T-03 deja la ampliación en auditoría"],
      ["C-23 Secciones críticas", "SW604-A y SW609-A ya llenaron su aula de 40 y SW609-A ya fue ampliada: se recomienda abrir una sección nueva"],
      ["C-24 Carga docente", "Ningún docente tiene cruces ni supera su tope de horas; Pedro Salinas, libre, puede cubrir la sección nueva"],
      ["T-02 Límite físico", "No deja ofrecer más vacantes que asientos tiene el aula (prueba en la siguiente diapositiva)"]]);

  // ================= 17. Prueba T-02 (Gomez)
  s = contenido("Prueba de T-02: vacantes dentro del aforo", "Módulos", "Gomez");
  caja(s, 0.6, 1.45, 12.1, 0.75, HEX.lt2, "Situación T-02");
  txt(s, [{ text: "Situación: ", options: { bold: true, color: HEX.accent1 } }, { text: "la sección 1 (SW609-A) está en el aula FIIS-A101, con 40 asientos. Intentamos subirla a 60 vacantes." }],
    { x: 0.8, y: 1.45, w: 11.7, h: 0.75, fontSize: 16, valign: "middle" });
  etiqueta(s, "PRUEBA (04_consultas_y_pruebas.sql, bloque T-02)", 0.6, 2.4, 6, HEX.accent1);
  codigo(s, "BEGIN TRY\n  UPDATE seccion\n  SET vacantes_totales = 60\n  WHERE seccion_id = 1;\nEND TRY\nBEGIN CATCH\n  SELECT ERROR_NUMBER(), ERROR_MESSAGE();\nEND CATCH;",
    0.6, 2.8, 5.9, 3.0, "Código T-02", 13);
  etiqueta(s, "RESULTADO", 6.8, 2.4, 5.9, HEX.accent4);
  tabla(s, [["Error", "Mensaje"], [{ text: "50202", ...rechazo }, "RN-07: la sección 1 tendría 60 vacantes, pero el aula FIIS-A101 solo tiene aforo para 40."]], 6.8, 2.8, [1.0, 4.9]);
  tabla(s, [["Sección", "Vacantes totales", "Aula", "Aforo"], ["1", { text: "40 (sin cambio)", ...ok }, "FIIS-A101", "40"]], 6.8, 4.1, [1.1, 2.0, 1.6, 1.2]);
  caja(s, 6.8, 5.0, 5.9, 0.8, HEX.lt2, "Interpretación T-02");
  txt(s, "La sección conserva sus 40 vacantes.", { x: 7.0, y: 5.0, w: 5.5, h: 0.8, fontSize: 15, valign: "middle" });
  caja(s, 0.6, 6.0, 12.1, 0.85, HEX.dk2, "Mensaje T-02");
  txt(s, "Esta regla evita que una ampliación prometa cupos que físicamente no existen.", { x: 0.8, y: 6.0, w: 11.7, h: 0.85, fontSize: 18, bold: true, color: C.background1, align: "center", valign: "middle" });

  // ================= 18. Módulo 3 (Muñoz)
  s = contenido("Módulo 3 · Estudiantes y matrícula", "Módulos", "Muñoz");
  caja(s, 0.6, 1.45, 3.5, 0.6, HEX.dk2, "Encabezado objetos");
  txt(s, "Objetos de Muñoz", { x: 0.75, y: 1.45, w: 3.2, h: 0.6, fontSize: 16, bold: true, color: C.background1, valign: "middle" });
  caja(s, 0.6, 2.15, 3.5, 4.7, HEX.lt2, "Objetos del módulo");
  txt(s, vinetas(["C-11 a C-15: historial, reservas, repitencia, confirmar matrícula, promedio", "sp_reservar_vacante", "C-25 repitentes sin tutor", "C-26 liberar reservas vencidas (cursor)", "T-04 bitácora de matrículas", "P-03 índice filtrado", "Q-07 a Q-09 en MongoDB"]),
    { x: 0.8, y: 2.3, w: 3.15, h: 4.45, fontSize: 14, paraSpaceAfter: 6 });
  txt(s, "La matrícula, en dos pasos", { x: 4.4, y: 1.45, w: 8.3, h: 0.45, fontSize: 19, bold: true, color: C.text2, fontFace: THEME.headFontFace });
  [["1. sp_reservar_vacante", "Descuenta la vacante con una sola sentencia condicional: solo actualiza si todavía queda cupo"],
   ["2. sp_confirmar_matricula (C-14)", "Abre la transacción, bloquea la reserva (UPDLOCK, HOLDLOCK) y valida vigencia, prerrequisitos, créditos y cruces. Si algo falla, revierte todo"]].forEach(([t, d], i) => {
    const x = 4.4 + i * 4.25;
    caja(s, x, 2.0, 4.05, 2.3, i ? HEX.lt2 : SUAVE, "Paso " + t);
    txt(s, t, { x: x + 0.2, y: 2.1, w: 3.65, h: 0.5, fontSize: 16, bold: true, color: C.accent1 });
    txt(s, d, { x: x + 0.2, y: 2.6, w: 3.65, h: 1.6, fontSize: 15 });
  });
  txt(s, "→", { x: 8.2, y: 2.8, w: 0.6, h: 0.6, fontSize: 30, bold: true, color: C.accent4, align: "center", valign: "middle" });
  [["C-11 Historial", "Rodrigo aprobó SW604, desaprobó SW609 en 2026-1 y hoy lo lleva por segunda vez"],
   ["C-26 Reservas vencidas", "Un cursor libera 5 reservas vencidas, devuelve sus vacantes y registra 4 intentos como demanda insatisfecha"]].forEach(([t, d], i) => {
    const y = 4.5 + i * 1.2;
    caja(s, 4.4, y, 8.3, 1.05, i % 2 ? SUAVE : HEX.lt2, "Resultado " + t);
    txt(s, t, { x: 4.6, y, w: 2.3, h: 1.05, fontSize: 16, bold: true, color: C.accent1, valign: "middle", fontFace: THEME.headFontFace });
    txt(s, d, { x: 6.9, y, w: 5.6, h: 1.05, fontSize: 15, valign: "middle" });
  });

  // ================= 19. Prueba C-14 (Muñoz)
  s = contenido("Prueba de C-14: cada regla rechaza y revierte", "Módulos", "Muñoz");
  txt(s, "Resultados de 04_consultas_y_pruebas.sql (bloque C-14), ejecutado sobre la base de prueba:", { x: 0.6, y: 1.4, w: 12.1, h: 0.4, fontSize: 15, italic: true, color: C.accent6 });
  tabla(s, [
    ["Caso", "Resultado", "Mensaje del procedimiento"],
    ["Diego confirma su reserva de SW502-A", { text: "1 · aceptada", ...ok }, "Matrícula confirmada (vez n.° 1 en el curso)."],
    ["Nicolás confirma SW603-C sin haber aprobado SW502", { text: "0 · rechazada", ...rechazo }, "Prerrequisito(s) pendiente(s): SW502."],
    ["Ximena confirma después de que su reserva venció", { text: "0 · rechazada", ...rechazo }, "La reserva venció: la vacante será liberada (RN-09)."],
    ["Diego confirma por segunda vez la misma reserva", { text: "0 · rechazada", ...rechazo }, "La reserva no está activa (ya fue confirmada, vencida o cancelada)."]],
    0.6, 1.9, [4.4, 1.9, 5.8], { fontSize: 15 });
  caja(s, 0.6, 4.45, 5.9, 2.4, HEX.lt2, "Estado tras el rechazo");
  txt(s, [
    { text: "Ximena tras el rechazo", options: { bold: true, color: HEX.accent1, breakLine: true } },
    { text: "Reserva: ACTIVA · matrículas creadas: 0", options: { bold: true, breakLine: true } },
    { text: "La vacante no se pierde: la libera C-26." }
  ], { x: 0.8, y: 4.55, w: 5.5, h: 2.2, fontSize: 17, valign: "middle", paraSpaceAfter: 6 });
  caja(s, 6.8, 4.45, 5.9, 2.4, HEX.dk2, "Interpretación C-14");
  txt(s, "La transacción se abre antes de leer la reserva y la lee bloqueada. Cada regla incumplida lanza un error controlado (THROW) y todo se revierte: no quedan matrículas a medias.",
    { x: 7.0, y: 4.55, w: 5.5, h: 2.2, fontSize: 17, color: C.background1, valign: "middle" });

  // ================= 20. Concurrencia (Muñoz)
  s = contenido("Prueba de concurrencia: dos sesiones a la vez", "Módulos", "Muñoz");
  txt(s, "07_concurrencia.ps1 lanza dos sesiones sqlcmd reales en paralelo. La sesión A toma la fila y la retiene 5 s; la B empieza 1 s después con lo mismo.",
    { x: 0.6, y: 1.35, w: 12.1, h: 0.55, fontSize: 15, italic: true, color: C.accent6 });
  const escenarios = [
    ["Escenario 1 · Las dos confirman la misma reserva", 5.54, 1.0, 5.54,
      "A: Matrícula confirmada", "B: «La reserva no está activa»", "Estado final: reserva CONFIRMADA · 1 matrícula"],
    ["Escenario 2 · Las dos piden la última vacante", 5.07, 1.0, 5.08,
      "A: Vacante reservada", "B: «No quedan vacantes»: registrada como demanda", "Estado final: 0 vacantes · 1 reserva · 1 demanda insatisfecha"]];
  const X0 = 2.2, ESC = 1.05; // pulgadas por segundo
  escenarios.forEach(([t, finA, iniB, finB, resA, resB, final], i) => {
    const y = 1.95 + i * 2.25;
    caja(s, 0.6, y, 12.1, 2.1, i ? SUAVE : HEX.lt2, "Escenario " + (i + 1));
    txt(s, t, { x: 0.8, y: y + 0.05, w: 11.7, h: 0.4, fontSize: 17, bold: true, color: C.text2, fontFace: THEME.headFontFace });
    // escala de tiempo
    for (let seg = 0; seg <= 6; seg++) txt(s, seg + " s", { x: X0 + seg * ESC - 0.25, y: y + 0.45, w: 0.5, h: 0.25, fontSize: 10, color: C.accent6, align: "center" });
    // sesión A
    txt(s, "Sesión A", { x: 0.8, y: y + 0.7, w: 1.3, h: 0.45, fontSize: 14, bold: true, valign: "middle" });
    s.addShape(pres.shapes.RECTANGLE, { x: X0, y: y + 0.75, w: finA * ESC, h: 0.38, fill: { color: HEX.accent1 }, line: { color: HEX.accent1 }, objectName: "Barra A " + (i + 1) });
    txt(s, "retiene la fila y confirma", { x: X0 + 0.1, y: y + 0.75, w: finA * ESC - 0.2, h: 0.38, fontSize: 12, color: C.background1, valign: "middle" });
    txt(s, "✓ " + resA, { x: X0 + 6.25 * ESC, y: y + 0.7, w: 3.85, h: 0.45, fontSize: 13, bold: true, color: C.accent1, valign: "middle" });
    // sesión B
    txt(s, "Sesión B", { x: 0.8, y: y + 1.15, w: 1.3, h: 0.45, fontSize: 14, bold: true, valign: "middle" });
    s.addShape(pres.shapes.RECTANGLE, { x: X0 + iniB * ESC, y: y + 1.2, w: (finB - iniB) * ESC, h: 0.38, fill: { color: HEX.accent2 }, line: { color: HEX.accent2 }, objectName: "Barra B " + (i + 1) });
    txt(s, "espera bloqueada " + (finB - iniB).toFixed(1).replace(".", ",") + " s", { x: X0 + iniB * ESC + 0.1, y: y + 1.2, w: (finB - iniB) * ESC - 0.2, h: 0.38, fontSize: 12, bold: true, color: C.text1, valign: "middle" });
    txt(s, "✗ " + resB, { x: X0 + 6.25 * ESC, y: y + 1.15, w: 3.85, h: 0.45, fontSize: 13, bold: true, color: C.accent4, valign: "middle" });
    txt(s, final, { x: 0.8, y: y + 1.65, w: 11.7, h: 0.4, fontSize: 15, bold: true, color: C.accent6 });
  });
  caja(s, 0.6, 6.45, 12.1, 0.5, HEX.dk2, "Mensaje concurrencia");
  txt(s, "Sin matrículas duplicadas ni vacantes negativas: el bloqueo hace que B lea el estado ya actualizado.",
    { x: 0.8, y: 6.45, w: 11.7, h: 0.5, fontSize: 16, bold: true, color: C.background1, align: "center", valign: "middle" });

  // ================= 21. Módulo 4 (Paucar)
  moduloSlide("Módulo 4 · Evaluación, asistencia y riesgo", "Paucar", "Objetos de Paucar",
    ["C-16 a C-20: panel de riesgo, asistencia, notas, alertas, tutorías", "V-01 vw_indicador_calculado", "T-05 y T-06 recálculo del riesgo", "C-27 secciones con riesgo", "C-28 alertas con cursor", "P-04 dos índices", "Q-10 a Q-12 en MongoDB"],
    "Resuelve P5: que el riesgo se vea a tiempo", [
      ["V-01 Indicador", "La vista combina la nota ponderada y la asistencia con los umbrales del sistema"],
      ["T-05 y T-06 Recálculo", "Camila tenía 10,07 (riesgo MEDIO). Al registrar un 16 en el final pasa a 11,85 y a riesgo BAJO, en la misma transacción y sin recálculo manual"],
      ["C-27 Prioridad", "La mitad de los estudiantes medidos está en riesgo; SW604-A, con 66,67 %, es la sección prioritaria"],
      ["C-28 Alertas", "Crea 3 alertas nuevas sin duplicar las existentes; si el estudiante no tiene tutor, avisa a su docente"]]);

  // ================= 22. Prueba FK compuestas y panel (Paucar)
  s = contenido("Prueba: FK compuestas y panel de riesgo", "Módulos", "Paucar");
  caja(s, 0.6, 1.4, 12.1, 0.7, HEX.lt2, "Situación FK");
  txt(s, [{ text: "Situación: ", options: { bold: true, color: HEX.accent1 } }, { text: "Camila (matrícula 38) está en SW604-A; la evaluación 1 y la sesión de clase 1 son de SW609-A. Intentamos ponerle una nota y una asistencia de SW609." }],
    { x: 0.8, y: 1.4, w: 11.7, h: 0.7, fontSize: 15, valign: "middle" });
  etiqueta(s, "RESULTADO (bloque FK-SECCION de 04)", 0.6, 2.25, 6, HEX.accent4);
  tabla(s, [
    ["Caso", "Resultado", "Restricción que lo impide"],
    ["Nota de otra sección", { text: "RECHAZADA", ...rechazo }, "FK_calificacion_matricula"],
    ["Asistencia de otra sección", { text: "RECHAZADA", ...rechazo }, "FK_asistencia_sesion_clase"]],
    0.6, 2.65, [2.4, 1.4, 2.4], { fontSize: 14 });
  tabla(s, [["Filas inconsistentes en toda la base", "Cantidad"], ["Calificaciones", { text: "0", ...ok }], ["Asistencias", { text: "0", ...ok }]], 0.6, 4.25, [4.4, 1.8]);
  caja(s, 0.6, 5.75, 6.2, 1.1, HEX.dk2, "Interpretación FK");
  txt(s, "Lo impide el propio motor, no la aplicación: la FK compuesta exige que matrícula y evaluación sean de la misma sección.",
    { x: 0.8, y: 5.75, w: 5.8, h: 1.1, fontSize: 15, color: C.background1, valign: "middle" });
  etiqueta(s, "PANEL DE RIESGO DE SW609-A (SQL SERVER)", 7.1, 2.25, 5.6, HEX.accent1);
  tabla(s, [
    ["Estudiante", "Nota", "Asist.", "Riesgo"],
    ["Rodrigo Silva", "10,38", "50 %", { text: "ALTO", ...rechazo }],
    ["Andrea Poma", "—", "33 %", { text: "MEDIO", options: { bold: true, color: HEX.accent2 } }],
    ["Lucía Mendoza", "17,25", "100 %", { text: "BAJO", ...ok }],
    ["Gabriela Rojas", "15,00", "100 %", { text: "BAJO", ...ok }]],
    7.1, 2.65, [2.2, 1.0, 1.1, 1.3]);
  caja(s, 7.1, 5.0, 5.6, 1.85, HEX.lt2, "Lectura del panel");
  txt(s, vinetas([["Rodrigo:", "nota y asistencia bajo el umbral → riesgo ALTO, con alerta"], ["Andrea:", "aún sin notas, pero ya falta: el tutor recibe el dato a tiempo"]]),
    { x: 7.3, y: 5.1, w: 5.25, h: 1.65, fontSize: 15, valign: "middle", paraSpaceAfter: 6 });

  // ================= 23. Conclusiones (Muñoz)
  pres.addSection({ title: "Cierre" });
  s = contenido("Cada problema tiene respuesta en la base de datos", "Cierre", "Muñoz");
  const sol = [
    ["P1 y P2", "Reserva y confirmación en transacciones con bloqueo: con dos sesiones simultáneas, nadie obtiene la última vacante dos veces ni pierde una vacante que ya confirmó"],
    ["P3", "Las reservas vencen a los 15 minutos; C-26 las libera con un cursor y registra la demanda; T-03 deja en auditoría cada ampliación"],
    ["P4", "Prerrequisitos, créditos, tope por turno y cruces se validan antes de confirmar, no después"],
    ["P5", "T-05 y T-06 recalculan el riesgo con cada nota y asistencia, C-28 alerta al tutor y MongoDB le entrega el panel en una sola lectura"]];
  sol.forEach(([p, d], i) => {
    const y = 1.45 + i * 1.15;
    caja(s, 0.6, y, 12.1, 1.02, i % 2 ? SUAVE : HEX.lt2, "Respuesta " + p);
    s.addShape(pres.shapes.OVAL, { x: 0.75, y: y + 0.08, w: 0.86, h: 0.86, fill: { color: C.accent1 }, line: { color: C.accent1 }, objectName: "Marca " + p });
    txt(s, p, { x: 0.75, y: y + 0.08, w: 0.86, h: 0.86, fontSize: 14, bold: true, color: C.background1, align: "center", valign: "middle" });
    txt(s, d, { x: 1.85, y, w: 10.7, h: 1.02, fontSize: 16, valign: "middle" });
  });
  caja(s, 0.6, 6.15, 12.1, 0.7, HEX.dk2, "Mensaje final");
  txt(s, "SQL Server es la fuente de verdad; MongoDB recibe una proyección para el panel del tutor.",
    { x: 0.8, y: 6.15, w: 11.7, h: 0.7, fontSize: 17, bold: true, color: C.background1, align: "center", valign: "middle" });

  // ================= 24. Recomendaciones (Paucar)
  s = contenido("Recomendaciones antes de llevarlo a producción", "Cierre", "Paucar");
  const rec = [
    [fa.FaTachometerAlt, "1. Pruebas de carga", "Simular cientos de matrículas simultáneas: nuestra prueba de concurrencia demuestra la lógica, no la escala"],
    [fa.FaSyncAlt, "2. Sincronización automática", "De SQL Server a MongoDB con un proceso programado o captura de cambios; hoy la proyección se ejecuta con un script"],
    [fa.FaUserShield, "3. Seguridad por rol", "Inicios de sesión y permisos por perfil, y conexiones cifradas"],
    [fa.FaBrain, "4. Modelos predictivos", "Usar el historial de notas y asistencia para anticipar el riesgo, no solo detectarlo"]];
  for (let i = 0; i < 4; i++) {
    const [Ic, t, d] = rec[i];
    const x = 0.6 + (i % 2) * 6.15, y = 1.5 + Math.floor(i / 2) * 2.7;
    caja(s, x, y, 5.9, 2.45, HEX.lt2, "Recomendación " + t);
    await circuloIcono(s, Ic, x + 0.3, y + 0.35, 1.0, HEX.accent1, HEX.lt1, "Icono " + t);
    txt(s, t, { x: x + 1.55, y: y + 0.35, w: 4.15, h: 0.5, fontSize: 20, bold: true, color: C.text2, fontFace: THEME.headFontFace });
    txt(s, d, { x: x + 1.55, y: y + 0.9, w: 4.15, h: 1.4, fontSize: 16 });
  }

  // ================= 25. Cierre (Eustaquio)
  s = conNotas(pres.addSlide({ masterName: "PORTADA", sectionTitle: "Cierre" }));
  pie(s, "Eustaquio", true);
  s.addText("Gracias", { placeholder: "title" });
  s.addText("RutaAcadémica lleva las reglas de la matrícula a la base de datos: la vacante que se confirma no se pierde y el riesgo se ve a tiempo.", { placeholder: "body" });
  txt(s, [
    { text: "¿Preguntas?", options: { bold: true, color: HEX.accent2, breakLine: true } },
    { text: "Scripts, salidas y evidencias en el repositorio del equipo", options: { breakLine: true } },
    { text: "Eustaquio Avila · Gomez Felix · Muñoz Bolaños · Paucar Ventura" }
  ], { x: 0.8, y: 5.2, w: 9.6, h: 1.6, fontSize: 17, color: C.background1, paraSpaceAfter: 6 });
  await circuloIcono(s, fa.FaRoute, 10.9, 5.2, 1.5, HEX.accent1, HEX.lt1, "Icono de ruta");

  await pres.writeFile({ fileName: SALIDA });
  await applyTheme(SALIDA, THEME);
  console.log("ok", SALIDA, numero, "diapositivas");
})().catch(e => { console.error(e); process.exit(1); });
