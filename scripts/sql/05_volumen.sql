-- ============================================================
-- RutaAcademica — Carga de volumen para medir rendimiento (Parte 5)
-- Genera datos sintéticos para que los planes de ejecución reflejen
-- un tamaño realista (miles de estudiantes y cientos de miles de
-- asistencias). Los cupos de las secciones sintéticas no se respetan:
-- el objetivo es medir lecturas, no simular una matrícula real.
-- Ejecutar DESPUÉS de 04_consultas_y_pruebas.sql.
-- ============================================================

USE RutaAcademica;
GO
SET NOCOUNT ON;
GO

-- Los disparadores de bitácora y de riesgo se desactivan durante la carga masiva
DISABLE TRIGGER trg_matricula_historico            ON matricula;
DISABLE TRIGGER trg_asistencia_recalcular_riesgo   ON asistencia;
DISABLE TRIGGER trg_calificacion_recalcular_riesgo ON calificacion;
GO

-- Tabla auxiliar de números 1..20000
DROP TABLE IF EXISTS #n;
SELECT TOP (20000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS k
INTO #n
FROM sys.all_objects a CROSS JOIN sys.all_objects b;

-- 40 docentes
INSERT INTO usuario (correo_institucional, contrasena_hash, rol, activo)
SELECT CONCAT('vol.docente', k, '@uni.edu.pe'), 'hash', 'DOCENTE', 1 FROM #n WHERE k <= 40;

INSERT INTO docente (usuario_id, facultad_id, codigo, nombres, apellidos, regimen_dedicacion, categoria)
SELECT u.usuario_id, 1, CONCAT('V-D', n.k), 'Docente', CONCAT('Volumen ', n.k),
       CASE WHEN n.k % 3 = 0 THEN 'TIEMPO_PARCIAL' ELSE 'TIEMPO_COMPLETO' END, 'ASOCIADO'
FROM #n n
    INNER JOIN usuario u ON u.correo_institucional = CONCAT('vol.docente', n.k, '@uni.edu.pe')
WHERE n.k <= 40;

-- 6000 estudiantes
INSERT INTO usuario (correo_institucional, contrasena_hash, rol, activo)
SELECT CONCAT('vol.est', k, '@uni.edu.pe'), 'hash', 'ESTUDIANTE', 1 FROM #n WHERE k <= 6000;

INSERT INTO estudiante (usuario_id, plan_estudio_id, codigo, nombres, apellidos,
                        ciclo_actual, promedio_ponderado, estado_academico)
SELECT u.usuario_id, 1, CONCAT('V', RIGHT(CONCAT('000000', n.k), 6)), 'Estudiante',
       CONCAT('Volumen ', n.k), 1 + n.k % 10,
       CAST(5 + (n.k * 37 % 1500) / 100.0 AS DECIMAL(4,2)), 'REGULAR'
FROM #n n
    INNER JOIN usuario u ON u.correo_institucional = CONCAT('vol.est', n.k, '@uni.edu.pe')
WHERE n.k <= 6000;

-- 10 secciones por curso y ciclo (3 ciclos x 10 cursos x 10 = 300 secciones)
INSERT INTO seccion (curso_id, ciclo_academico_id, docente_id, aula_id, codigo_seccion,
                     vacantes_totales, vacantes_disponibles, modalidad)
SELECT c.curso_id, ca.ciclo_academico_id,
       d.docente_id,
       1 + (c.curso_id + n.k) % 4,
       CONCAT('V', n.k), 30,
       CASE WHEN ca.estado = 'ACTIVO' THEN 5 ELSE 0 END,
       'PRESENCIAL'
FROM curso c
    CROSS JOIN ciclo_academico ca
    CROSS JOIN #n n
    INNER JOIN docente d ON d.codigo = CONCAT('V-D', 1 + (c.curso_id * 10 + n.k) % 40)
WHERE n.k <= 10;

-- Dos bloques horarios por sección sintética
INSERT INTO horario_seccion (seccion_id, dia_semana, hora_inicio, hora_fin, tipo_sesion)
SELECT s.seccion_id, 1 + b.k_dia % 6,
       CAST(DATEADD(HOUR, 8 + 2 * (s.seccion_id % 6), '19000101') AS TIME),
       CAST(DATEADD(HOUR, 10 + 2 * (s.seccion_id % 6), '19000101') AS TIME),
       CASE b.k_dia - s.seccion_id WHEN 0 THEN 'TEORIA' ELSE 'PRACTICA' END
FROM seccion s
    CROSS APPLY (VALUES (s.seccion_id), (s.seccion_id + 2)) AS b(k_dia)
WHERE s.codigo_seccion LIKE 'V%';

-- Matrículas: cada estudiante sintético lleva 5 cursos distintos por ciclo (90 000 filas)
INSERT INTO matricula (estudiante_id, seccion_id, reserva_vacante_id, usuario_registra_id,
                       tipo_registro, numero_matricula_curso, estado, nota_final, fecha_matricula)
SELECT e.estudiante_id, s.seccion_id, NULL, e.usuario_id, 'REGULAR', 1,
       CASE WHEN ca.estado = 'ACTIVO' THEN 'MATRICULADO'
            WHEN (e.estudiante_id * 7 + j.j) % 5 = 0 THEN 'DESAPROBADO'
            ELSE 'APROBADO' END,
       CASE WHEN ca.estado = 'ACTIVO' THEN NULL
            WHEN (e.estudiante_id * 7 + j.j) % 5 = 0 THEN CAST(4 + (e.estudiante_id + j.j) % 6 AS DECIMAL(4,2))
            ELSE CAST(11 + (e.estudiante_id + j.j) % 9 AS DECIMAL(4,2)) END,
       ca.fecha_inicio_matricula
FROM estudiante e
    CROSS JOIN ciclo_academico ca
    CROSS JOIN (VALUES (0), (1), (2), (3), (4)) AS j(j)
    INNER JOIN seccion s ON s.curso_id = 1 + (e.estudiante_id + j.j) % 10
                        AND s.ciclo_academico_id = ca.ciclo_academico_id
                        AND s.codigo_seccion = CONCAT('V', 1 + e.estudiante_id % 10)
WHERE e.codigo LIKE 'V%';

-- 8 sesiones de clase por sección sintética del ciclo activo
INSERT INTO sesion_clase (seccion_id, fecha, tema)
SELECT s.seccion_id, DATEADD(DAY, 7 * n.k, '2026-08-11'), CONCAT('Sesión ', n.k)
FROM seccion s
    INNER JOIN ciclo_academico ca ON ca.ciclo_academico_id = s.ciclo_academico_id AND ca.estado = 'ACTIVO'
    CROSS JOIN #n n
WHERE s.codigo_seccion LIKE 'V%' AND n.k <= 8;

-- Asistencia de cada matrícula sintética del ciclo activo a cada sesión (~240 000 filas)
INSERT INTO asistencia (sesion_clase_id, matricula_id, seccion_id, estado)
SELECT sc.sesion_clase_id, m.matricula_id, m.seccion_id,
       CASE WHEN (m.matricula_id + sc.sesion_clase_id) % 7 = 0 THEN 'AUSENTE'
            WHEN (m.matricula_id + sc.sesion_clase_id) % 11 = 0 THEN 'TARDANZA'
            ELSE 'PRESENTE' END
FROM matricula m
    INNER JOIN seccion s       ON s.seccion_id = m.seccion_id AND s.codigo_seccion LIKE 'V%'
    INNER JOIN sesion_clase sc ON sc.seccion_id = s.seccion_id
WHERE m.estado = 'MATRICULADO';

-- 20 000 intentos de matrícula sin vacante en el ciclo activo
INSERT INTO demanda_insatisfecha (seccion_id, estudiante_id, fecha_intento, motivo)
SELECT s.seccion_id, e.estudiante_id,
       DATEADD(MINUTE, n.k % 600, '2026-07-21 08:00'),
       CASE WHEN n.k % 9 = 0 THEN 'RESERVA_VENCIDA' ELSE 'SIN_VACANTES' END
FROM #n n
    INNER JOIN estudiante e ON e.codigo = CONCAT('V', RIGHT(CONCAT('000000', 1 + n.k % 6000), 6))
    INNER JOIN seccion s    ON s.ciclo_academico_id = 2
                           AND s.curso_id = 1 + n.k % 10
                           AND s.codigo_seccion = CONCAT('V', 1 + n.k % 10);

DROP TABLE #n;
GO

ENABLE TRIGGER trg_matricula_historico            ON matricula;
ENABLE TRIGGER trg_asistencia_recalcular_riesgo   ON asistencia;
ENABLE TRIGGER trg_calificacion_recalcular_riesgo ON calificacion;
GO

UPDATE STATISTICS matricula;
UPDATE STATISTICS asistencia;
UPDATE STATISTICS demanda_insatisfecha;
UPDATE STATISTICS seccion;
GO

SELECT 'estudiante' AS tabla, COUNT(*) AS filas FROM estudiante
UNION ALL SELECT 'seccion',              COUNT(*) FROM seccion
UNION ALL SELECT 'matricula',            COUNT(*) FROM matricula
UNION ALL SELECT 'sesion_clase',         COUNT(*) FROM sesion_clase
UNION ALL SELECT 'asistencia',           COUNT(*) FROM asistencia
UNION ALL SELECT 'demanda_insatisfecha', COUNT(*) FROM demanda_insatisfecha;
GO
