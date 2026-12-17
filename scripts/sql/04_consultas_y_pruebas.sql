-- ============================================================
-- RutaAcademica — Consultas y pruebas (Parte 4)
-- Requiere: 01, 02, 02b y 03
-- ============================================================

USE RutaAcademica;
GO
SET NOCOUNT ON;
GO

PRINT '@@C-01';
-- C-01: Malla curricular con prerrequisitos
SELECT
    pc.ciclo_sugerido,
    c.codigo                    AS curso_codigo,
    c.nombre                    AS curso_nombre,
    c.creditos,
    CASE pc.es_obligatorio
        WHEN 1 THEN 'Obligatorio'
        ELSE 'Electivo'
    END                         AS tipo,
    ISNULL(cr.codigo, '—')      AS prereq_codigo,
    ISNULL(cr.nombre, '—')      AS prereq_nombre
FROM plan_curso pc
    INNER JOIN plan_estudio pe  ON pe.plan_estudio_id = pc.plan_estudio_id
    INNER JOIN curso c          ON c.curso_id         = pc.curso_id
    LEFT  JOIN prerrequisito pr ON pr.curso_id        = c.curso_id
    LEFT  JOIN curso cr         ON cr.curso_id        = pr.curso_requisito_id
WHERE pe.nombre_carrera = 'Ingeniería de Software'
  AND pe.estado         = 'ACTIVO'
ORDER BY pc.ciclo_sugerido, c.nombre;
GO

PRINT '@@C-02';
-- C-02: Disponibilidad de vacantes por curso y ciclo
SELECT
    c.codigo                                        AS curso_codigo,
    c.nombre                                        AS curso_nombre,
    s.codigo_seccion,
    d.nombres + ' ' + d.apellidos                   AS docente,
    a.codigo                                        AS aula,
    s.vacantes_disponibles,
    s.vacantes_totales,
    s.modalidad,
    STRING_AGG(
        CASE hs.dia_semana
            WHEN 1 THEN 'Lun' WHEN 2 THEN 'Mar' WHEN 3 THEN 'Mie'
            WHEN 4 THEN 'Jue' WHEN 5 THEN 'Vie' WHEN 6 THEN 'Sab'
        END + ' ' +
        FORMAT(CAST(hs.hora_inicio AS DATETIME), 'HH:mm') + '-' +
        FORMAT(CAST(hs.hora_fin    AS DATETIME), 'HH:mm'),
        ' | '
    ) WITHIN GROUP (ORDER BY hs.dia_semana, hs.hora_inicio) AS horario
FROM seccion s
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
    INNER JOIN docente d            ON d.docente_id          = s.docente_id
    INNER JOIN aula a               ON a.aula_id             = s.aula_id
    LEFT  JOIN horario_seccion hs   ON hs.seccion_id         = s.seccion_id
WHERE ca.periodo = '2026-2'
  AND c.codigo   = 'SW609'
GROUP BY
    c.codigo, c.nombre, s.codigo_seccion,
    d.nombres, d.apellidos, a.codigo,
    s.vacantes_disponibles, s.vacantes_totales, s.modalidad
ORDER BY s.vacantes_disponibles DESC;
GO

PRINT '@@C-03';
-- C-03: Turnos de matrícula del ciclo activo
SELECT
    ca.periodo,
    tm.numero_turno,
    tm.promedio_minimo,
    tm.promedio_maximo,
    tm.tope_creditos,
    FORMAT(tm.fecha_hora_inicio, 'dd/MM/yyyy HH:mm') AS inicio_turno,
    FORMAT(tm.fecha_hora_fin,    'dd/MM/yyyy HH:mm') AS fin_turno
FROM turno_matricula tm
    INNER JOIN ciclo_academico ca ON ca.ciclo_academico_id = tm.ciclo_academico_id
WHERE ca.estado = 'ACTIVO'
ORDER BY tm.numero_turno;
GO

