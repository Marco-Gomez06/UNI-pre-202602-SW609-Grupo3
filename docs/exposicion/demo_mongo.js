// ============================================================
// RutaAcademica — Demostración en vivo de MongoDB (exposición del TF1)
// Ejecutar desde la raíz del repositorio:
//   mongosh ruta_academica --quiet --file docs\exposicion\demo_mongo.js
// No modifica datos: la única escritura la rechaza el validador.
// ============================================================

print("\n=== 1. Panel del tutor: un documento por estudiante de SW609-A ===");
db.seguimiento_riesgo.find(
  { "seccion.seccion_id": 1 },
  { _id: 0, estudiante: { $concat: ["$estudiante.nombres", " ", "$estudiante.apellidos"] },
    nivel_riesgo: "$indicador.nivel_riesgo", nota: "$indicador.nota_promedio_parcial",
    asistencia: "$indicador.porcentaje_asistencia",
    alertas: { $size: { $ifNull: ["$alertas", []] } },
    asistencias_recientes: { $size: { $ifNull: ["$historial_asistencia_reciente", []] } } }
).sort({ "indicador.nota_promedio_parcial": 1 }).forEach(printjson);

print("\n=== 2. El validador $jsonSchema rechaza un nivel de riesgo inválido ===");
try {
  db.seguimiento_riesgo.updateOne({ matricula_id: 2 }, { $set: { "indicador.nivel_riesgo": "CRITICO" } });
  print("Se guardó (no debería ocurrir)");
} catch (e) {
  print(e.name + " (código " + e.code + "): " + e.message);
}
print("Nivel guardado de la matrícula 2: " + db.seguimiento_riesgo.findOne({ matricula_id: 2 }).indicador.nivel_riesgo);
