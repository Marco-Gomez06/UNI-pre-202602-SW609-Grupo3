// ============================================================
// RutaAcademica — Modelos de ERD Editor (formato .erd.json v3)
// Convierte cada DDL simplificado de esta carpeta (*.sql) en un modelo
// de ERD Editor con tablas, columnas, PK/UNIQUE/NOT NULL y relaciones,
// ubicando las tablas por módulo. Los modelos se abren en VS Code con la
// extensión ERD Editor (dineug.vuerd-vscode) para revisarlos y exportarlos.
// Uso (desde diagramas/erd-editor):  node generar_erd.js
// ============================================================
const fs = require("fs");
const path = require("path");
const crypto = require("crypto");

const id = () => crypto.randomBytes(16).toString("hex").slice(0, 25);

// Banderas de columna de ERD Editor
const AUTO_INCREMENT = 1, PRIMARY_KEY = 2, UNIQUE = 4, NOT_NULL = 8;
// Tipos de relación usados por ERD Editor: 16 = uno a muchos, 2 = uno a uno
const UNO_A_MUCHOS = 16, UNO_A_UNO = 2;

// Módulo principal de cada tabla (agrupa el diagrama completo)
const MODULOS = [
  ["Módulo 1 · Estructura académica", ["facultad", "plan_estudio", "curso", "plan_curso", "prerrequisito", "ciclo_academico", "turno_matricula"]],
  ["Módulo 2 · Docentes, secciones y aulas", ["docente", "aula", "seccion", "horario_seccion", "demanda_insatisfecha", "ampliacion_vacantes"]],
  ["Módulo 3 · Estudiantes y matrícula", ["estudiante", "reserva_vacante", "matricula"]],
  ["Módulo 4 · Evaluación, asistencia y riesgo", ["evaluacion", "calificacion", "sesion_clase", "asistencia", "indicador_riesgo", "alerta_riesgo", "asignacion_tutor", "sesion_tutoria"]],
  ["Transversal · Seguridad, configuración y auditoría", ["usuario", "parametro_sistema", "auditoria"]]
];

// Tamaño aproximado de una tabla en el lienzo (para ubicarlas sin solaparse)
const ALTO_FILA = 24, ALTO_CABECERA = 42, SEP_X = 50, SEP_Y = 50;
const alto = t => ALTO_CABECERA + ALTO_FILA * t.columnas.length;
const ancho = t => 60 + 6.6 * (Math.max(...t.columnas.map(c => c.nombre.length)) + Math.max(...t.columnas.map(c => c.tipo.length)));
// Proporción del área visible del lienzo (ancho:alto) y zoom mínimo con el que ERD Editor
// todavía dibuja las columnas (por debajo de ~0.72 solo muestra el nombre de cada tabla)
const VENTANA_X = 1900, VENTANA_Y = 1000, ZOOM_MIN = 0.8;
const ventanas = {};

function leerDDL(archivo) {
  const sql = fs.readFileSync(archivo, "utf8").replace(/\r/g, "");
  const tablas = [];
  for (const m of sql.matchAll(/CREATE TABLE (\w+) \(\n([\s\S]*?)\n\);/g)) {
    const t = { nombre: m[1], columnas: [], pk: [], uq: [], fk: [] };
    for (const linea of m[2].split(",\n").map(l => l.trim())) {
      let r;
      if ((r = linea.match(/^CONSTRAINT \w+ PRIMARY KEY \(([^)]+)\)/))) t.pk = r[1].split(/,\s*/);
      else if ((r = linea.match(/^CONSTRAINT \w+ UNIQUE \(([^)]+)\)/))) t.uq.push(r[1].split(/,\s*/));
      else if ((r = linea.match(/^CONSTRAINT \w+ FOREIGN KEY \(([^)]+)\) REFERENCES (\w+)\(([^)]+)\)/)))
        t.fk.push({ cols: r[1].split(/,\s*/), tabla: r[2], ref: r[3].split(/,\s*/) });
      else if ((r = linea.match(/^(\w+) (.+?)( NOT NULL| NULL)?$/)))
        t.columnas.push({ nombre: r[1], tipo: r[2], notNull: r[3] === " NOT NULL" });
    }
    tablas.push(t);
  }
  return tablas;
}

