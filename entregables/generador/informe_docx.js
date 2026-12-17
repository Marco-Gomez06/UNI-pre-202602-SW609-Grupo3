// Genera el informe del TF1 en Word (APA 7) a partir de los .md del repositorio, en el orden del README.
// Uso: node informe_docx.js <raiz del repo> <salida.docx>
const fs = require("fs");
const path = require("path");
const { marked } = require("marked");
const d = require("docx");
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType, Table, TableRow, TableCell,
  WidthType, BorderStyle, ShadingType, ImageRun, ExternalHyperlink, Header, PageNumber,
  LevelFormat, TableOfContents, PageBreak, HighlightColor, VerticalAlign, TableLayoutType
} = d;

const RAIZ = process.argv[2];
const SALIDA = process.argv[3];
const MERMAID = path.join(__dirname, "mermaid");

const FUENTE = "Times New Roman";
const MONO = "Consolas";
const ANCHO_TEXTO = 9360;           // 6.5" en DXA (carta, márgenes de 1")
const ANCHO_IMG_PX = 624;           // 6.5" a 96 ppp
const ALTO_IMG_PX = 760;
const SANGRIA = 720;                // 0.5"

// ---------------------------------------------------------------- utilidades
const desescapar = s => s
  .replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"')
  .replace(/&#39;/g, "'").replace(/&nbsp;/g, " ").replace(/&amp;/g, "&");

function tamPng(archivo) {
  const b = fs.readFileSync(archivo);
  return { w: b.readUInt32BE(16), h: b.readUInt32BE(20), datos: b };
}

let numListas = 0;                   // cada lista numerada reinicia en 1

// Convierte tokens inline de marked en TextRun / ExternalHyperlink
function runs(tokens, fmt = {}) {
  const out = [];
  for (const t of tokens || []) {
    switch (t.type) {
      case "strong": out.push(...runs(t.tokens, { ...fmt, bold: true })); break;
      case "em": out.push(...runs(t.tokens, { ...fmt, italics: true })); break;
      case "del": out.push(...runs(t.tokens, { ...fmt, strike: true })); break;
      case "codespan":
        out.push(new TextRun({ text: desescapar(t.text), font: MONO, size: (fmt.size || 24) - 2, ...sinSize(fmt) }));
        break;
      case "br": out.push(new TextRun({ break: 1 })); break;
      case "link": {
        const hijos = runs(t.tokens, fmt);
        if (/^https?:/.test(t.href)) {
          out.push(new ExternalHyperlink({ link: t.href, children: runs(t.tokens, { ...fmt, color: "0563C1", underline: {} }) }));
        } else out.push(...hijos);           // enlaces internos del repositorio: solo el texto
        break;
      }
      case "image": break;
      case "html": {
        const h = t.raw;
        if (/^<br\s*\/?>$/i.test(h)) out.push(new TextRun({ break: 1 }));
        else if (/^<(strong|b)>$/i.test(h)) fmt = { ...fmt, bold: true };
        else if (/^<\/(strong|b)>$/i.test(h)) fmt = { ...fmt, bold: false };
        else if (/^<em>$/i.test(h)) fmt = { ...fmt, italics: true };
        else if (/^<\/em>$/i.test(h)) fmt = { ...fmt, italics: false };
        else if (/^<code>$/i.test(h)) fmt = { ...fmt, codigo: true };
        else if (/^<\/code>$/i.test(h)) fmt = { ...fmt, codigo: false };
        break;
      }
      case "escape":
      case "text":
        if (t.tokens && t.tokens.length) out.push(...runs(t.tokens, fmt));
        else out.push(...texto(desescapar(t.text), fmt));
        break;
      default:
        if (t.text) out.push(...texto(desescapar(t.text), fmt));
    }
  }
  return out;
}
const sinSize = f => { const { size, codigo, cortarGuion, ...r } = f; return r; };

// Texto plano; resalta los marcadores [[PENDIENTE: …]] para encontrarlos fácilmente
function texto(s, fmt) {
  const out = [];
  if (fmt.cortarGuion) s = s.replace(/_/g, "_\u200B");     // permite cortar identificadores largos en la cabecera
  for (const parte of s.split(/(\[\[PENDIENTE[^\]]*\]\])/)) {
    if (!parte) continue;
    const base = fmt.codigo ? { font: MONO, size: (fmt.size || 24) - 2 } : {};
    out.push(new TextRun({
      text: parte, ...sinSize(fmt), ...base, ...(fmt.size && !fmt.codigo ? { size: fmt.size } : {}),
      ...(parte.startsWith("[[PENDIENTE") ? { highlight: HighlightColor.YELLOW } : {})
    }));
  }
  return out;
}

