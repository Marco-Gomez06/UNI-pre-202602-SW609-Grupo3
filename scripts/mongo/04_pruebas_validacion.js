// ============================================================
// RutaAcademica — MongoDB: pruebas de validación de esquema (sección 3.4.2)
// Cada bloque intenta una operación que el validador debe rechazar
// y muestra el código y el detalle del error.
// ============================================================

// @@V-01
// V-01: sesión de tutoría de 10 minutos (regla minimum: 15)
try {
  db.sesiones_tutoria.updateOne(
    { asignacion_tutor_id: 1 },
    {
      $push: { sesiones: { fecha: new Date("2026-10-29T12:00:00-05:00"), duracion_minutos: 10,
                           temas_tratados: "Seguimiento breve" } },
      $inc:  { total_sesiones: 1 },
      $set:  { fecha_ultima_sesion: new Date("2026-10-29T12:00:00-05:00") }
    }
  );
} catch (e) {
  print(e.name + ": " + e.message + " (código " + e.code + ")");
  printjson(e.errInfo.details);
}

// @@V-02
// V-02: nivel de riesgo fuera del dominio (regla enum)
try {
  db.seguimiento_riesgo.updateOne(
    { matricula_id: 2 },
    { $set: { "indicador.nivel_riesgo": "CRITICO" } }
  );
} catch (e) {
  print(e.name + ": " + e.message + " (código " + e.code + ")");
  printjson(e.errInfo.details);
}

// @@V-03
// V-03: agregar una sesión sin incrementar el contador (regla $expr entre campos)
try {
  db.sesiones_tutoria.updateOne(
    { asignacion_tutor_id: 1 },
    { $push: { sesiones: { fecha: new Date("2026-10-29T12:00:00-05:00"), duracion_minutos: 45,
                           temas_tratados: "Sesión sin actualizar el contador" } } }
  );
} catch (e) {
  print(e.name + ": " + e.message + " (código " + e.code + ")");
  printjson(e.errInfo.details);
}

// @@V-04
// V-04: once asistencias en el subconjunto (regla maxItems: 10)
try {
  const once = Array.from({ length: 11 }, (_, i) =>
    ({ fecha_sesion: new Date(Date.UTC(2026, 9, 1 + i)), estado: "PRESENTE" }));
  db.seguimiento_riesgo.updateOne(
    { matricula_id: 1 },
    { $set: { historial_asistencia_reciente: once } }
  );
} catch (e) {
  print(e.name + ": " + e.message + " (código " + e.code + ")");
  printjson(e.errInfo.details);
}

// @@V-05
// V-05: comprobación de que ninguna de las operaciones anteriores modificó los documentos
db.sesiones_tutoria.findOne({ asignacion_tutor_id: 1 }, { _id: 0, total_sesiones: 1, "sesiones.duracion_minutos": 1 });
