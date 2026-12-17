// ============================================================
// RutaAcademica — MongoDB: consultas Q-01 a Q-12 (sección 4.4.2)
// Cada bloque empieza con una marca "// @@Q-xx". ejecutar_todo.ps1
// ejecuta cada bloque con mongosh --eval sobre ruta_academica y
// guarda la salida en salidas/03_consultas.txt.
// También puede pegarse bloque por bloque en mongosh.
// ============================================================

// @@Q-01
// Q-01: Tutores con sus estudiantes asignados en el ciclo 2026-2
db.sesiones_tutoria.aggregate([
  {
    $match: {
      "ciclo_academico.periodo": "2026-2",
      "estado_asignacion": "VIGENTE"
    }
  },
  {
    $group: {
      _id: {
        docente_id: "$tutor.docente_id",
        tutor:      { $concat: ["$tutor.nombres", " ", "$tutor.apellidos"] }
      },
      total_estudiantes_asignados: { $sum: 1 },
      total_sesiones_realizadas:   { $sum: "$total_sesiones" },
      estudiantes: {
        $push: {
          codigo:           "$estudiante.codigo",
          nombre:           { $concat: ["$estudiante.nombres", " ", "$estudiante.apellidos"] },
          estado_academico: "$estudiante.estado_academico",
          sesiones:         "$total_sesiones",
          ultima_sesion:    "$fecha_ultima_sesion"
        }
      }
    }
  },
  {
    $project: {
      _id: 0,
      tutor:                       "$_id.tutor",
      total_estudiantes_asignados: 1,
      total_sesiones_realizadas:   1,
      estudiantes:                 1
    }
  },
  { $sort: { total_estudiantes_asignados: -1, tutor: 1 } }
]);

// @@Q-02
// Q-02: Estudiantes en repitencia con tutoría registrada
db.sesiones_tutoria.find(
  {
    "estudiante.estado_academico": { $in: ["REPITENCIA_2", "REPITENCIA_3"] },
    "estado_asignacion": "VIGENTE",
    "total_sesiones":    { $gte: 1 }
  },
  {
    _id: 0,
    "estudiante.codigo":           1,
    "estudiante.nombres":          1,
    "estudiante.apellidos":        1,
    "estudiante.estado_academico": 1,
    "tutor.nombres":               1,
    "tutor.apellidos":             1,
    "total_sesiones":              1,
    "fecha_ultima_sesion":         1,
    "ciclo_academico.periodo":     1
  }
).sort({ "fecha_ultima_sesion": -1 });

// @@Q-03
// Q-03: Sesiones de tutoría de los 30 días anteriores a la fecha de corte del reporte
// (fecha de corte fija para que el resultado sea reproducible; en producción: new Date())
const fechaCorte = new Date("2026-10-31T23:59:59-05:00");
const desde = new Date(fechaCorte);
desde.setDate(desde.getDate() - 30);

db.sesiones_tutoria.aggregate([
  { $unwind: "$sesiones" },
  { $match: { "sesiones.fecha": { $gte: desde, $lte: fechaCorte } } },
  {
    $project: {
      _id: 0,
      tutor:            { $concat: ["$tutor.nombres", " ", "$tutor.apellidos"] },
      estudiante:       { $concat: ["$estudiante.nombres", " ", "$estudiante.apellidos"] },
      estado_academico: "$estudiante.estado_academico",
      fecha_sesion:     "$sesiones.fecha",
      duracion_minutos: "$sesiones.duracion_minutos",
      temas_tratados:   "$sesiones.temas_tratados",
      tiene_compromisos: {
        $and: [
          { $ne: [{ $ifNull: ["$sesiones.compromisos", null] }, null] },
          { $ne: ["$sesiones.compromisos", ""] }
        ]
      }
    }
  },
  { $sort: { fecha_sesion: -1 } }
]);

// @@Q-04
// Q-04: Panel de riesgo de la sección SW609-A (seccion_id = 1)
db.seguimiento_riesgo.aggregate([
  { $match: { "seccion.seccion_id": 1 } },
  {
    $addFields: {
      nivel_riesgo_orden: {
        $switch: {
          branches: [
            { case: { $eq: ["$indicador.nivel_riesgo", "ALTO"] },  then: 1 },
            { case: { $eq: ["$indicador.nivel_riesgo", "MEDIO"] }, then: 2 },
            { case: { $eq: ["$indicador.nivel_riesgo", "BAJO"] },  then: 3 }
          ],
          default: 4
        }
      },
      alertas_activas: {
        $size: { $filter: { input: "$alertas", as: "a", cond: { $eq: ["$$a.estado", "ACTIVA"] } } }
      }
    }
  },
  { $sort: { nivel_riesgo_orden: 1, "indicador.nota_promedio_parcial": 1 } },
  {
    $project: {
      _id: 0,
      codigo:          "$estudiante.codigo",
      estudiante:      { $concat: ["$estudiante.nombres", " ", "$estudiante.apellidos"] },
      nota_parcial:    "$indicador.nota_promedio_parcial",
      asistencia:      "$indicador.porcentaje_asistencia",
      nivel_riesgo:    "$indicador.nivel_riesgo",
      alertas_activas: 1,
      numero_matricula_curso: 1
    }
  }
]);