const inline = s => marked.Lexer.lexInline(s);

// ---------------------------------------------------------------- bloques
function parrafoTexto(tokens, opts = {}) {
  return new Paragraph({
    children: runs(tokens, opts.fmt),
    indent: opts.indent ?? { firstLine: SANGRIA },
    alignment: opts.alignment ?? AlignmentType.LEFT,
    spacing: opts.spacing ?? { after: 0, line: 240 },
    keepNext: opts.keepNext
  });
}

function imagen(archivo, ancho) {
  const { w, h, datos } = tamPng(archivo);
  let wd = Math.min(ancho || ANCHO_IMG_PX, w / 2 > 200 ? w / 2 : w);
  let hd = wd * h / w;
  if (hd > ALTO_IMG_PX) { wd = wd * ALTO_IMG_PX / hd; hd = ALTO_IMG_PX; }
  return new Paragraph({
    alignment: AlignmentType.CENTER, keepNext: true, spacing: { before: 240, after: 120 },
    children: [new ImageRun({ type: "png", data: datos, transformation: { width: Math.round(wd), height: Math.round(hd) } })]
  });
}

function pieFigura(html) {
  const m = html.match(/<em>([\s\S]*?)<\/em>/);
  const t = desescapar(m[1].trim());
  const n = t.match(/^(Figura \d+\.)\s*(.*)$/);
  return new Paragraph({
    alignment: AlignmentType.CENTER, spacing: { before: 0, after: 240 },
    children: n ? [new TextRun({ text: n[1] + " ", bold: true, font: FUENTE }), new TextRun({ text: n[2], italics: true })]
                : [new TextRun({ text: t, italics: true })]
  });
}

function codigo(texto) {
  const lineas = texto.replace(/\t/g, "    ").split("\n");
  return lineas.map((l, i) => new Paragraph({
    children: [new TextRun({ text: l || " ", font: MONO, size: 16 })],
    shading: { type: ShadingType.CLEAR, fill: "F2F2F2", color: "auto" },
    spacing: { before: i === 0 ? 120 : 0, after: i === lineas.length - 1 ? 120 : 0, line: 240 },
    indent: { left: 120, right: 120 }
  }));
}

const borde = { style: BorderStyle.SINGLE, size: 4, color: "808080" };
const bordes = { top: borde, bottom: borde, left: borde, right: borde };