PRINT '@@C-04';
-- C-04: Demanda insatisfecha agrupada por sección y curso
SELECT
    ca.periodo,
    c.codigo                        AS curso_codigo,
    c.nombre                        AS curso_nombre,
    s.codigo_seccion,
    di.motivo,
    COUNT(*)                        AS intentos_fallidos,
    s.vacantes_totales,
    s.vacantes_disponibles
FROM demanda_insatisfecha di
    INNER JOIN seccion s            ON s.seccion_id          = di.seccion_id
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
WHERE ca.periodo = '2026-2'
GROUP BY
    ca.periodo, c.codigo, c.nombre, s.codigo_seccion,
    di.motivo, s.vacantes_totales, s.vacantes_disponibles
ORDER BY intentos_fallidos DESC;
GO

PRINT '@@C-06';
-- C-06: Carga horaria de un docente en el ciclo activo
SELECT
    d.codigo                        AS docente_codigo,
    d.nombres + ' ' + d.apellidos   AS docente_nombre,
    c.codigo                        AS curso_codigo,
    s.codigo_seccion,
    CASE hs.dia_semana
        WHEN 1 THEN 'Lunes'    WHEN 2 THEN 'Martes'
        WHEN 3 THEN 'Miércoles'WHEN 4 THEN 'Jueves'
        WHEN 5 THEN 'Viernes'  WHEN 6 THEN 'Sábado'
    END                             AS dia,
    FORMAT(CAST(hs.hora_inicio AS DATETIME), 'HH:mm') AS hora_inicio,
    FORMAT(CAST(hs.hora_fin    AS DATETIME), 'HH:mm') AS hora_fin,
    hs.tipo_sesion,
    a.codigo                        AS aula
FROM docente d
    INNER JOIN seccion s            ON s.docente_id          = d.docente_id
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
    INNER JOIN horario_seccion hs   ON hs.seccion_id         = s.seccion_id
    INNER JOIN aula a               ON a.aula_id             = s.aula_id
WHERE ca.estado  = 'ACTIVO'
  AND d.codigo   = 'D-0101'
ORDER BY hs.dia_semana, hs.hora_inicio;
GO

PRINT '@@C-07';
-- C-07: Ampliaciones de vacantes de una sección
SELECT
    c.codigo                                    AS curso_codigo,
    s.codigo_seccion,
    us.correo_institucional                     AS solicitante,
    ua.correo_institucional                     AS aprobador,
    av.cantidad_solicitada,
    ISNULL(CAST(av.cantidad_aprobada AS VARCHAR),'—') AS cantidad_aprobada,
    av.motivo,
    av.estado,
    FORMAT(av.fecha_solicitud,  'dd/MM/yyyy HH:mm') AS fecha_solicitud,
    FORMAT(av.fecha_resolucion, 'dd/MM/yyyy HH:mm') AS fecha_resolucion
FROM ampliacion_vacantes av
    INNER JOIN seccion s    ON s.seccion_id          = av.seccion_id
    INNER JOIN curso c      ON c.curso_id            = s.curso_id
    INNER JOIN usuario us   ON us.usuario_id         = av.usuario_solicita_id
    LEFT  JOIN usuario ua   ON ua.usuario_id         = av.usuario_aprueba_id
WHERE c.codigo = 'SW609'
ORDER BY av.fecha_solicitud DESC;
GO

PRINT '@@C-09';
-- C-09: Ocupación de aulas en el ciclo activo
SELECT
    a.codigo                    AS aula,
    a.nombre                    AS nombre_aula,
    a.tipo,
    a.capacidad,
    CASE hs.dia_semana
        WHEN 1 THEN 'Lunes'    WHEN 2 THEN 'Martes'
        WHEN 3 THEN 'Miércoles'WHEN 4 THEN 'Jueves'
        WHEN 5 THEN 'Viernes'  WHEN 6 THEN 'Sábado'
    END                         AS dia,
    FORMAT(CAST(hs.hora_inicio AS DATETIME),'HH:mm') AS desde,
    FORMAT(CAST(hs.hora_fin    AS DATETIME),'HH:mm') AS hasta,
    c.codigo                    AS curso_ocupante,
    s.codigo_seccion
