// ============================================================
// RutaAcademica — Generador de 02_datos.js
// Ejecuta proyeccion.sql en SQL Server y escribe un script de
// mongosh con los documentos, usando tipos BSON explícitos:
//   fechas -> new Date(...)   decimales -> NumberDecimal(...)
// Uso (desde scripts/mongo):  node generar_datos.js [instancia]
// ============================================================
const { execFileSync } = require("child_process");
const fs = require("fs");
const path = require("path");

const instancia = process.argv[2] || ".\\SQLEXPRESS";
// Con -y 0 (columnas largas) sqlcmd ignora la página de códigos de salida;
// por eso se pide la salida en UTF-16 (-u) a un archivo temporal.
const temporal = path.join(require("os").tmpdir(), "ruta_academica_proyeccion.txt");
execFileSync("sqlcmd", [
  "-S", instancia, "-E", "-C", "-I", "-b", "-f", "65001", "-y", "0", "-u",
  "-i", path.join(__dirname, "proyeccion.sql"), "-o", temporal
]);
const salida = fs.readFileSync(temporal, "utf16le").replace(/^\uFEFF/, "");
fs.unlinkSync(temporal);

// La salida trae dos bloques JSON precedidos por una marca "@@coleccion".
// sqlcmd puede partir el JSON largo en varias líneas: se vuelven a unir.
const colecciones = {};
let actual = null;
for (const linea of salida.replace(/\r/g, "").split("\n")) {
  if (linea.startsWith("@@")) { actual = linea.slice(2).trim(); colecciones[actual] = ""; continue; }
  if (!actual || linea.startsWith("Changed database") || /^JSON_[0-9A-F-]+\s*$/.test(linea) || /^-+\s*$/.test(linea)) continue;
  colecciones[actual] += linea;
}

const FECHAS = new Set(["fecha_inicio", "fecha_fin", "fecha_asignacion", "fecha", "fecha_ultima_sesion",
                        "fecha_calculo", "fecha_generacion", "fecha_sesion", "fecha_actualizacion"]);
const DECIMALES = new Set(["nota_promedio_parcial", "porcentaje_asistencia"]);

// Las columnas DATE se guardan a medianoche UTC; las DATETIME llevan la
// zona horaria de Lima (UTC-5) para no depender de la zona del equipo.
const fecha = v => /^\d{4}-\d{2}-\d{2}$/.test(v)
  ? `new Date("${v}")`
  : `new Date("${v.replace(/\.\d+$/, "")}-05:00")`;

function js(valor, clave, sangria) {
  const pad = "  ".repeat(sangria);
  if (valor === null) return "null";
  if (FECHAS.has(clave)) return fecha(valor);
  if (DECIMALES.has(clave)) return `NumberDecimal("${Number(valor).toFixed(2)}")`;
  if (Array.isArray(valor)) {
    if (!valor.length) return "[]";
    return "[\n" + valor.map(v => pad + "  " + js(v, null, sangria + 1)).join(",\n") + "\n" + pad + "]";
  }
  if (typeof valor === "object") {
    return "{\n" + Object.entries(valor)
      .map(([k, v]) => `${pad}  ${k}: ${js(v, k, sangria + 1)}`).join(",\n") + "\n" + pad + "}";
  }
  return JSON.stringify(valor);
}

let script = `// ============================================================
// RutaAcademica — MongoDB: carga de documentos
// GENERADO por generar_datos.js a partir de SQL Server (proyeccion.sql).
// No editar a mano: volver a generar después de cambiar los datos SQL.
// Fecha de generación: ${new Date().toISOString().slice(0, 10)}
// ============================================================

use("ruta_academica");
`;
for (const nombre of ["sesiones_tutoria", "seguimiento_riesgo"]) {
  const docs = JSON.parse(colecciones[nombre]);
  script += `\n// ------------------------------------------------------------\n` +
            `// ${nombre}: ${docs.length} documentos\n` +
            `// ------------------------------------------------------------\n` +
            `db.${nombre}.deleteMany({});\n` +
            `const r_${nombre} = db.${nombre}.insertMany(${js(docs, null, 0)});\n` + `print("${nombre} insertados:", Object.keys(r_${nombre}.insertedIds).length);\n`;
}
script += `\nprint("sesiones_tutoria:", db.sesiones_tutoria.countDocuments(), " seguimiento_riesgo:", db.seguimiento_riesgo.countDocuments());\n`;

fs.writeFileSync(path.join(__dirname, "02_datos.js"), script);
console.log("02_datos.js generado:",
  Object.entries(colecciones).map(([k, v]) => `${k}=${JSON.parse(v).length}`).join(", "));
