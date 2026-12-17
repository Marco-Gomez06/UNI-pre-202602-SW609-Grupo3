-- ============================================================
-- RutaAcademica — Proyección de SQL Server hacia MongoDB
-- Devuelve en JSON los documentos de las colecciones
-- sesiones_tutoria y seguimiento_riesgo (sección 3.4).
-- La usa generar_datos.js para escribir 02_datos.js.
-- ============================================================
SET NOCOUNT ON;
USE RutaAcademica;

-- ---------- sesiones_tutoria: un documento por asignación de tutor ----------
PRINT '@@sesiones_tutoria';
SELECT
    at.asignacion_tutor_id,
    JSON_QUERY((SELECT ca.ciclo_academico_id, ca.periodo, ca.fecha_inicio, ca.fecha_fin
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) AS ciclo_academico,
    JSON_QUERY((SELECT d.docente_id, d.codigo, d.nombres, d.apellidos,
                       ud.correo_institucional
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) AS tutor,
    JSON_QUERY((SELECT e.estudiante_id, e.codigo, e.nombres, e.apellidos,
                       ue.correo_institucional, pe.nombre_carrera AS plan_estudio,
                       e.ciclo_actual, e.estado_academico
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) AS estudiante,
    at.fecha_asignacion,
    at.estado AS estado_asignacion,
    JSON_QUERY(ISNULL((SELECT st.sesion_tutoria_id, st.fecha, st.duracion_minutos,
                              st.temas_tratados, st.compromisos
                       FROM sesion_tutoria st
                       WHERE st.asignacion_tutor_id = at.asignacion_tutor_id
                       ORDER BY st.fecha
                       FOR JSON PATH, INCLUDE_NULL_VALUES), '[]')) AS sesiones,
    (SELECT COUNT(*) FROM sesion_tutoria st
     WHERE st.asignacion_tutor_id = at.asignacion_tutor_id) AS total_sesiones,
    (SELECT MAX(st.fecha) FROM sesion_tutoria st
     WHERE st.asignacion_tutor_id = at.asignacion_tutor_id) AS fecha_ultima_sesion
FROM asignacion_tutor at
    INNER JOIN ciclo_academico ca ON ca.ciclo_academico_id = at.ciclo_academico_id
    INNER JOIN docente d          ON d.docente_id          = at.docente_id
    INNER JOIN usuario ud         ON ud.usuario_id         = d.usuario_id
    INNER JOIN estudiante e       ON e.estudiante_id       = at.estudiante_id
    INNER JOIN usuario ue         ON ue.usuario_id         = e.usuario_id
    INNER JOIN plan_estudio pe    ON pe.plan_estudio_id    = e.plan_estudio_id
ORDER BY at.asignacion_tutor_id
FOR JSON PATH, INCLUDE_NULL_VALUES;

-- ---------- seguimiento_riesgo: un documento por matrícula con indicador ----------
PRINT '@@seguimiento_riesgo';
SELECT
    m.matricula_id,
    JSON_QUERY((SELECT e.estudiante_id, e.codigo, e.nombres, e.apellidos
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) AS estudiante,
    JSON_QUERY((SELECT s.seccion_id, c.codigo AS curso_codigo, c.nombre AS curso_nombre,
                       s.codigo_seccion, d.nombres AS docente_nombres, d.apellidos AS docente_apellidos
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) AS seccion,
    JSON_QUERY((SELECT ca.ciclo_academico_id, ca.periodo
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) AS ciclo,
    JSON_QUERY((SELECT ir.nota_promedio_parcial, ir.porcentaje_asistencia,
                       ir.nivel_riesgo, ir.fecha_calculo
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)) AS indicador,
    JSON_QUERY(ISNULL((SELECT ar.alerta_riesgo_id, ar.motivo, ar.estado, ar.fecha_generacion
                       FROM alerta_riesgo ar
                       WHERE ar.matricula_id = m.matricula_id
                       ORDER BY ar.fecha_generacion
                       FOR JSON PATH), '[]')) AS alertas,
    -- Subset: solo las diez asistencias más recientes, de la más nueva a la más antigua
    JSON_QUERY(ISNULL((SELECT TOP (10) sc.fecha AS fecha_sesion, a.estado
                       FROM asistencia a
                           INNER JOIN sesion_clase sc ON sc.sesion_clase_id = a.sesion_clase_id
                       WHERE a.matricula_id = m.matricula_id
                       ORDER BY sc.fecha DESC
                       FOR JSON PATH), '[]')) AS historial_asistencia_reciente,
    m.numero_matricula_curso,
    ir.fecha_calculo AS fecha_actualizacion
FROM matricula m
    INNER JOIN indicador_riesgo ir ON ir.matricula_id       = m.matricula_id
    INNER JOIN estudiante e        ON e.estudiante_id       = m.estudiante_id
    INNER JOIN seccion s           ON s.seccion_id          = m.seccion_id
    INNER JOIN curso c             ON c.curso_id            = s.curso_id
    INNER JOIN docente d           ON d.docente_id          = s.docente_id
    INNER JOIN ciclo_academico ca  ON ca.ciclo_academico_id = s.ciclo_academico_id
WHERE ca.estado = 'ACTIVO'
  AND m.estado  = 'MATRICULADO'
ORDER BY m.matricula_id
FOR JSON PATH, INCLUDE_NULL_VALUES;