// Acomoda tablas en filas (de izquierda a derecha) sin pasar el ancho límite
function filas(tablas, limite, x0, y0) {
  // Las más altas primero: las filas quedan parejas y sobra menos espacio
  tablas = [...tablas].sort((p, q) => alto(q) - alto(p));
  let x = x0, y = y0, altoFila = 0, anchoMax = 0;
  for (const t of tablas) {
    if (x > x0 && x + ancho(t) > x0 + limite) { x = x0; y += altoFila + SEP_Y; altoFila = 0; }
    t.ui = { x, y };
    x += ancho(t) + SEP_X;
    anchoMax = Math.max(anchoMax, x - SEP_X - x0);
    altoFila = Math.max(altoFila, alto(t));
  }
  return { ancho: anchoMax, alto: y + altoFila - y0 };
}

// Prueba varios anchos límite y se queda con el que permite el mayor zoom en la ventana
function mejorAncho(medir) {
  let mejor = null;
  for (let limite = 600; limite <= 6000; limite += 50) {
    const r = medir(limite);
    const zoom = Math.min(VENTANA_X / (r.ancho + 100), VENTANA_Y / (r.alto + 100));
    if (!mejor || zoom > mejor.zoom + 1e-9) mejor = { limite, zoom, ...r };
  }
  return mejor;
}

function ubicar(grupos) {
  if (grupos.length === 1) {
    const m = mejorAncho(l => filas(grupos[0].tablas, l, 50, 50));
    filas(grupos[0].tablas, m.limite, 50, 50);
    return { grupos: [{ nombre: null }], ancho: m.ancho + 100, alto: m.alto + 100 };
  }
  // Diagrama completo: cada módulo es un bloque compacto; los bloques se acomodan en filas
  const bloques = grupos.map(g => {
    const m = mejorAncho(l => filas(g.tablas, l, 0, 0));
    return { g, limite: m.limite, ancho: m.ancho + 60, alto: m.alto + 90 };
  });
  const colocar = limite => {
    let x = 50, y = 50, altoFila = 0, anchoMax = 0;
    for (const b of bloques) {
      if (x > 50 && x + b.ancho > 50 + limite) { x = 50; y += altoFila + 120; altoFila = 0; }
      b.x = x; b.y = y;
      x += b.ancho + 120;
      anchoMax = Math.max(anchoMax, x - 120 - 50);
      altoFila = Math.max(altoFila, b.alto);
    }
    return { ancho: anchoMax, alto: y + altoFila - 50 };
  };
  const m = mejorAncho(colocar);
  colocar(m.limite);
  const res = bloques.map(b => {
    filas(b.g.tablas, b.limite, b.x + 30, b.y + 60);
    return { nombre: b.g.nombre, ui: { x: b.x, y: b.y, width: b.ancho, height: b.alto } };
  });
  return { grupos: res, ancho: m.ancho + 100, alto: m.alto + 100 };
}