function anchos(filas) {
  // Cada columna recibe al menos el ancho de su palabra más larga en la cabecera; el resto se reparte según el contenido
  const n = filas[0].length;
  const dxaCar = n >= 7 ? 92 : n >= 5 ? 104 : 112;
  // palabra más larga de cada columna (las cabeceras pueden cortarse en "_"), con tope de 14 caracteres
  const palabra = s => Math.max(...s.replace(/[*`]/g, "").split(/[\s_]+/).map(p => p.length));
  const minimo = filas[0].map((_, i) => Math.max(500, Math.min(14, Math.max(...filas.map(f => palabra(f[i] || "")))) * dxaCar + 180));
  const largo = Array(n).fill(4);
  for (const f of filas) f.forEach((c, i) => { largo[i] = Math.max(largo[i], Math.min(60, c.length)); });
  let w = minimo.slice();
  let resto = ANCHO_TEXTO - w.reduce((x, y) => x + y, 0);
  if (resto < 0) w = w.map(x => Math.round(x * ANCHO_TEXTO / (ANCHO_TEXTO - resto)));
  else {
    const extra = largo.map((l, i) => Math.max(0, l * dxaCar - minimo[i]));
    const tot = extra.reduce((x, y) => x + y, 0) || 1;
    w = w.map((x, i) => x + Math.round(resto * extra[i] / tot));
  }
  w[n - 1] += ANCHO_TEXTO - w.reduce((x, y) => x + y, 0);
  return w;
}

function celda(tokens, ancho, cabecera, alinear, tam = 20) {
  const partes = [];
  let actual = [];
  for (const t of tokens) {                 // <br> dentro de una celda: nueva línea
    if (t.type === "html" && /^<br/i.test(t.raw)) { partes.push(actual); actual = []; } else actual.push(t);
  }
  partes.push(actual);
  return new TableCell({
    width: { size: ancho, type: WidthType.DXA }, borders: bordes,
    shading: cabecera ? { type: ShadingType.CLEAR, fill: "D9E2F3", color: "auto" } : undefined,
    margins: { top: 40, bottom: 40, left: 80, right: 80 },
    children: partes.map(p => new Paragraph({
      children: runs(p, { size: tam, bold: cabecera || undefined, cortarGuion: cabecera || undefined }),
      alignment: alinear === "center" ? AlignmentType.CENTER : alinear === "right" ? AlignmentType.RIGHT : AlignmentType.LEFT,
      spacing: { after: 0, line: 240 }
    }))
  });
}

function tabla(t) {
  const filasTexto = [t.header.map(c => c.text), ...t.rows.map(r => r.map(c => c.text))];
  const w = anchos(filasTexto);
  const n = t.header.length;
  const tam = n >= 7 ? 15 : n >= 5 ? 18 : 20;           // tablas anchas de resultados: letra menor
  const filas = [
    new TableRow({ tableHeader: true, children: t.header.map((c, i) => celda(c.tokens, w[i], true, t.align[i], tam)) }),
    ...t.rows.map(r => new TableRow({ children: r.map((c, i) => celda(c.tokens, w[i], false, t.align[i], tam)) }))
  ];
  return [new Table({ width: { size: ANCHO_TEXTO, type: WidthType.DXA }, columnWidths: w, rows: filas, layout: TableLayoutType.FIXED }),
          new Paragraph({ spacing: { after: 120 }, children: [] })];
}

function lista(t, nivel = 0, ref) {
  const out = [];
  let refLista = ref;
  if (t.ordered) { refLista = { reference: "numeros", instance: ++numListas }; }
  for (const item of t.items) {
    let primero = true;
    for (const sub of item.tokens) {
      if (sub.type === "list") { out.push(...lista(sub, nivel + 1)); continue; }
      if (sub.type === "text" || sub.type === "paragraph") {
        const num = t.ordered ? { reference: "numeros", level: nivel, instance: refLista.instance } : { reference: "vinetas", level: nivel };
        out.push(new Paragraph({
          children: runs(sub.tokens || inline(sub.text)),
          numbering: primero ? num : undefined,
          indent: primero ? undefined : { left: 720 * (nivel + 1) },
          spacing: { after: 60, line: 240 }
        }));
        primero = false;
      } else if (sub.type === "code") out.push(...codigo(sub.text));
      else if (sub.type === "table") out.push(...tabla(sub));
    }
  }
  return out;
}

const NIVELES = [HeadingLevel.HEADING_1, HeadingLevel.HEADING_2, HeadingLevel.HEADING_3,
  HeadingLevel.HEADING_4, HeadingLevel.HEADING_5, HeadingLevel.HEADING_6];

function titulo(textoTitulo, nivel, saltoPagina) {
  const limpio = desescapar(textoTitulo.replace(/`/g, "").replace(/\*\*/g, "").replace(/[⬅️➡️🏠]/gu, "").trim());
  return new Paragraph({
    heading: NIVELES[Math.min(nivel, 6) - 1],
    pageBreakBefore: saltoPagina,
    children: [new TextRun(limpio)]
  });
}

// ---------------------------------------------------------------- Student Outcome (tabla HTML)
function htmlCelda(html) {
  const out = [];
  for (const m of html.matchAll(/<(p|li)>([\s\S]*?)<\/\1>/g)) {
    const contenido = m[2].replace(/<code>/g, "`").replace(/<\/code>/g, "`")
      .replace(/<strong>/g, "**").replace(/<\/strong>/g, "**").replace(/<em>/g, "*").replace(/<\/em>/g, "*");
    out.push(new Paragraph({
      children: runs(inline(contenido), { size: 20 }),
      numbering: m[1] === "li" ? { reference: "vinetas-tabla", level: 0 } : undefined,
      spacing: { after: 40, line: 240 }
    }));
  }
  return out;
}

function tablaHtml(html) {
  const w = [1700, 4660, 3000];
  const filas = [...html.matchAll(/<tr>([\s\S]*?)<\/tr>/g)].map(f => [...f[1].matchAll(/<(th|td)[^>]*>([\s\S]*?)<\/\1>/g)]);
  return [new Table({
    width: { size: ANCHO_TEXTO, type: WidthType.DXA }, columnWidths: w, layout: TableLayoutType.FIXED,
    rows: filas.map((celdas, i) => new TableRow({
      tableHeader: i === 0,
      children: celdas.map((c, j) => new TableCell({
        width: { size: w[j], type: WidthType.DXA }, borders: bordes, verticalAlign: VerticalAlign.TOP,
        shading: c[1] === "th" ? { type: ShadingType.CLEAR, fill: "D9E2F3", color: "auto" } : undefined,
        margins: { top: 60, bottom: 60, left: 80, right: 80 },
        children: c[1] === "th"
          ? [new Paragraph({ children: [new TextRun({ text: c[2], bold: true, size: 20 })] })]
          : /<(p|li)>/.test(c[2]) ? htmlCelda(c[2]) : htmlCelda(`<p>${c[2]}</p>`)
      }))
    }))
  }), new Paragraph({ children: [] })];
}

// ---------------------------------------------------------------- carátula
function caratula() {
  const c = (t, o = {}) => new Paragraph({
    alignment: AlignmentType.CENTER, spacing: { after: o.after ?? 120, before: o.before ?? 0 },
    children: [new TextRun({ text: t, bold: o.bold, size: o.size || 24 })]
  });
  const integrantes = [
    ["20240206G", "Eustaquio Avila, Luis Gabriel"], ["20241353G", "Gomez Felix, Marco Sebastian"],
    ["20242090F", "Muñoz Bolaños, Pablo Antonio"], ["20240124K", "Paucar Ventura, Luis Antonio"]];
  const w = [2400, 4800];
  const fila = (a, b, cab) => new TableRow({
    children: [a, b].map((t, i) => new TableCell({
      width: { size: w[i], type: WidthType.DXA }, borders: bordes,
      shading: cab ? { type: ShadingType.CLEAR, fill: "D9E2F3", color: "auto" } : undefined,
      margins: { top: 40, bottom: 40, left: 100, right: 100 },
      children: [new Paragraph({ children: [new TextRun({ text: t, bold: cab })] })]
    }))
  });
  return [
    c("UNIVERSIDAD NACIONAL DE INGENIERÍA", { bold: true, size: 28, before: 600 }),
    c("Ingeniería de Software"),
    c("Período: 2026-2"),
    c("Curso: Sistemas de Gestión de Base de Datos"),
    c("Código: SW609"),
    c("Docente: Mg. Richard Leonardo Berrocal Navarro", { after: 1200 }),
    c("INFORME DE TRABAJO FINAL", { bold: true, size: 32, after: 1200 }),
    c("Nombre del startup: AcadémicaTech"),
    c("Nombre del producto: RutaAcadémica", { after: 480 }),
    c("Relación de integrantes", { bold: true }),
    new Table({
      alignment: AlignmentType.CENTER, width: { size: 7200, type: WidthType.DXA }, columnWidths: w,
      rows: [fila("Código", "Apellidos y nombres", true), ...integrantes.map(([a, b]) => fila(a, b))]
    }),
    c("Diciembre de 2026", { before: 1600 })
  ];
}

// ---------------------------------------------------------------- un archivo .md
function nivelArchivo(archivo, primerTitulo) {
  if (/^Capítulo/.test(primerTitulo)) return 1;
  const m = primerTitulo.match(/^(\d+(?:\.\d+)*)\./);
  if (m) return m[1].split(".").length;
  if (/^(anexos|conclusiones)\/(anexo-[a-d]|about-the-team)\.md$/.test(archivo)) return 2;
  return 1;
}

function convertir(archivo) {
  let md = fs.readFileSync(path.join(RAIZ, archivo), "utf8").replace(/\r/g, "");
  md = md.replace(/<details>[\s\S]*?<\/details>\n?/g, "");                     // versiones en texto y script completo
  md = md.split("\n").filter(l => !/^> \[(Inicio|Capítulo|.*›)/.test(l) && !/⬅️|🏠|Siguiente ➡️/.test(l)).join("\n");
  const tokens = marked.lexer(md);
  const dir = path.dirname(path.join(RAIZ, archivo));
  const primer = tokens.find(t => t.type === "heading");
  const base = nivelArchivo(archivo, primer ? primer.text : "");
  const out = [];
  let primerTitulo = true;
  for (let i = 0; i < tokens.length; i++) {
    const t = tokens[i];
    switch (t.type) {
      case "heading": {
        // Los "Índice"/"Contenido" de cada capítulo son navegación del repositorio: en Word los reemplaza la tabla de contenidos
        if (!primerTitulo && /^(Índice|Contenido)$/.test(t.text.trim())) {
          const sig = tokens.slice(i + 1).findIndex(x => x.type !== "space");
          if (sig >= 0 && tokens[i + 1 + sig].type === "list") { i = i + 1 + sig; break; }
        }
        let nivel = primerTitulo ? base : base + t.depth - 1;
        // Subtítulos sin número: fuera de la tabla de contenidos (nivel 5 o más), salvo en las secciones formales
        const numerado = /^\d+(\.\d+)*\.\s/.test(t.text.trim());
        const formal = !/^\d/.test(archivo);
        if (!primerTitulo && !numerado && !(formal && t.depth === 2)) nivel = Math.max(nivel, 5);
        const salto = primerTitulo && (base === 1 || /anexo-[a-d]/.test(archivo));
        out.push(titulo(t.text, nivel, salto));
        primerTitulo = false;
        break;
      }
      case "paragraph": {
        const img = t.tokens.find(x => x.type === "image");
        if (img) { out.push(imagen(path.join(dir, decodeURIComponent(img.href)))); break; }
        out.push(parrafoTexto(t.tokens));
        break;
      }
      case "html": {
        const h = t.raw.trim();
        if (/<table>/.test(h)) { out.push(...tablaHtml(h)); break; }
        for (const bloque of h.split(/\n\s*\n/)) {
          const im = bloque.match(/<img[^>]*src="([^"]+)"/);
          if (im) { out.push(imagen(path.join(dir, im[1]))); continue; }
          if (/<em>Figura \d+\./.test(bloque)) { out.push(pieFigura(bloque)); continue; }
          if (/<p[^>]*>/.test(bloque)) {
            const txt = bloque.replace(/<[^>]+>/g, "").trim();
            if (txt) out.push(new Paragraph({ alignment: AlignmentType.CENTER, children: runs(inline(txt)) }));
          }
        }
        break;
      }
      case "code": {
        if (t.lang === "mermaid") {
          const sig = tokens.slice(i + 1).find(x => x.type === "html" && /Figura \d+\./.test(x.raw)) ||
                      tokens.slice(i + 1).find(x => x.type === "paragraph" && /Figura \d+\./.test(x.text));
          const n = (sig.raw || sig.text).match(/Figura (\d+)\./)[1];
          out.push(imagen(path.join(MERMAID, `figura-${n.padStart(2, "0")}.png`)));
        } else out.push(...codigo(t.text));
        break;
      }
      case "table": out.push(...tabla(t)); break;
      case "list": out.push(...lista(t)); break;
      case "blockquote": {
        for (const sub of t.tokens) {
          if (sub.type === "paragraph") {
            const txt = sub.text.replace(/^\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*/, "");
            const alerta = sub.text.match(/^\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]/);
            const pre = alerta ? [new TextRun({ text: { NOTE: "Nota. ", TIP: "Sugerencia. ", IMPORTANT: "Importante. ", WARNING: "Advertencia. ", CAUTION: "Precaución. " }[alerta[1]], bold: true, size: 22 })] : [];
            if (txt.trim()) out.push(new Paragraph({
              children: [...pre, ...runs(inline(txt), { size: 22 })],
              indent: { left: SANGRIA }, spacing: { before: 60, after: 60, line: 240 },
              border: { left: { style: BorderStyle.SINGLE, size: 12, color: "A6A6A6", space: 8 } }
            }));
          } else if (sub.type === "list") {
            out.push(...lista(sub, 1));
          } else if (sub.type === "table") out.push(...tabla(sub));
          else if (sub.type === "code") out.push(...codigo(sub.text));
        }
        break;
      }
      case "hr": case "space": break;
      default: if (t.text) out.push(parrafoTexto(inline(t.text)));
    }
  }
  return out;
}