// @@Q-05
// Q-05: Resumen de riesgo por sección
db.seguimiento_riesgo.aggregate([
  {
    $group: {
      _id: {
        curso_codigo:      "$seccion.curso_codigo",
        codigo_seccion:    "$seccion.codigo_seccion",
        docente_nombres:   "$seccion.docente_nombres",
        docente_apellidos: "$seccion.docente_apellidos",
        periodo:           "$ciclo.periodo"
      },
      total_estudiantes: { $sum: 1 },
      riesgo_alto:  { $sum: { $cond: [{ $eq: ["$indicador.nivel_riesgo", "ALTO"] },  1, 0] } },
      riesgo_medio: { $sum: { $cond: [{ $eq: ["$indicador.nivel_riesgo", "MEDIO"] }, 1, 0] } },
      riesgo_bajo:  { $sum: { $cond: [{ $eq: ["$indicador.nivel_riesgo", "BAJO"] },  1, 0] } },
      nota_promedio:       { $avg: "$indicador.nota_promedio_parcial" },
      asistencia_promedio: { $avg: "$indicador.porcentaje_asistencia" }
    }
  },
  {
    $project: {
      _id: 0,
      periodo:             "$_id.periodo",
      seccion:             { $concat: ["$_id.curso_codigo", "-", "$_id.codigo_seccion"] },
      docente:             { $concat: ["$_id.docente_nombres", " ", "$_id.docente_apellidos"] },
      total_estudiantes:   1,
      riesgo_alto:         1,
      riesgo_medio:        1,
      riesgo_bajo:         1,
      nota_promedio:       { $round: ["$nota_promedio", 2] },
      asistencia_promedio: { $round: ["$asistencia_promedio", 2] }
    }
  },
  { $sort: { riesgo_alto: -1, riesgo_medio: -1, seccion: 1 } }
]);

// @@Q-06
// Q-06: Estudiantes con alerta activa y su historial de asistencia reciente
db.seguimiento_riesgo.aggregate([
  { $match: { alertas: { $elemMatch: { estado: "ACTIVA" } } } },
  {
    $project: {
      _id: 0,
      codigo:       "$estudiante.codigo",
      estudiante:   { $concat: ["$estudiante.nombres", " ", "$estudiante.apellidos"] },
      seccion:      { $concat: ["$seccion.curso_codigo", "-", "$seccion.codigo_seccion"] },
      nivel_riesgo: "$indicador.nivel_riesgo",
      nivel_orden:  { $indexOfArray: [["ALTO", "MEDIO", "BAJO"], "$indicador.nivel_riesgo"] },
      motivos_alerta: {
        $map: {
          input: { $filter: { input: "$alertas", as: "a", cond: { $eq: ["$$a.estado", "ACTIVA"] } } },
          as: "a",
          in: "$$a.motivo"
        }
      },
      ultimas_asistencias: "$historial_asistencia_reciente.estado",
      ausencias_recientes: {
        $size: {
          $filter: {
            input: "$historial_asistencia_reciente",
            as:    "h",
            cond:  { $eq: ["$$h.estado", "AUSENTE"] }
          }
        }
      }
    }
  },
  { $sort: { nivel_orden: 1, ausencias_recientes: -1 } },
  { $unset: "nivel_orden" }
]);

// @@Q-07
// Q-07: Seguimiento de riesgo del estudiante 20191235B (Rodrigo Silva)
db.seguimiento_riesgo.find(
  { "estudiante.codigo": "20191235B" },
  {
    _id: 0,
    "seccion.curso_codigo":          1,
    "seccion.codigo_seccion":        1,
    "ciclo.periodo":                 1,
    "indicador":                     1,
    "alertas":                       1,
    "numero_matricula_curso":        1,
    "historial_asistencia_reciente": { $slice: 3 }
  }
);

