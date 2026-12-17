// ============================================================
// RutaAcademica — MongoDB: carga de documentos
// GENERADO por generar_datos.js a partir de SQL Server (proyeccion.sql).
// No editar a mano: volver a generar después de cambiar los datos SQL.
// Fecha de generación: 2026-12-17
// ============================================================

use("ruta_academica");

// ------------------------------------------------------------
// sesiones_tutoria: 5 documentos
// ------------------------------------------------------------
db.sesiones_tutoria.deleteMany({});
const r_sesiones_tutoria = db.sesiones_tutoria.insertMany([
  {
    asignacion_tutor_id: 1,
    ciclo_academico: {
      ciclo_academico_id: 2,
      periodo: "2026-2",
      fecha_inicio: new Date("2026-08-11"),
      fecha_fin: new Date("2026-11-28")
    },
    tutor: {
      docente_id: 1,
      codigo: "D-0101",
      nombres: "Carlos Alberto",
      apellidos: "Ramírez Flores",
      correo_institucional: "docente.ramirez@uni.edu.pe"
    },
    estudiante: {
      estudiante_id: 2,
      codigo: "20191235B",
      nombres: "Rodrigo",
      apellidos: "Silva Paredes",
      correo_institucional: "20191235b@uni.edu.pe",
      plan_estudio: "Ingeniería de Software",
      ciclo_actual: 6,
      estado_academico: "REGULAR"
    },
    fecha_asignacion: new Date("2026-10-19"),
    estado_asignacion: "VIGENTE",
    sesiones: [
      {
        sesion_tutoria_id: 1,
        fecha: new Date("2026-10-22T12:00:00-05:00"),
        duracion_minutos: 60,
        temas_tratados: "Revisión de errores en el examen parcial; estrategias de estudio para SQL",
        compromisos: "Rodrigo se compromete a asistir a las asesorías de los viernes y entregar los laboratorios pendientes."
      }
    ],
    total_sesiones: 1,
    fecha_ultima_sesion: new Date("2026-10-22T12:00:00-05:00")
  },
  {
    asignacion_tutor_id: 2,
    ciclo_academico: {
      ciclo_academico_id: 2,
      periodo: "2026-2",
      fecha_inicio: new Date("2026-08-11"),
      fecha_fin: new Date("2026-11-28")
    },
    tutor: {
      docente_id: 2,
      codigo: "D-0102",
      nombres: "María Elena",
      apellidos: "Torres Gutiérrez",
      correo_institucional: "docente.torres@uni.edu.pe"
    },
    estudiante: {
      estudiante_id: 3,
      codigo: "20191236C",
      nombres: "Valeria",
      apellidos: "Castro Quispe",
      correo_institucional: "20191236c@uni.edu.pe",
      plan_estudio: "Ingeniería de Software",
      ciclo_actual: 6,
      estado_academico: "REPITENCIA_2"
    },
    fecha_asignacion: new Date("2026-10-19"),
    estado_asignacion: "VIGENTE",
    sesiones: [
      {
        sesion_tutoria_id: 2,
        fecha: new Date("2026-10-22T13:00:00-05:00"),
        duracion_minutos: 45,
        temas_tratados: "Análisis de nota parcial baja; plan de recuperación para el examen final",
        compromisos: "Valeria presentará resúmenes semanales del avance en los temas de riesgo."
      }
    ],
    total_sesiones: 1,
    fecha_ultima_sesion: new Date("2026-10-22T13:00:00-05:00")
  },
  {
    asignacion_tutor_id: 3,
    ciclo_academico: {
      ciclo_academico_id: 2,
      periodo: "2026-2",
      fecha_inicio: new Date("2026-08-11"),
      fecha_fin: new Date("2026-11-28")
    },
    tutor: {
      docente_id: 2,
      codigo: "D-0102",
      nombres: "María Elena",
      apellidos: "Torres Gutiérrez",
      correo_institucional: "docente.torres@uni.edu.pe"
    },
    estudiante: {
      estudiante_id: 4,
      codigo: "20191237D",
      nombres: "Sebastián",
      apellidos: "Flores Mamani",
      correo_institucional: "20191237d@uni.edu.pe",
      plan_estudio: "Ingeniería de Software",
      ciclo_actual: 5,
      estado_academico: "REPITENCIA_3"
    },
    fecha_asignacion: new Date("2026-10-19"),
    estado_asignacion: "VIGENTE",
    sesiones: [
      {
        sesion_tutoria_id: 3,
        fecha: new Date("2026-10-23T10:00:00-05:00"),
        duracion_minutos: 60,
        temas_tratados: "Plan de asistencia y estrategias de recuperación académica",
        compromisos: "Sebastián justificará ausencias pasadas y se compromete a asistir al 100% desde esta semana."
      }
    ],
    total_sesiones: 1,
    fecha_ultima_sesion: new Date("2026-10-23T10:00:00-05:00")
  },
  {
    asignacion_tutor_id: 4,
    ciclo_academico: {
      ciclo_academico_id: 2,
      periodo: "2026-2",
      fecha_inicio: new Date("2026-08-11"),
      fecha_fin: new Date("2026-11-28")
    },
    tutor: {
      docente_id: 1,
      codigo: "D-0101",
      nombres: "Carlos Alberto",
      apellidos: "Ramírez Flores",
      correo_institucional: "docente.ramirez@uni.edu.pe"
    },
    estudiante: {
      estudiante_id: 7,
      codigo: "20201102G",
      nombres: "Camila",
      apellidos: "Huerta Ríos",
      correo_institucional: "20201102g@uni.edu.pe",
      plan_estudio: "Ingeniería de Software",
      ciclo_actual: 5,
      estado_academico: "REPITENCIA_2"
    },
    fecha_asignacion: new Date("2026-10-19"),
    estado_asignacion: "VIGENTE",
    sesiones: [],
    total_sesiones: 0,
    fecha_ultima_sesion: null
  },
  {
    asignacion_tutor_id: 5,
    ciclo_academico: {
      ciclo_academico_id: 2,
      periodo: "2026-2",
      fecha_inicio: new Date("2026-08-11"),
      fecha_fin: new Date("2026-11-28")
    },
    tutor: {
      docente_id: 2,
      codigo: "D-0102",
      nombres: "María Elena",
      apellidos: "Torres Gutiérrez",
      correo_institucional: "docente.torres@uni.edu.pe"
    },
    estudiante: {
      estudiante_id: 10,
      codigo: "20201105K",
      nombres: "Joaquín",
      apellidos: "Ríos Herrera",
      correo_institucional: "20201105k@uni.edu.pe",
      plan_estudio: "Ingeniería de Software",
      ciclo_actual: 4,
      estado_academico: "REPITENCIA_3"
    },
    fecha_asignacion: new Date("2026-10-19"),
    estado_asignacion: "VIGENTE",
    sesiones: [],
    total_sesiones: 0,
    fecha_ultima_sesion: null
  }
]);
print("sesiones_tutoria insertados:", Object.keys(r_sesiones_tutoria.insertedIds).length);