function crearModelo(archivoSql) {
  const tablas = leerDDL(archivoSql);
  const porNombre = Object.fromEntries(tablas.map(t => [t.nombre, t]));
  const completo = tablas.length > 20;

  const grupos = completo
    ? MODULOS.map(([nombre, lista]) => ({ nombre, tablas: lista.map(n => porNombre[n]) }))
    : [{ nombre: null, tablas }];
  const layout = ubicar(grupos);

  const col = { tableEntities: {}, tableColumnEntities: {}, relationshipEntities: {},
                indexEntities: {}, indexColumnEntities: {}, tableGroupEntities: {} };
  const doc = { tableIds: [], relationshipIds: [], indexIds: [], tableGroupIds: [] };
  const idColumna = {};

  const idsGrupo = layout.grupos.map(g => {
    if (!g.nombre) return null;
    const gid = id();
    col.tableGroupEntities[gid] = { id: gid, name: g.nombre, ui: g.ui };
    doc.tableGroupIds.push(gid);
    return gid;
  });

  grupos.forEach((g, i) => g.tablas.forEach(t => {
    const tid = id();
    t.id = tid;
    const columnIds = t.columnas.map(c => {
      const cid = id();
      idColumna[t.nombre + "." + c.nombre] = cid;
      let opciones = 0;
      if (t.pk.includes(c.nombre)) opciones |= PRIMARY_KEY;
      if (t.pk.length === 1 && t.pk[0] === c.nombre && c.tipo === "INT" && c.nombre.endsWith("_id")
          && !t.fk.some(f => f.cols.includes(c.nombre))) opciones |= AUTO_INCREMENT;
      if (t.uq.some(u => u.length === 1 && u[0] === c.nombre)) opciones |= UNIQUE;
      if (c.notNull) opciones |= NOT_NULL;
      col.tableColumnEntities[cid] = { id: cid, tableId: tid, name: c.nombre, dataType: c.tipo, options: opciones };
      return cid;
    });
    col.tableEntities[tid] = { id: tid, name: t.nombre, columnIds, ui: t.ui };
    if (idsGrupo[i]) col.tableEntities[tid].groupId = idsGrupo[i];
    doc.tableIds.push(tid);
  }));

  for (const t of tablas) for (const f of t.fk) {
    const padre = porNombre[f.tabla];
    if (!padre) continue;
    const rid = id();
    const unoAUno = t.uq.some(u => u.length === f.cols.length && u.every(c => f.cols.includes(c)));
    col.relationshipEntities[rid] = {
      id: rid, relationshipType: unoAUno ? UNO_A_UNO : UNO_A_MUCHOS, onDelete: 1, onUpdate: 1,
      start: { tableId: padre.id, columnIds: f.ref.map(c => idColumna[f.tabla + "." + c]) },
      end: { tableId: t.id, columnIds: f.cols.map(c => idColumna[t.nombre + "." + c]) }
    };
    doc.relationshipIds.push(rid);
  }

  // Zoom inicial para que todo el modelo entre en la ventana
  const zoom = Math.max(ZOOM_MIN, Math.min(1, VENTANA_X / layout.ancho, VENTANA_Y / layout.alto));
  const modelo = {
    $schema: "https://raw.githubusercontent.com/dineug/erd-editor/main/json-schema/schema.json",
    version: "3.0.0",
    settings: {
      originX: 0, originY: 0, zoomLevel: Math.round(zoom * 100) / 100,
      // show: nombre, tipo, llaves y relaciones (sin comentarios, valores por defecto ni marcas N-N/UQ)
      show: 292, database: 2, databaseName: "RutaAcademica", canvasType: "ERD", language: 1,
      tableNameCase: 4, columnNameCase: 2, bracketType: 1, relationshipDataTypeSync: true,
      columnOrder: [1, 2, 4, 8, 16, 32, 64], maxWidthComment: -1, lockSettings: 63,
      width: Math.max(2000, Math.ceil(layout.ancho + 200)), height: Math.max(2000, Math.ceil(layout.alto + 200))
    },
    doc,
    collections: col
  };
  const salida = archivoSql.replace(/\.sql$/, ".erd.json");
  fs.writeFileSync(salida, JSON.stringify(modelo, null, 2));
  // Tamaño de ventana de VS Code (px físicos, pantalla al 125 %) para ver todo el modelo
  const z = modelo.settings.zoomLevel;
  ventanas[path.basename(salida, ".erd.json")] = {
    ancho: Math.ceil((layout.ancho * z + 200) * 1.25 + 90),
    alto: Math.ceil((layout.alto * z) * 1.25 + 330)
  };
  console.log(`${path.basename(salida)}: ${tablas.length} tablas, ${doc.relationshipIds.length} relaciones, zoom ${modelo.settings.zoomLevel}`);
}

for (const f of fs.readdirSync(__dirname).filter(f => f.endsWith(".sql")).sort())
  crearModelo(path.join(__dirname, f));
fs.writeFileSync(path.join(__dirname, "ventanas.json"), JSON.stringify(ventanas, null, 2));