FROM aula a
    -- Solo las secciones del ciclo activo; las aulas sin uso aparecen con NULL
    LEFT JOIN (seccion s
               INNER JOIN ciclo_academico ca ON ca.ciclo_academico_id = s.ciclo_academico_id
                                            AND ca.estado            = 'ACTIVO')
                                    ON s.aula_id             = a.aula_id
    LEFT JOIN horario_seccion hs    ON hs.seccion_id         = s.seccion_id
    LEFT JOIN curso c               ON c.curso_id            = s.curso_id
WHERE a.facultad_id = 1
ORDER BY a.codigo, hs.dia_semana, hs.hora_inicio;
GO

PRINT '@@C-11';
-- C-11: Historial académico de un estudiante
SELECT
    ca.periodo,
    c.codigo            AS curso_codigo,
    c.nombre            AS curso_nombre,
    c.creditos,
    m.numero_matricula_curso AS vez_que_lo_lleva,
    m.nota_final,
    m.estado,
    d.nombres + ' ' + d.apellidos AS docente_seccion
FROM matricula m
    INNER JOIN seccion s            ON s.seccion_id          = m.seccion_id
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
    INNER JOIN docente d            ON d.docente_id          = s.docente_id
    INNER JOIN estudiante e         ON e.estudiante_id       = m.estudiante_id
WHERE e.codigo = '20191235B'
ORDER BY ca.fecha_inicio, c.nombre;
GO

PRINT '@@C-12';
-- C-12: Reservas y matrículas del estudiante en el ciclo activo
SELECT
    'RESERVA'           AS tipo,
    c.codigo            AS curso_codigo,
    s.codigo_seccion,
    rv.estado,
    FORMAT(rv.fecha_vencimiento, 'dd/MM/yyyy HH:mm') AS vencimiento,
    NULL                AS nota_final
FROM reserva_vacante rv
    INNER JOIN seccion s            ON s.seccion_id          = rv.seccion_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN estudiante e         ON e.estudiante_id       = rv.estudiante_id
WHERE e.codigo = '20191235B' AND ca.estado = 'ACTIVO'
UNION ALL
SELECT
    'MATRÍCULA'         AS tipo,
    c.codigo            AS curso_codigo,
    s.codigo_seccion,
    m.estado,
    NULL                AS vencimiento,
    m.nota_final
FROM matricula m
    INNER JOIN seccion s            ON s.seccion_id          = m.seccion_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN estudiante e         ON e.estudiante_id       = m.estudiante_id
WHERE e.codigo = '20191235B' AND ca.estado = 'ACTIVO'
ORDER BY tipo, curso_codigo;
GO

PRINT '@@C-13';
-- C-13: Cursos con más repeticiones
SELECT
    c.codigo                                        AS curso_codigo,
    c.nombre                                        AS curso_nombre,
    COUNT(CASE WHEN m.numero_matricula_curso = 2
               THEN 1 END)                          AS segunda_matricula,
    COUNT(CASE WHEN m.numero_matricula_curso = 3
               THEN 1 END)                          AS tercera_matricula,
    COUNT(CASE WHEN m.numero_matricula_curso = 4
               THEN 1 END)                          AS cuarta_matricula,
    COUNT(*)                                        AS total_repeticiones
FROM matricula m
    INNER JOIN seccion s ON s.seccion_id = m.seccion_id
    INNER JOIN curso c   ON c.curso_id   = s.curso_id
WHERE m.numero_matricula_curso >= 2
GROUP BY c.codigo, c.nombre
ORDER BY segunda_matricula DESC, tercera_matricula DESC;
GO

