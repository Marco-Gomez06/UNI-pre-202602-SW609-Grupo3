// ============================================================
// RutaAcademica — MongoDB: elimina la base ruta_academica
// ============================================================
use("ruta_academica");
printjson(db.dropDatabase());
