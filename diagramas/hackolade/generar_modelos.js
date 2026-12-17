// ============================================================
// RutaAcademica — Modelos de Hackolade a partir del JSON Schema
// La edición Community de Hackolade no permite reverse engineering
// y limita cada modelo a 50 objetos. Por eso se genera un modelo por
// colección (formato .hck.json de Hackolade 9), tomando como base
// plantilla.hck.json (un modelo vacío guardado desde Hackolade) y los
// esquemas *.schema.json de esta carpeta. Luego se abre cada modelo en
// Hackolade y se exporta su diagrama.
// Uso (desde diagramas/hackolade):  node generar_modelos.js
// ============================================================
const fs = require("fs");
const path = require("path");
const crypto = require("crypto");

const plantilla = JSON.parse(fs.readFileSync(path.join(__dirname, "plantilla.hck.json"), "utf8"));

// Tipos BSON del validador -> tipos de Hackolade para MongoDB
function tipo(bson) {
  const t = (Array.isArray(bson) ? bson.filter(x => x !== "null") : [bson])[0];
  switch (t) {
    case "string":  return { type: "string" };
    case "int":     return { type: "numeric", mode: "int32" };
    case "long":    return { type: "numeric", mode: "int64" };
    case "double":  return { type: "numeric", mode: "double" };
    case "decimal": return { type: "numeric", mode: "decimal128" };
    case "date":    return { type: "date" };
    case "bool":    return { type: "boolean" };
    case "object":  return { type: "document" };
    case "array":   return { type: "array" };
    default:        return { type: t };
  }
}

function crearModelo(coleccion) {
  const esquema = JSON.parse(fs.readFileSync(path.join(__dirname, coleccion + ".schema.json"), "utf8"));
  const nombres = {};
  let objetos = 0;

  function campo(nombre, s, requerido) {
    const guid = crypto.randomUUID();
    nombres[guid] = nombre;
    objetos++;
    const f = { name: nombre, hackoladeMeta: {}, isActivated: true, ...tipo(s.bsonType), GUID: guid,
                error: { name: false, code: false } };
    if (requerido) f.required = true;
    if (Array.isArray(s.bsonType) && s.bsonType.includes("null")) f.nullable = true;
    for (const k of ["description", "enum", "minimum", "maximum", "pattern", "minLength", "minItems", "maxItems"])
      if (s[k] !== undefined) f[k] = s[k];
    if (s.properties) {
      f.properties = Object.entries(s.properties)
        .map(([n, sub]) => campo(n, sub, (s.required || []).includes(n)));
    }
    if (s.items) {
      // Hackolade guarda el elemento de un arreglo como propiedad sin nombre con arrayItem: true
      const item = campo("", s.items, false);
      delete item.name;
      delete item.error;
      item.arrayItem = true;
      f.properties = [item];
    }
    return f;
  }

  const m = JSON.parse(JSON.stringify(plantilla));
  const guidBd = crypto.randomUUID(), guidCol = crypto.randomUUID();
  nombres[guidBd] = "ruta_academica";
  nombres[guidCol] = coleccion;

  const propiedades = Object.entries(esquema.properties)
    .map(([n, s]) => campo(n, s, (esquema.required || []).includes(n)));

  const col = m.collections[0];
  Object.assign(col, {
    collectionName: coleccion,
    description: esquema.title,
    properties: propiedades,
    validationLevel: "Strict",
    validationAction: "Error",
    GUID: guidCol,
    bucketId: guidBd
  });
  col.definitions.GUID = crypto.randomUUID();

  Object.assign(m.buckets[0], { name: "ruta_academica", collectionIds: [guidCol], GUID: guidBd });
  m.modelName = "RutaAcademica — " + coleccion;
  m.GUID = crypto.randomUUID();
  m.idToNameHashTable = nombres;
  const ahora = new Date().toISOString();
  m.creationTS = ahora;
  m.lastModifTS = ahora;
  const dl = m.settings.centralPane.dbLevel;
  // Alto de la caja: encabezado + una fila por campo (incluye el elemento de cada arreglo)
  dl.erd = [{ GUID: guidCol, x: 1104, y: 1104, width: 330, height: 30 + 16.5 * objetos, color: {} }];
  dl.buckets = [{ x: 1040, y: 1040, GUID: guidBd }];

  const salida = path.join(__dirname, coleccion + ".hck.json");
  fs.writeFileSync(salida, JSON.stringify(m, null, 2));
  console.log(`${coleccion}.hck.json: ${objetos} campos, ${objetos + 2} objetos de modelado`);
}

crearModelo("sesiones_tutoria");
crearModelo("seguimiento_riesgo");