PRINT '@@C-16';
-- C-16: Panel de riesgo de una sección
SELECT
    e.codigo                        AS cod_estudiante,
    e.nombres + ' ' + e.apellidos   AS estudiante,
    e.estado_academico,
    ir.nota_promedio_parcial,
    ir.porcentaje_asistencia,
    ir.nivel_riesgo,
    FORMAT(ir.fecha_calculo, 'dd/MM/yyyy HH:mm') AS ultima_actualizacion,
    ISNULL(ar.motivo, '—')          AS alerta_motivo,
    ISNULL(ar.estado,  '—')         AS alerta_estado
FROM matricula m
    INNER JOIN estudiante e         ON e.estudiante_id       = m.estudiante_id
    LEFT  JOIN indicador_riesgo ir  ON ir.matricula_id       = m.matricula_id
    LEFT  JOIN alerta_riesgo ar     ON ar.matricula_id       = m.matricula_id
                                    AND ar.estado            = 'ACTIVA'
WHERE m.seccion_id = 1
ORDER BY CASE ir.nivel_riesgo WHEN 'ALTO' THEN 1 WHEN 'MEDIO' THEN 2
                               WHEN 'BAJO' THEN 3 ELSE 4 END,
         ir.nota_promedio_parcial ASC;
GO

PRINT '@@C-17';
-- C-17: Porcentaje de asistencia calculado
SELECT
    e.codigo                        AS cod_estudiante,
    e.nombres + ' ' + e.apellidos   AS estudiante,
    COUNT(*)                        AS total_sesiones,
    SUM(CASE WHEN a.estado IN ('PRESENTE','TARDANZA','JUSTIFICADO') THEN 1 ELSE 0 END) AS presencias,
    SUM(CASE WHEN a.estado = 'AUSENTE' THEN 1 ELSE 0 END) AS ausencias,
    CAST(
        100.0 *
        SUM(CASE WHEN a.estado IN ('PRESENTE','TARDANZA','JUSTIFICADO') THEN 1 ELSE 0 END) /
        NULLIF(COUNT(*), 0)
    AS DECIMAL(5,2))                AS pct_asistencia,
    CASE
        WHEN CAST(
            100.0 *
            SUM(CASE WHEN a.estado IN ('PRESENTE','TARDANZA','JUSTIFICADO') THEN 1 ELSE 0 END) /
            NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)) < 70 THEN 'RIESGO'
        ELSE 'OK'
    END                             AS estado_asistencia
FROM asistencia a
    INNER JOIN matricula m          ON m.matricula_id  = a.matricula_id
    INNER JOIN estudiante e         ON e.estudiante_id = m.estudiante_id
WHERE m.seccion_id = 1
GROUP BY e.codigo, e.nombres, e.apellidos
ORDER BY pct_asistencia ASC;
GO

PRINT '@@C-18';
-- C-18: Estadísticas de notas por evaluación
SELECT
    ev.nombre               AS evaluacion,
    FORMAT(ev.fecha, 'dd/MM/yyyy') AS fecha,
    ev.peso_porcentual,
    COUNT(cal.calificacion_id)  AS estudiantes_evaluados,
    MIN(cal.nota)               AS nota_minima,
    MAX(cal.nota)               AS nota_maxima,
    CAST(AVG(cal.nota) AS DECIMAL(4,2)) AS nota_promedio,
    COUNT(CASE WHEN cal.nota < 10.5 THEN 1 END) AS bajo_umbral
FROM evaluacion ev
    LEFT JOIN calificacion cal ON cal.evaluacion_id = ev.evaluacion_id
WHERE ev.seccion_id = 1
GROUP BY ev.evaluacion_id, ev.nombre, ev.fecha, ev.peso_porcentual
ORDER BY ev.fecha;
GO

