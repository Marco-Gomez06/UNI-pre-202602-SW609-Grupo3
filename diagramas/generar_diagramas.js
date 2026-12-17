// ============================================================
// RutaAcademica — Archivos de entrada para las herramientas de diagramado
//  - erd-editor/*.sql: DDL simplificado para "Import SQL DDL" de ERD Editor
//    (tablas, columnas, PK, FK y UNIQUE; sin CHECK, DEFAULT ni IDENTITY,
//    que solo complican el import y no se dibujan en el diagrama).
//  - hackolade/*.schema.json: JSON Schema de cada colección MongoDB, tomado
//    de scripts/mongo/01_colecciones.js, para importarlo en Hackolade.
// Uso (desde la carpeta diagramas):  node generar_diagramas.js
// ============================================================
const fs = require("fs");
const path = require("path");
const raiz = path.join(__dirname, "..");

// ---------- ERD Editor ----------
const ddl = fs.readFileSync(path.join(raiz, "scripts/sql/01_ddl.sql"), "utf8").replace(/\r/g, "");
const tablas = {};
for (const m of ddl.matchAll(/CREATE TABLE (\w+) \(\n([\s\S]*?)\n\);/g)) {
  const lineas = m[2].split("\n").map(l => l.trim().replace(/,$/, "")).filter(l =>
    l && !l.startsWith("--") && !/^CONSTRAINT \w+\s+CHECK/.test(l));
  tablas[m[1]] = lineas.map(l => l
    .replace(/\s+IDENTITY\(\d+,\s*\d+\)/, "")
    .replace(/\s+(CONSTRAINT \w+\s+)?DEFAULT\s+\S+/, "")
    .replace(/\s+/g, " "));
}

// FK agregadas después con ALTER TABLE (p. ej., demanda_insatisfecha → estudiante)
for (const m of ddl.matchAll(/ALTER TABLE (\w+)\s+ADD (CONSTRAINT \w+)\s+(FOREIGN KEY \([^)]+\) REFERENCES \w+\([^)]+\))/g))
  tablas[m[1]].push(`${m[2]} ${m[3]}`);

const modulos = [
  ["completo", "Modelo físico completo", Object.keys(tablas)],
  ["modulo1_estructura_academica", "Módulo 1 (Eustaquio): Estructura académica",
   ["facultad", "plan_estudio", "curso", "plan_curso", "prerrequisito", "ciclo_academico", "turno_matricula", "docente", "aula", "seccion", "estudiante", "asignacion_tutor"]],
  ["modulo2_docentes_secciones_aulas", "Módulo 2 (Gomez): Docentes, secciones y aulas",
   ["usuario", "facultad", "docente", "curso", "ciclo_academico", "aula", "seccion", "horario_seccion", "estudiante", "demanda_insatisfecha", "ampliacion_vacantes"]],
  ["modulo3_estudiantes_matricula", "Módulo 3 (Muñoz): Estudiantes y matrícula",
   ["usuario", "plan_estudio", "estudiante", "seccion", "reserva_vacante", "matricula", "demanda_insatisfecha"]],
  ["modulo4_evaluacion_asistencia_riesgo", "Módulo 4 (Paucar): Evaluación, asistencia y riesgo",
   ["ciclo_academico", "docente", "estudiante", "seccion", "matricula", "evaluacion", "calificacion", "sesion_clase", "asistencia", "indicador_riesgo", "alerta_riesgo", "asignacion_tutor", "sesion_tutoria"]],
  ["modulo5_seguridad_auditoria", "Módulo transversal: Seguridad, configuración y auditoría",
   ["usuario", "docente", "estudiante", "matricula", "ampliacion_vacantes", "parametro_sistema", "auditoria"]]
];

// Orden de creación del DDL original, ajustado para que cada FK apunte a una tabla ya definida
// (demanda_insatisfecha recibe su FK a estudiante con ALTER TABLE y debe ir después)
const orden = [];
const visitar = t => {
  if (orden.includes(t)) return;
  for (const l of tablas[t]) { const r = l.match(/REFERENCES (\w+)\(/); if (r && r[1] !== t) visitar(r[1]); }
  orden.push(t);
};
Object.keys(tablas).forEach(visitar);
for (const [archivo, titulo, lista] of modulos) {
  const incluidas = new Set(lista);
  for (const t of lista) if (!tablas[t]) throw new Error("Tabla desconocida: " + t);
  let sql = `-- RutaAcademica — ${titulo}\n-- DDL simplificado para ERD Editor (Import SQL DDL). Generado por generar_diagramas.js.\n` +
            `-- Las FK hacia tablas de otros módulos se omiten en las vistas por módulo.\n\n`;
  for (const t of orden.filter(t => incluidas.has(t))) {
    const cols = tablas[t].filter(l => {
      const fk = l.match(/REFERENCES (\w+)\(/);
      return !fk || incluidas.has(fk[1]);
    });
    sql += `CREATE TABLE ${t} (\n    ${cols.join(",\n    ")}\n);\n\n`;
  }
  fs.writeFileSync(path.join(__dirname, "erd-editor", archivo + ".sql"), sql);
  console.log(`erd-editor/${archivo}.sql: ${lista.length} tablas`);
}

// ---------- Hackolade ----------
const mongo = fs.readFileSync(path.join(raiz, "scripts/mongo/01_colecciones.js"), "utf8").replace(/\r/g, "");
for (const m of mongo.matchAll(/db\.createCollection\("(\w+)",[\s\S]*?\$jsonSchema: (\{[\s\S]*?\n    \})/g)) {
  // El esquema está escrito como objeto JavaScript: se evalúa para obtener JSON
  const esquema = Function(`"use strict"; return (${m[2]});`)();
  const salida = { $schema: "http://json-schema.org/draft-04/schema#", ...esquema };
  fs.writeFileSync(path.join(__dirname, "hackolade", m[1] + ".schema.json"), JSON.stringify(salida, null, 2) + "\n");
  console.log(`hackolade/${m[1]}.schema.json`);
}