// @@Q-08
// Q-08: Estudiantes en riesgo ALTO sin ninguna sesión de tutoría registrada
db.seguimiento_riesgo.aggregate([
  { $match: { "indicador.nivel_riesgo": "ALTO" } },
  {
    $lookup: {
      from: "sesiones_tutoria",
      let:  { est: "$estudiante.estudiante_id", periodo: "$ciclo.periodo" },
      pipeline: [
        {
          $match: {
            $expr: {
              $and: [
                { $eq: ["$estudiante.estudiante_id", "$$est"] },
                { $eq: ["$ciclo_academico.periodo", "$$periodo"] }
              ]
            }
          }
        },
        { $project: { _id: 0, tutor: "$tutor.apellidos", total_sesiones: 1 } }
      ],
      as: "tutoria"
    }
  },
  {
    $match: {
      $or: [
        { tutoria: { $size: 0 } },              // sin tutor asignado
        { "tutoria.total_sesiones": 0 }          // con tutor, pero sin sesiones
      ]
    }
  },
  {
    $project: {
      _id: 0,
      codigo:       "$estudiante.codigo",
      estudiante:   { $concat: ["$estudiante.nombres", " ", "$estudiante.apellidos"] },
      seccion:      { $concat: ["$seccion.curso_codigo", "-", "$seccion.codigo_seccion"] },
      nota_parcial: "$indicador.nota_promedio_parcial",
      asistencia:   "$indicador.porcentaje_asistencia",
      situacion: {
        $cond: [{ $eq: [{ $size: "$tutoria" }, 0] },
                "Sin tutor asignado",
                { $concat: ["Tutor ", { $first: "$tutoria.tutor" }, " sin sesiones registradas"] }]
      }
    }
  }
]);

// @@Q-09
// Q-09: Sincronizar el seguimiento de Rodrigo (matricula_id = 2) tras registrar
// en SQL Server su asistencia del 28/10/2026. El indicador NO se recalcula en
// MongoDB: se copian los valores que dejó el disparador T-06 en indicador_riesgo
// (10.38 de nota, 57.14 % de asistencia, nivel ALTO).
db.seguimiento_riesgo.updateOne(
  { matricula_id: 2 },
  {
    $set: {
      "indicador.nota_promedio_parcial": NumberDecimal("10.38"),
      "indicador.porcentaje_asistencia": NumberDecimal("57.14"),
      "indicador.nivel_riesgo":          "ALTO",
      "indicador.fecha_calculo":         new Date(),
      fecha_actualizacion:               new Date()
    },
    $push: {
      historial_asistencia_reciente: {
        $each:  [{ fecha_sesion: new Date("2026-10-28"), estado: "PRESENTE" }],
        $sort:  { fecha_sesion: -1 },   // la más reciente primero
        $slice: 10                      // patrón Subset: solo las diez últimas
      }
    }
  },
  { upsert: true }
);

db.seguimiento_riesgo.findOne(
  { matricula_id: 2 },
  { _id: 0, indicador: 1, historial_asistencia_reciente: { $slice: 3 } }
);

// @@Q-10
// Q-10: Distribución de riesgo en el ciclo 2026-2
db.seguimiento_riesgo.aggregate([
  { $match: { "ciclo.periodo": "2026-2" } },
  {
    $group: {
      _id: "$indicador.nivel_riesgo",
      cantidad:            { $sum: 1 },
      nota_promedio:       { $avg: "$indicador.nota_promedio_parcial" },
      asistencia_promedio: { $avg: "$indicador.porcentaje_asistencia" },
      estudiantes:         { $push: "$estudiante.codigo" }
    }
  },
  {
    $project: {
      _id: 0,
      nivel_riesgo:        "$_id",
      orden:               { $indexOfArray: [["ALTO", "MEDIO", "BAJO"], "$_id"] },
      cantidad:            1,
      nota_promedio:       { $round: ["$nota_promedio", 2] },
      asistencia_promedio: { $round: ["$asistencia_promedio", 2] },
      estudiantes:         1
    }
  },
  { $sort: { orden: 1 } },
  { $unset: "orden" }
]);

// @@Q-11
// Q-11: Registrar una segunda sesión de tutoría para la asignación 1 (Ramírez -> Rodrigo)
db.sesiones_tutoria.updateOne(
  { asignacion_tutor_id: 1 },
  {
    $push: {
      sesiones: {
        sesion_tutoria_id: 4,
        fecha: new Date("2026-10-29T12:00:00-05:00"),
        duracion_minutos: 60,
        temas_tratados: "Seguimiento de compromisos; repaso de SQL avanzado y subconsultas.",
        compromisos: "Rodrigo entregará los tres laboratorios pendientes antes del viernes."
      }
    },
    $inc: { total_sesiones: 1 },
    $set: { fecha_ultima_sesion: new Date("2026-10-29T12:00:00-05:00") }
  }
);

db.sesiones_tutoria.findOne(
  { asignacion_tutor_id: 1 },
  { _id: 0, total_sesiones: 1, fecha_ultima_sesion: 1, "sesiones.fecha": 1, "sesiones.duracion_minutos": 1 }
);

// @@Q-12
// Q-12: Marcar como ATENDIDA la alerta de Rodrigo (alerta_riesgo_id = 1)
db.seguimiento_riesgo.updateOne(
  {
    matricula_id: 2,
    alertas: { $elemMatch: { alerta_riesgo_id: 1, estado: "ACTIVA" } }
  },
  {
    $set: {
      "alertas.$.estado":  "ATENDIDA",
      fecha_actualizacion: new Date()
    }
  }
);

db.seguimiento_riesgo.findOne(
  { matricula_id: 2 },
  { _id: 0, alertas: 1, fecha_actualizacion: 1 }
);