PRINT '@@C-19';
-- C-19: Alertas activas de un tutor
SELECT
    d.nombres + ' ' + d.apellidos   AS tutor,
    e.codigo                        AS cod_estudiante,
    e.nombres + ' ' + e.apellidos   AS estudiante,
    c.codigo                        AS curso_codigo,
    s.codigo_seccion,
    ar.motivo,
    ir.nota_promedio_parcial,
    ir.porcentaje_asistencia,
    ir.nivel_riesgo,
    FORMAT(ar.fecha_generacion, 'dd/MM/yyyy HH:mm') AS fecha_alerta
FROM alerta_riesgo ar
    INNER JOIN matricula m          ON m.matricula_id       = ar.matricula_id
    INNER JOIN estudiante e         ON e.estudiante_id      = m.estudiante_id
    INNER JOIN seccion s            ON s.seccion_id         = m.seccion_id
    INNER JOIN curso c              ON c.curso_id           = s.curso_id
    LEFT  JOIN indicador_riesgo ir  ON ir.matricula_id      = m.matricula_id
    INNER JOIN docente d            ON d.docente_id         = ar.docente_id
WHERE ar.estado     = 'ACTIVA'
  AND ar.docente_id = 1
ORDER BY CASE ir.nivel_riesgo WHEN 'ALTO' THEN 1 WHEN 'MEDIO' THEN 2 ELSE 3 END,
         ar.fecha_generacion DESC;
GO

PRINT '@@C-20';
-- C-20: Resumen de tutorías por tutor y ciclo
SELECT
    d.codigo                        AS tutor_codigo,
    d.nombres + ' ' + d.apellidos   AS tutor,
    ca.periodo,
    COUNT(DISTINCT at2.asignacion_tutor_id)      AS estudiantes_asignados,
    COUNT(st.sesion_tutoria_id)                  AS total_sesiones,
    SUM(st.duracion_minutos)                     AS minutos_tutoria,
    COUNT(CASE WHEN st.compromisos IS NOT NULL
               THEN 1 END)                       AS sesiones_con_compromisos,
    AVG(st.duracion_minutos)                     AS duracion_promedio_min
FROM asignacion_tutor at2
    INNER JOIN docente d            ON d.docente_id          = at2.docente_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = at2.ciclo_academico_id
    LEFT  JOIN sesion_tutoria st    ON st.asignacion_tutor_id = at2.asignacion_tutor_id
WHERE ca.periodo = '2026-2'
GROUP BY d.codigo, d.nombres, d.apellidos, ca.periodo
ORDER BY total_sesiones DESC;
GO

/* ============================================================
   Ejecución de objetos programables y pruebas de disparadores
   ============================================================ */

-- ---------- Módulo 1 (Eustaquio) ----------
PRINT '@@C-05';
DECLARE @puede BIT, @msg VARCHAR(500);
EXEC sp_validar_prerrequisitos @estudiante_id = 1, @curso_id = 1,
     @puede_matricular = @puede OUTPUT, @mensaje = @msg OUTPUT;
SELECT 'Lucía -> SW609' AS caso, @puede AS puede_matricular, @msg AS mensaje;
EXEC sp_validar_prerrequisitos @estudiante_id = 12, @curso_id = 4,
     @puede_matricular = @puede OUTPUT, @mensaje = @msg OUTPUT;
SELECT 'Nicolás -> SW603' AS caso, @puede AS puede_matricular, @msg AS mensaje;
GO

PRINT '@@C-21';
EXEC sp_reporte_cursos_cuello_botella @plan_estudio_id = 1, @tasa_maxima = 70;
GO
PRINT '@@C-21-ERR';
BEGIN TRY
    EXEC sp_reporte_cursos_cuello_botella @plan_estudio_id = 99;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_numero, ERROR_MESSAGE() AS error_mensaje;
END CATCH;
GO

PRINT '@@C-22';
EXEC sp_reporte_malla_prerrequisitos @plan_estudio_id = 1;
GO

PRINT '@@T-01';
BEGIN TRY
    -- SW501 pasaría a exigir SW609: SW609 → SW604 → SW501 → SW609
    INSERT INTO prerrequisito (curso_id, curso_requisito_id) VALUES (2, 1);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_numero, ERROR_MESSAGE() AS error_mensaje;