// ---------------------------------------------------------------- documento
const readme = fs.readFileSync(path.join(RAIZ, "README.md"), "utf8");
const archivos = [...new Set([...readme.matchAll(/\]\(\.\/([^)#]+)/g)].map(m => m[1]))];

const cuerpo = [...caratula()];
for (const a of archivos) {
  if (a === "preliminares/caratula.md") continue;
  cuerpo.push(...convertir(a));
  if (a === "preliminares/registro-versiones.md") {          // la tabla de contenidos va después del registro
    cuerpo.push(new Paragraph({ pageBreakBefore: true, alignment: AlignmentType.CENTER, spacing: { after: 240 },
      children: [new TextRun({ text: "Contenido", bold: true })] }));
    cuerpo.push(new TableOfContents("Contenido", { hyperlink: true, headingStyleRange: "1-4" }));
  }
}

const h = (tam, extra) => ({ run: { font: FUENTE, size: 24, bold: true, color: "000000", ...extra.run },
  paragraph: { spacing: { before: 240, after: 120 }, keepNext: true, keepLines: true, ...extra.paragraph } });

const vinetas = [0, 1, 2, 3].map(l => ({ level: l, format: LevelFormat.BULLET, text: ["•", "◦", "▪", "•"][l],
  alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 720 * (l + 1), hanging: 360 } } } }));
const numeros = [0, 1, 2, 3].map(l => ({ level: l, format: [LevelFormat.DECIMAL, LevelFormat.LOWER_LETTER, LevelFormat.LOWER_ROMAN, LevelFormat.DECIMAL][l],
  text: `%${l + 1}.`, alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 720 * (l + 1), hanging: 360 } } } }));