// ------------------------------------------------------------
// seguimiento_riesgo: 13 documentos
// ------------------------------------------------------------
db.seguimiento_riesgo.deleteMany({});
const r_seguimiento_riesgo = db.seguimiento_riesgo.insertMany([
  {
    matricula_id: 1,
    estudiante: {
      estudiante_id: 1,
      codigo: "20191234A",
      nombres: "Lucía",
      apellidos: "Mendoza Torres"
    },
    seccion: {
      seccion_id: 1,
      curso_codigo: "SW609",
      curso_nombre: "Sistemas de Gestión de Base de Datos",
      codigo_seccion: "A",
      docente_nombres: "Carlos Alberto",
      docente_apellidos: "Ramírez Flores"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("17.25"),
      porcentaje_asistencia: NumberDecimal("100.00"),
      nivel_riesgo: "BAJO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-09-02"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-26"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-21"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-14"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "PRESENTE"
      }
    ],
    numero_matricula_curso: 1,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  },
  {
    matricula_id: 2,
    estudiante: {
      estudiante_id: 2,
      codigo: "20191235B",
      nombres: "Rodrigo",
      apellidos: "Silva Paredes"
    },
    seccion: {
      seccion_id: 1,
      curso_codigo: "SW609",
      curso_nombre: "Sistemas de Gestión de Base de Datos",
      codigo_seccion: "A",
      docente_nombres: "Carlos Alberto",
      docente_apellidos: "Ramírez Flores"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("10.38"),
      porcentaje_asistencia: NumberDecimal("50.00"),
      nivel_riesgo: "ALTO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [
      {
        alerta_riesgo_id: 1,
        motivo: "AMBOS",
        estado: "ACTIVA",
        fecha_generacion: new Date("2026-10-18T06:05:00-05:00")
      }
    ],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-09-02"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-26"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-21"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "TARDANZA"
      },
      {
        fecha_sesion: new Date("2026-08-14"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "PRESENTE"
      }
    ],
    numero_matricula_curso: 2,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  },
  {
    matricula_id: 3,
    estudiante: {
      estudiante_id: 3,
      codigo: "20191236C",
      nombres: "Valeria",
      apellidos: "Castro Quispe"
    },
    seccion: {
      seccion_id: 2,
      curso_codigo: "SW609",
      curso_nombre: "Sistemas de Gestión de Base de Datos",
      codigo_seccion: "B",
      docente_nombres: "María Elena",
      docente_apellidos: "Torres Gutiérrez"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("9.85"),
      porcentaje_asistencia: NumberDecimal("66.67"),
      nivel_riesgo: "ALTO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [
      {
        alerta_riesgo_id: 2,
        motivo: "NOTA_BAJA",
        estado: "ACTIVA",
        fecha_generacion: new Date("2026-10-18T06:05:00-05:00")
      }
    ],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-09-02"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-26"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-21"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-14"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "PRESENTE"
      }
    ],
    numero_matricula_curso: 2,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  },
  {
    matricula_id: 4,
    estudiante: {
      estudiante_id: 4,
      codigo: "20191237D",
      nombres: "Sebastián",
      apellidos: "Flores Mamani"
    },
    seccion: {
      seccion_id: 2,
      curso_codigo: "SW609",
      curso_nombre: "Sistemas de Gestión de Base de Datos",
      codigo_seccion: "B",
      docente_nombres: "María Elena",
      docente_apellidos: "Torres Gutiérrez"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("8.05"),
      porcentaje_asistencia: NumberDecimal("33.33"),
      nivel_riesgo: "ALTO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [
      {
        alerta_riesgo_id: 3,
        motivo: "INASISTENCIA",
        estado: "ACTIVA",
        fecha_generacion: new Date("2026-10-18T06:05:00-05:00")
      }
    ],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-09-02"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-26"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-21"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-14"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "AUSENTE"
      }
    ],
    numero_matricula_curso: 3,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  },
  {
    matricula_id: 5,
    estudiante: {
      estudiante_id: 5,
      codigo: "20191238E",
      nombres: "Gabriela",
      apellidos: "Rojas Ccencho"
    },
    seccion: {
      seccion_id: 1,
      curso_codigo: "SW609",
      curso_nombre: "Sistemas de Gestión de Base de Datos",
      codigo_seccion: "A",
      docente_nombres: "Carlos Alberto",
      docente_apellidos: "Ramírez Flores"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("15.00"),
      porcentaje_asistencia: NumberDecimal("100.00"),
      nivel_riesgo: "BAJO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-09-02"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-26"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-21"),
        estado: "JUSTIFICADO"
      },
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-14"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "PRESENTE"
      }
    ],
    numero_matricula_curso: 1,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  },
  {
    matricula_id: 37,
    estudiante: {
      estudiante_id: 10,
      codigo: "20201105K",
      nombres: "Joaquín",
      apellidos: "Ríos Herrera"
    },
    seccion: {
      seccion_id: 3,
      curso_codigo: "SW604",
      curso_nombre: "Base de Datos I",
      codigo_seccion: "A",
      docente_nombres: "Carlos Alberto",
      docente_apellidos: "Ramírez Flores"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("7.00"),
      porcentaje_asistencia: NumberDecimal("33.33"),
      nivel_riesgo: "ALTO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [
      {
        alerta_riesgo_id: 5,
        motivo: "AMBOS",
        estado: "ACTIVA",
        fecha_generacion: new Date("2026-12-17T08:25:05-05:00")
      }
    ],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-08-26"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-24"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-17"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-10"),
        estado: "AUSENTE"
      }
    ],
    numero_matricula_curso: 3,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  },
  {
    matricula_id: 38,
    estudiante: {
      estudiante_id: 7,
      codigo: "20201102G",
      nombres: "Camila",
      apellidos: "Huerta Ríos"
    },
    seccion: {
      seccion_id: 3,
      curso_codigo: "SW604",
      curso_nombre: "Base de Datos I",
      codigo_seccion: "A",
      docente_nombres: "Carlos Alberto",
      docente_apellidos: "Ramírez Flores"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("11.85"),
      porcentaje_asistencia: NumberDecimal("83.33"),
      nivel_riesgo: "BAJO",
      fecha_calculo: new Date("2026-12-17T08:25:05-05:00")
    },
    alertas: [
      {
        alerta_riesgo_id: 6,
        motivo: "NOTA_BAJA",
        estado: "ACTIVA",
        fecha_generacion: new Date("2026-12-17T08:25:05-05:00")
      }
    ],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-08-26"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-24"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-17"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-10"),
        estado: "PRESENTE"
      }
    ],
    numero_matricula_curso: 2,
    fecha_actualizacion: new Date("2026-12-17T08:25:05-05:00")
  },
  {
    matricula_id: 39,
    estudiante: {
      estudiante_id: 8,
      codigo: "20201103H",
      nombres: "Mateo",
      apellidos: "Salazar Vílchez"
    },
    seccion: {
      seccion_id: 4,
      curso_codigo: "SW501",
      curso_nombre: "Algoritmos y Estructura de Datos",
      codigo_seccion: "A",
      docente_nombres: "Jorge Luis",
      docente_apellidos: "Vega Palacios"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("8.42"),
      porcentaje_asistencia: NumberDecimal("50.00"),
      nivel_riesgo: "ALTO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [
      {
        alerta_riesgo_id: 4,
        motivo: "AMBOS",
        estado: "ACTIVA",
        fecha_generacion: new Date("2026-12-17T08:25:05-05:00")
      }
    ],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-17"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-10"),
        estado: "PRESENTE"
      }
    ],
    numero_matricula_curso: 3,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  },
  {
    matricula_id: 40,
    estudiante: {
      estudiante_id: 12,
      codigo: "20201107M",
      nombres: "Nicolás",
      apellidos: "Cárdenas Soto"
    },
    seccion: {
      seccion_id: 4,
      curso_codigo: "SW501",
      curso_nombre: "Algoritmos y Estructura de Datos",
      codigo_seccion: "A",
      docente_nombres: "Jorge Luis",
      docente_apellidos: "Vega Palacios"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("11.42"),
      porcentaje_asistencia: NumberDecimal("100.00"),
      nivel_riesgo: "BAJO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-17"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-10"),
        estado: "PRESENTE"
      }
    ],
    numero_matricula_curso: 2,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  },
  {
    matricula_id: 41,
    estudiante: {
      estudiante_id: 6,
      codigo: "20201101F",
      nombres: "Diego",
      apellidos: "Paredes Luna"
    },
    seccion: {
      seccion_id: 2,
      curso_codigo: "SW609",
      curso_nombre: "Sistemas de Gestión de Base de Datos",
      codigo_seccion: "B",
      docente_nombres: "María Elena",
      docente_apellidos: "Torres Gutiérrez"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("13.70"),
      porcentaje_asistencia: NumberDecimal("100.00"),
      nivel_riesgo: "BAJO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-09-02"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-26"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-21"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-14"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "PRESENTE"
      }
    ],
    numero_matricula_curso: 1,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  },
  {
    matricula_id: 42,
    estudiante: {
      estudiante_id: 9,
      codigo: "20201104J",
      nombres: "Andrea",
      apellidos: "Poma Chávez"
    },
    seccion: {
      seccion_id: 1,
      curso_codigo: "SW609",
      curso_nombre: "Sistemas de Gestión de Base de Datos",
      codigo_seccion: "A",
      docente_nombres: "Carlos Alberto",
      docente_apellidos: "Ramírez Flores"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: null,
      porcentaje_asistencia: NumberDecimal("33.33"),
      nivel_riesgo: "MEDIO",
      fecha_calculo: new Date("2026-12-17T08:25:05-05:00")
    },
    alertas: [],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-14"),
        estado: "AUSENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "AUSENTE"
      }
    ],
    numero_matricula_curso: 1,
    fecha_actualizacion: new Date("2026-12-17T08:25:05-05:00")
  },
  {
    matricula_id: 43,
    estudiante: {
      estudiante_id: 13,
      codigo: "20201108N",
      nombres: "Ximena",
      apellidos: "Quispe Arias"
    },
    seccion: {
      seccion_id: 2,
      curso_codigo: "SW609",
      curso_nombre: "Sistemas de Gestión de Base de Datos",
      codigo_seccion: "B",
      docente_nombres: "María Elena",
      docente_apellidos: "Torres Gutiérrez"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("15.30"),
      porcentaje_asistencia: NumberDecimal("100.00"),
      nivel_riesgo: "BAJO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-09-02"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-26"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-21"),
        estado: "TARDANZA"
      },
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-14"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "PRESENTE"
      }
    ],
    numero_matricula_curso: 1,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  },
  {
    matricula_id: 44,
    estudiante: {
      estudiante_id: 14,
      codigo: "20201109P",
      nombres: "Bruno",
      apellidos: "Aguilar Neyra"
    },
    seccion: {
      seccion_id: 3,
      curso_codigo: "SW604",
      curso_nombre: "Base de Datos I",
      codigo_seccion: "A",
      docente_nombres: "Carlos Alberto",
      docente_apellidos: "Ramírez Flores"
    },
    ciclo: {
      ciclo_academico_id: 2,
      periodo: "2026-2"
    },
    indicador: {
      nota_promedio_parcial: NumberDecimal("14.14"),
      porcentaje_asistencia: NumberDecimal("100.00"),
      nivel_riesgo: "BAJO",
      fecha_calculo: new Date("2026-12-17T08:25:03-05:00")
    },
    alertas: [],
    historial_asistencia_reciente: [
      {
        fecha_sesion: new Date("2026-08-26"),
        estado: "JUSTIFICADO"
      },
      {
        fecha_sesion: new Date("2026-08-24"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-19"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-17"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-12"),
        estado: "PRESENTE"
      },
      {
        fecha_sesion: new Date("2026-08-10"),
        estado: "PRESENTE"
      }
    ],
    numero_matricula_curso: 1,
    fecha_actualizacion: new Date("2026-12-17T08:25:03-05:00")
  }
]);
print("seguimiento_riesgo insertados:", Object.keys(r_seguimiento_riesgo.insertedIds).length);

print("sesiones_tutoria:", db.sesiones_tutoria.countDocuments(), " seguimiento_riesgo:", db.seguimiento_riesgo.countDocuments());