END CATCH;
SELECT COUNT(*) AS relaciones_sw501_exige_sw609 FROM prerrequisito WHERE curso_id = 2 AND curso_requisito_id = 1;
GO

-- ---------- Módulo 2 (Gomez) ----------
PRINT '@@C-08';
SELECT TOP 6
    e.codigo,
    e.nombres + ' ' + e.apellidos                    AS estudiante,
    dbo.fn_creditos_matriculados(e.estudiante_id, 2) AS creditos_matriculados
FROM estudiante e
ORDER BY creditos_matriculados DESC, e.codigo;
GO

PRINT '@@C-10';
SELECT seccion_id, vacantes_totales, vacantes_disponibles FROM seccion WHERE seccion_id = 14;
EXEC sp_aprobar_ampliacion @ampliacion_vacantes_id = 2, @usuario_aprueba_id = 2, @cantidad_aprobada = 5;
SELECT seccion_id, vacantes_totales, vacantes_disponibles FROM seccion WHERE seccion_id = 14;
GO
PRINT '@@C-10-ERR';
INSERT INTO ampliacion_vacantes (seccion_id, usuario_solicita_id, cantidad_solicitada, motivo, estado, fecha_solicitud)
VALUES (3, 2, 10, 'Prueba: ampliación que excede el aforo del aula A101', 'PENDIENTE', '2026-07-25 10:00');
BEGIN TRY
    EXEC sp_aprobar_ampliacion @ampliacion_vacantes_id = 3, @usuario_aprueba_id = 2, @cantidad_aprobada = 10;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_numero, ERROR_MESSAGE() AS error_mensaje;
END CATCH;
SELECT ampliacion_vacantes_id, estado, cantidad_aprobada FROM ampliacion_vacantes WHERE ampliacion_vacantes_id = 3;
GO

PRINT '@@C-23';
EXEC sp_reporte_secciones_criticas @periodo = '2026-2', @minimo_intentos = 2;
GO
PRINT '@@C-23-ERR';
BEGIN TRY
    EXEC sp_reporte_secciones_criticas @periodo = '2030-1';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_numero, ERROR_MESSAGE() AS error_mensaje;
END CATCH;
GO

PRINT '@@C-24';
EXEC sp_reporte_carga_docente @periodo = '2026-2';
GO

PRINT '@@T-02';
BEGIN TRY
    UPDATE seccion SET vacantes_totales = 60 WHERE seccion_id = 1;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_numero, ERROR_MESSAGE() AS error_mensaje;
END CATCH;
SELECT seccion_id, vacantes_totales FROM seccion WHERE seccion_id = 1;
GO

PRINT '@@T-03';
SELECT auditoria_id, usuario_id, registro_afectado, operacion, detalle
FROM auditoria
WHERE tabla_afectada = 'ampliacion_vacantes' AND auditoria_id > 3
ORDER BY auditoria_id;
GO

-- ---------- Módulo 3 (Muñoz) ----------
PRINT '@@C-14';
DECLARE @reserva INT, @msg VARCHAR(500), @ok BIT;
-- Caso 1: Diego reserva y confirma SW502-A (sin prerrequisitos ni cruces)
EXEC sp_reservar_vacante @estudiante_id = 6, @seccion_id = 13, @fecha = '2026-07-22 09:00',
     @reserva_vacante_id = @reserva OUTPUT, @mensaje = @msg OUTPUT;
SELECT 'Diego: reserva SW502-A' AS paso, @reserva AS reserva_id, @msg AS mensaje;
EXEC sp_confirmar_matricula @reserva_vacante_id = @reserva, @usuario_registra_id = 11,
     @fecha = '2026-07-22 09:05', @resultado = @ok OUTPUT, @mensaje = @msg OUTPUT;