const doc = new Document({
  creator: "AcadémicaTech",
  title: "Informe de trabajo final — RutaAcadémica",
  description: "UNI-pre-202602-SW609 TF1",
  features: { updateFields: true },
  styles: {
    default: { document: { run: { font: FUENTE, size: 24 }, paragraph: { spacing: { line: 240 } } } },
    paragraphStyles: [
      { id: "Heading1", name: "Heading 1", basedOn: "Normal", next: "Normal", quickFormat: true, ...h(24, { run: { size: 26 }, paragraph: { alignment: AlignmentType.CENTER, spacing: { before: 0, after: 240 } } }) },
      { id: "Heading2", name: "Heading 2", basedOn: "Normal", next: "Normal", quickFormat: true, ...h(24, { run: {}, paragraph: {} }) },
      { id: "Heading3", name: "Heading 3", basedOn: "Normal", next: "Normal", quickFormat: true, ...h(24, { run: { italics: true }, paragraph: {} }) },
      { id: "Heading4", name: "Heading 4", basedOn: "Normal", next: "Normal", quickFormat: true, ...h(24, { run: {}, paragraph: { indent: { left: SANGRIA } } }) },
      { id: "Heading5", name: "Heading 5", basedOn: "Normal", next: "Normal", quickFormat: true, ...h(24, { run: { italics: true }, paragraph: { indent: { left: SANGRIA } } }) },
      { id: "Heading6", name: "Heading 6", basedOn: "Normal", next: "Normal", quickFormat: true, ...h(24, { run: { bold: false, italics: true }, paragraph: { indent: { left: SANGRIA } } }) }
    ]
  },
  numbering: { config: [{ reference: "vinetas", levels: vinetas }, { reference: "numeros", levels: numeros },
    { reference: "vinetas-tabla", levels: [{ level: 0, format: LevelFormat.BULLET, text: "•", alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 260, hanging: 200 } } } }] }] },
  sections: [{
    properties: { page: { size: { width: 12240, height: 15840 }, margin: { top: 1440, bottom: 1440, left: 1440, right: 1440 } } },
    headers: { default: new Header({ children: [new Paragraph({ alignment: AlignmentType.RIGHT, children: [new TextRun({ children: [PageNumber.CURRENT] })] })] }) },
    children: cuerpo
  }]
});

Packer.toBuffer(doc).then(b => {
  fs.mkdirSync(path.dirname(SALIDA), { recursive: true });
  fs.writeFileSync(SALIDA, b);
  console.log(`${SALIDA}: ${archivos.length} archivos, ${cuerpo.length} bloques, ${(b.length / 1e6).toFixed(1)} MB`);
});