SELECT 'Diego: confirma SW502-A' AS paso, @ok AS resultado, @msg AS mensaje;
-- Caso 2: Nicolás intenta SW603-C sin haber aprobado SW502
EXEC sp_reservar_vacante @estudiante_id = 12, @seccion_id = 14, @fecha = '2026-07-23 09:20',
     @reserva_vacante_id = @reserva OUTPUT, @mensaje = @msg OUTPUT;
EXEC sp_confirmar_matricula @reserva_vacante_id = @reserva, @usuario_registra_id = 17,
     @fecha = '2026-07-23 09:25', @resultado = @ok OUTPUT, @mensaje = @msg OUTPUT;
SELECT 'Nicolás: confirma SW603-C' AS paso, @ok AS resultado, @msg AS mensaje;
-- Caso 3: Ximena reserva SW603-C y confirma 20 minutos después
EXEC sp_reservar_vacante @estudiante_id = 13, @seccion_id = 14, @fecha = '2026-07-21 10:00',
     @reserva_vacante_id = @reserva OUTPUT, @mensaje = @msg OUTPUT;
EXEC sp_confirmar_matricula @reserva_vacante_id = @reserva, @usuario_registra_id = 18,
     @fecha = '2026-07-21 10:20', @resultado = @ok OUTPUT, @mensaje = @msg OUTPUT;
SELECT 'Ximena: confirma tarde' AS paso, @ok AS resultado, @msg AS mensaje;
-- La reserva vencida se rechaza sin crear matrícula y la reserva conserva su estado
SELECT 'Ximena: estado tras el rechazo' AS paso, rv.estado AS estado_reserva,
       (SELECT COUNT(*) FROM matricula m WHERE m.reserva_vacante_id = rv.reserva_vacante_id) AS matriculas_creadas
FROM reserva_vacante rv WHERE rv.reserva_vacante_id = @reserva;
-- Caso 4: se intenta confirmar otra vez la reserva de Diego (ya CONFIRMADA)
SELECT @reserva = reserva_vacante_id FROM reserva_vacante WHERE estudiante_id = 6 AND seccion_id = 13;
EXEC sp_confirmar_matricula @reserva_vacante_id = @reserva, @usuario_registra_id = 11,
     @fecha = '2026-07-22 09:06', @resultado = @ok OUTPUT, @mensaje = @msg OUTPUT;
SELECT 'Diego: segunda confirmación' AS paso, @ok AS resultado, @msg AS mensaje;
GO

PRINT '@@T-04';
SELECT auditoria_id, usuario_id, registro_afectado, operacion, detalle
FROM auditoria
WHERE tabla_afectada = 'matricula' AND auditoria_id > 3
ORDER BY auditoria_id;
GO

PRINT '@@C-15';
SELECT TOP 6
    e.codigo,
    e.nombres + ' ' + e.apellidos              AS estudiante,
    e.promedio_ponderado                       AS pp_almacenado,
    dbo.fn_promedio_ponderado(e.estudiante_id) AS pp_calculado
FROM estudiante e
ORDER BY pp_calculado DESC;
GO

PRINT '@@C-25';
EXEC sp_reporte_cursos_repitencia @minimo_repitentes = 2;
GO
PRINT '@@C-25-ERR';
BEGIN TRY
    EXEC sp_reporte_cursos_repitencia @minimo_repitentes = 0;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_numero, ERROR_MESSAGE() AS error_mensaje;
END CATCH;
GO

PRINT '@@C-26';
SELECT seccion_id, vacantes_disponibles FROM seccion WHERE seccion_id IN (1, 13, 14);
EXEC sp_liberar_reservas_vencidas @fecha_corte = '2026-07-31 18:00';
SELECT seccion_id, vacantes_disponibles FROM seccion WHERE seccion_id IN (1, 13, 14);
GO

-- ---------- Módulo 4 (Paucar) ----------
PRINT '@@C-27';
EXEC sp_reporte_secciones_riesgo @periodo = '2026-2';
GO

PRINT '@@C-28';
EXEC sp_generar_alertas_riesgo @periodo = '2026-2';
GO

PRINT '@@T-05';
SELECT matricula_id, nota_promedio_parcial, porcentaje_asistencia, nivel_riesgo
FROM indicador_riesgo WHERE matricula_id = 38;
-- El docente registra el examen final de Camila (evaluación 12)
INSERT INTO calificacion (evaluacion_id, matricula_id, seccion_id, nota, fecha_registro)
SELECT v.evaluacion_id, v.matricula_id, ev.seccion_id, v.nota, v.fecha_registro
FROM (VALUES
(12, 38, 16.00, '2026-11-21 23:00')
) AS v (evaluacion_id, matricula_id, nota, fecha_registro)
    INNER JOIN evaluacion ev ON ev.evaluacion_id = v.evaluacion_id;
SELECT matricula_id, nota_promedio_parcial, porcentaje_asistencia, nivel_riesgo
FROM indicador_riesgo WHERE matricula_id = 38;
GO

PRINT '@@T-06';
SELECT matricula_id, nota_promedio_parcial, porcentaje_asistencia, nivel_riesgo
FROM indicador_riesgo WHERE matricula_id = 42;
-- Andrea (matrícula 42) aún no tenía indicador; se registran dos faltas
INSERT INTO asistencia (sesion_clase_id, matricula_id, seccion_id, estado)
SELECT v.sesion_clase_id, v.matricula_id, sc.seccion_id, v.estado
FROM (VALUES
(1, 42, 'AUSENTE'), (2, 42, 'AUSENTE'), (3, 42, 'PRESENTE')
) AS v (sesion_clase_id, matricula_id, estado)
    INNER JOIN sesion_clase sc ON sc.sesion_clase_id = v.sesion_clase_id;
SELECT matricula_id, nota_promedio_parcial, porcentaje_asistencia, nivel_riesgo
FROM indicador_riesgo WHERE matricula_id = 42;
GO

PRINT '@@FK-SECCION';
-- La calificación y la asistencia deben ser de una matrícula de la misma sección que la evaluación o sesión.
-- Camila (matrícula 38) está en SW604-A (sección 3); la evaluación 1 y la sesión 1 son de SW609-A (sección 1).
BEGIN TRY
    INSERT INTO calificacion (evaluacion_id, matricula_id, seccion_id, nota, fecha_registro)
    VALUES (1, 38, 1, 15.00, '2026-09-05 23:00');
    SELECT 'Nota con matrícula de otra sección' AS caso, 'ACEPTADA' AS resultado, '' AS detalle;
END TRY
BEGIN CATCH
    SELECT 'Nota con matrícula de otra sección' AS caso, 'RECHAZADA' AS resultado, ERROR_MESSAGE() AS detalle;
END CATCH;
BEGIN TRY
    INSERT INTO asistencia (sesion_clase_id, matricula_id, seccion_id, estado)
    VALUES (1, 38, 3, 'PRESENTE');
    SELECT 'Asistencia de otra sección' AS caso, 'ACEPTADA' AS resultado, '' AS detalle;
END TRY
BEGIN CATCH
    SELECT 'Asistencia de otra sección' AS caso, 'RECHAZADA' AS resultado, ERROR_MESSAGE() AS detalle;
END CATCH;
SELECT (SELECT COUNT(*) FROM calificacion c INNER JOIN evaluacion e ON e.evaluacion_id = c.evaluacion_id
                                           INNER JOIN matricula m  ON m.matricula_id  = c.matricula_id
        WHERE e.seccion_id <> m.seccion_id) AS calificaciones_inconsistentes,
       (SELECT COUNT(*) FROM asistencia a INNER JOIN sesion_clase s ON s.sesion_clase_id = a.sesion_clase_id
                                         INNER JOIN matricula m    ON m.matricula_id    = a.matricula_id
        WHERE s.seccion_id <> m.seccion_id) AS asistencias_inconsistentes;
GO
