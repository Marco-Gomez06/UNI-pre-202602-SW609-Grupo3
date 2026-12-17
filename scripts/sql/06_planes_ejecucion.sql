-- ============================================================
-- RutaAcademica — Análisis de planes de ejecución (Parte 6)
-- Una consulta por integrante, medida antes y después del índice
-- propuesto. Ejecutar DESPUÉS de 05_volumen.sql.
-- Lecturas lógicas: SET STATISTICS IO. Tiempo: SET STATISTICS TIME.
-- Plan: SET SHOWPLAN_TEXT (no ejecuta la consulta).
-- ============================================================

USE RutaAcademica;
GO
SET NOCOUNT ON;
GO

-- Deja la base sin los índices propuestos para medir la línea base
DROP INDEX IF EXISTS IX_demanda_insatisfecha_seccion_motivo ON demanda_insatisfecha;
DROP INDEX IF EXISTS NCCI_demanda_insatisfecha              ON demanda_insatisfecha;
DROP INDEX IF EXISTS IX_seccion_docente_ciclo               ON seccion;
DROP INDEX IF EXISTS IX_horario_seccion_seccion             ON horario_seccion;
DROP INDEX IF EXISTS IX_matricula_repitentes                ON matricula;
DROP INDEX IF EXISTS IX_matricula_seccion                   ON matricula;
DROP INDEX IF EXISTS IX_asistencia_matricula                ON asistencia;
GO

/* ============================================================
   P-01 (Eustaquio) — C-04 Demanda insatisfecha por sección
   ============================================================ */
PRINT '@@P-01 ANTES PLAN';
GO
SET SHOWPLAN_TEXT ON;
GO
SELECT ca.periodo, c.codigo AS curso_codigo, c.nombre AS curso_nombre, s.codigo_seccion,
       di.motivo, COUNT(*) AS intentos_fallidos, s.vacantes_totales, s.vacantes_disponibles
FROM demanda_insatisfecha di
    INNER JOIN seccion s            ON s.seccion_id          = di.seccion_id
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
WHERE ca.periodo = '2026-2'
GROUP BY ca.periodo, c.codigo, c.nombre, s.codigo_seccion, di.motivo, s.vacantes_totales, s.vacantes_disponibles
ORDER BY intentos_fallidos DESC;
GO
SET SHOWPLAN_TEXT OFF;
GO
PRINT '@@P-01 ANTES STATS';
SET STATISTICS IO, TIME ON;
SELECT COUNT(*) AS filas_resultado FROM (
SELECT ca.periodo, c.codigo AS curso_codigo, c.nombre AS curso_nombre, s.codigo_seccion,
       di.motivo, COUNT(*) AS intentos_fallidos, s.vacantes_totales, s.vacantes_disponibles
FROM demanda_insatisfecha di
    INNER JOIN seccion s            ON s.seccion_id          = di.seccion_id
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
WHERE ca.periodo = '2026-2'
GROUP BY ca.periodo, c.codigo, c.nombre, s.codigo_seccion, di.motivo, s.vacantes_totales, s.vacantes_disponibles
) q;
SET STATISTICS IO, TIME OFF;
GO

-- Intento 1: índice de filas sobre la clave de unión y el motivo.
-- Casi todas las filas del ciclo califican, así que el optimizador cambia
-- el recorrido único por una búsqueda por cada sección: lee MÁS páginas.
CREATE NONCLUSTERED INDEX IX_demanda_insatisfecha_seccion_motivo
    ON demanda_insatisfecha (seccion_id, motivo);
GO
PRINT '@@P-01 INTENTO1 STATS';
SET STATISTICS IO, TIME ON;
SELECT COUNT(*) AS filas_resultado FROM (
SELECT ca.periodo, c.codigo AS curso_codigo, c.nombre AS curso_nombre, s.codigo_seccion,
       di.motivo, COUNT(*) AS intentos_fallidos, s.vacantes_totales, s.vacantes_disponibles
FROM demanda_insatisfecha di
    INNER JOIN seccion s            ON s.seccion_id          = di.seccion_id
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
WHERE ca.periodo = '2026-2'
GROUP BY ca.periodo, c.codigo, c.nombre, s.codigo_seccion, di.motivo, s.vacantes_totales, s.vacantes_disponibles
) q;
SET STATISTICS IO, TIME OFF;
GO
DROP INDEX IX_demanda_insatisfecha_seccion_motivo ON demanda_insatisfecha;
GO

-- Propuesta final: índice columnar no agrupado. La consulta agrega casi
-- toda la tabla; el formato columnar comprime las dos columnas usadas y
-- habilita el modo por lotes (batch mode) en la unión y la agregación.
CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_demanda_insatisfecha
    ON demanda_insatisfecha (seccion_id, motivo);
GO

PRINT '@@P-01 DESPUES PLAN';
GO
SET SHOWPLAN_TEXT ON;
GO
SELECT ca.periodo, c.codigo AS curso_codigo, c.nombre AS curso_nombre, s.codigo_seccion,
       di.motivo, COUNT(*) AS intentos_fallidos, s.vacantes_totales, s.vacantes_disponibles
FROM demanda_insatisfecha di
    INNER JOIN seccion s            ON s.seccion_id          = di.seccion_id
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
WHERE ca.periodo = '2026-2'
GROUP BY ca.periodo, c.codigo, c.nombre, s.codigo_seccion, di.motivo, s.vacantes_totales, s.vacantes_disponibles
ORDER BY intentos_fallidos DESC;
GO
SET SHOWPLAN_TEXT OFF;
GO
PRINT '@@P-01 DESPUES STATS';
SET STATISTICS IO, TIME ON;
SELECT COUNT(*) AS filas_resultado FROM (
SELECT ca.periodo, c.codigo AS curso_codigo, c.nombre AS curso_nombre, s.codigo_seccion,
       di.motivo, COUNT(*) AS intentos_fallidos, s.vacantes_totales, s.vacantes_disponibles
FROM demanda_insatisfecha di
    INNER JOIN seccion s            ON s.seccion_id          = di.seccion_id
    INNER JOIN curso c              ON c.curso_id            = s.curso_id
    INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
WHERE ca.periodo = '2026-2'
GROUP BY ca.periodo, c.codigo, c.nombre, s.codigo_seccion, di.motivo, s.vacantes_totales, s.vacantes_disponibles
) q;
SET STATISTICS IO, TIME OFF;
GO

/* ============================================================
   P-02 (Gomez) — C-24 sp_reporte_carga_docente
   El cursor recorre cada docente y, por cada uno, consulta seccion
   y horario_seccion: sin índice, cada vuelta recorre ambas tablas.
   ============================================================ */
PRINT '@@P-02 ANTES PLAN';
GO
SET SHOWPLAN_TEXT ON;
GO
DECLARE @docente_id INT = 1, @ciclo_id INT = 2, @cruces INT;
SELECT @cruces = COUNT(*)
FROM horario_seccion h1
    INNER JOIN seccion s1 ON s1.seccion_id = h1.seccion_id
    INNER JOIN horario_seccion h2 ON h2.dia_semana = h1.dia_semana
                                 AND h2.horario_seccion_id > h1.horario_seccion_id
                                 AND h2.hora_inicio < h1.hora_fin
                                 AND h1.hora_inicio < h2.hora_fin
    INNER JOIN seccion s2 ON s2.seccion_id = h2.seccion_id
WHERE s1.docente_id = @docente_id AND s2.docente_id = @docente_id
  AND s1.ciclo_academico_id = @ciclo_id AND s2.ciclo_academico_id = @ciclo_id
  AND s1.seccion_id <> s2.seccion_id;
GO
SET SHOWPLAN_TEXT OFF;
GO
PRINT '@@P-02 ANTES STATS';
SET STATISTICS IO, TIME ON;
EXEC sp_reporte_carga_docente @periodo = '2026-2';
SET STATISTICS IO, TIME OFF;
GO

-- Índices propuestos: secciones de un docente en un ciclo y bloques de una sección
CREATE NONCLUSTERED INDEX IX_seccion_docente_ciclo
    ON seccion (docente_id, ciclo_academico_id);
CREATE NONCLUSTERED INDEX IX_horario_seccion_seccion
    ON horario_seccion (seccion_id)
    INCLUDE (dia_semana, hora_inicio, hora_fin, tipo_sesion);
GO

PRINT '@@P-02 DESPUES PLAN';
GO
SET SHOWPLAN_TEXT ON;
GO
DECLARE @docente_id INT = 1, @ciclo_id INT = 2, @cruces INT;
SELECT @cruces = COUNT(*)
FROM horario_seccion h1
    INNER JOIN seccion s1 ON s1.seccion_id = h1.seccion_id
    INNER JOIN horario_seccion h2 ON h2.dia_semana = h1.dia_semana
                                 AND h2.horario_seccion_id > h1.horario_seccion_id
                                 AND h2.hora_inicio < h1.hora_fin
                                 AND h1.hora_inicio < h2.hora_fin
    INNER JOIN seccion s2 ON s2.seccion_id = h2.seccion_id
WHERE s1.docente_id = @docente_id AND s2.docente_id = @docente_id
  AND s1.ciclo_academico_id = @ciclo_id AND s2.ciclo_academico_id = @ciclo_id
  AND s1.seccion_id <> s2.seccion_id;
GO
SET SHOWPLAN_TEXT OFF;
GO
PRINT '@@P-02 DESPUES STATS';
SET STATISTICS IO, TIME ON;
EXEC sp_reporte_carga_docente @periodo = '2026-2';
SET STATISTICS IO, TIME OFF;
GO

/* ============================================================
   P-03 (Muñoz) — C-13 Cursos con más repeticiones
   Solo interesan las matrículas con numero_matricula_curso >= 2,
   que son una fracción mínima de la tabla.
   ============================================================ */
PRINT '@@P-03 ANTES PLAN';
GO
SET SHOWPLAN_TEXT ON;
GO
SELECT c.codigo, c.nombre,
       COUNT(CASE WHEN m.numero_matricula_curso = 2 THEN 1 END) AS segunda_matricula,
       COUNT(CASE WHEN m.numero_matricula_curso = 3 THEN 1 END) AS tercera_matricula,
       COUNT(CASE WHEN m.numero_matricula_curso = 4 THEN 1 END) AS cuarta_matricula,
       COUNT(*) AS total_repeticiones
FROM matricula m
    INNER JOIN seccion s ON s.seccion_id = m.seccion_id
    INNER JOIN curso c   ON c.curso_id   = s.curso_id
WHERE m.numero_matricula_curso >= 2
GROUP BY c.codigo, c.nombre
ORDER BY segunda_matricula DESC, tercera_matricula DESC;
GO
SET SHOWPLAN_TEXT OFF;
GO
PRINT '@@P-03 ANTES STATS';
SET STATISTICS IO, TIME ON;
SELECT c.codigo, c.nombre,
       COUNT(CASE WHEN m.numero_matricula_curso = 2 THEN 1 END) AS segunda_matricula,
       COUNT(CASE WHEN m.numero_matricula_curso = 3 THEN 1 END) AS tercera_matricula,
       COUNT(CASE WHEN m.numero_matricula_curso = 4 THEN 1 END) AS cuarta_matricula,
       COUNT(*) AS total_repeticiones
FROM matricula m
    INNER JOIN seccion s ON s.seccion_id = m.seccion_id
    INNER JOIN curso c   ON c.curso_id   = s.curso_id
WHERE m.numero_matricula_curso >= 2
GROUP BY c.codigo, c.nombre
ORDER BY segunda_matricula DESC, tercera_matricula DESC;
SET STATISTICS IO, TIME OFF;
GO

-- Índice filtrado propuesto: solo guarda las matrículas de repitentes
CREATE NONCLUSTERED INDEX IX_matricula_repitentes
    ON matricula (seccion_id)
    INCLUDE (estudiante_id, numero_matricula_curso, estado)
    WHERE numero_matricula_curso >= 2;
GO

PRINT '@@P-03 DESPUES PLAN';
GO
SET SHOWPLAN_TEXT ON;
GO
SELECT c.codigo, c.nombre,
       COUNT(CASE WHEN m.numero_matricula_curso = 2 THEN 1 END) AS segunda_matricula,
       COUNT(CASE WHEN m.numero_matricula_curso = 3 THEN 1 END) AS tercera_matricula,
       COUNT(CASE WHEN m.numero_matricula_curso = 4 THEN 1 END) AS cuarta_matricula,
       COUNT(*) AS total_repeticiones
FROM matricula m
    INNER JOIN seccion s ON s.seccion_id = m.seccion_id
    INNER JOIN curso c   ON c.curso_id   = s.curso_id
WHERE m.numero_matricula_curso >= 2
GROUP BY c.codigo, c.nombre
ORDER BY segunda_matricula DESC, tercera_matricula DESC;
GO
SET SHOWPLAN_TEXT OFF;
GO
PRINT '@@P-03 DESPUES STATS';
SET STATISTICS IO, TIME ON;
SELECT c.codigo, c.nombre,
       COUNT(CASE WHEN m.numero_matricula_curso = 2 THEN 1 END) AS segunda_matricula,
       COUNT(CASE WHEN m.numero_matricula_curso = 3 THEN 1 END) AS tercera_matricula,
       COUNT(CASE WHEN m.numero_matricula_curso = 4 THEN 1 END) AS cuarta_matricula,
       COUNT(*) AS total_repeticiones
FROM matricula m
    INNER JOIN seccion s ON s.seccion_id = m.seccion_id
    INNER JOIN curso c   ON c.curso_id   = s.curso_id
WHERE m.numero_matricula_curso >= 2
GROUP BY c.codigo, c.nombre
ORDER BY segunda_matricula DESC, tercera_matricula DESC;
SET STATISTICS IO, TIME OFF;
GO

/* ============================================================
   P-04 (Paucar) — C-17 Porcentaje de asistencia de una sección
   ============================================================ */
PRINT '@@P-04 ANTES PLAN';
GO
SET SHOWPLAN_TEXT ON;
GO
SELECT e.codigo, e.nombres + ' ' + e.apellidos AS estudiante, COUNT(*) AS total_sesiones,
       SUM(CASE WHEN a.estado IN ('PRESENTE','TARDANZA','JUSTIFICADO') THEN 1 ELSE 0 END) AS presencias,
       SUM(CASE WHEN a.estado = 'AUSENTE' THEN 1 ELSE 0 END) AS ausencias
FROM asistencia a
    INNER JOIN matricula m     ON m.matricula_id     = a.matricula_id
    INNER JOIN estudiante e    ON e.estudiante_id    = m.estudiante_id
WHERE m.seccion_id = 1
GROUP BY e.codigo, e.nombres, e.apellidos;
GO
SET SHOWPLAN_TEXT OFF;
GO
PRINT '@@P-04 ANTES STATS';
SET STATISTICS IO, TIME ON;
SELECT e.codigo, e.nombres + ' ' + e.apellidos AS estudiante, COUNT(*) AS total_sesiones,
       SUM(CASE WHEN a.estado IN ('PRESENTE','TARDANZA','JUSTIFICADO') THEN 1 ELSE 0 END) AS presencias,
       SUM(CASE WHEN a.estado = 'AUSENTE' THEN 1 ELSE 0 END) AS ausencias
FROM asistencia a
    INNER JOIN matricula m     ON m.matricula_id     = a.matricula_id
    INNER JOIN estudiante e    ON e.estudiante_id    = m.estudiante_id
WHERE m.seccion_id = 1
GROUP BY e.codigo, e.nombres, e.apellidos;
SET STATISTICS IO, TIME OFF;
GO

-- Índices propuestos: matrículas de una sección y asistencias de una matrícula
CREATE NONCLUSTERED INDEX IX_matricula_seccion
    ON matricula (seccion_id)
    INCLUDE (estudiante_id, estado);
CREATE NONCLUSTERED INDEX IX_asistencia_matricula
    ON asistencia (matricula_id)
    INCLUDE (estado);
GO

PRINT '@@P-04 DESPUES PLAN';
GO
SET SHOWPLAN_TEXT ON;
GO
SELECT e.codigo, e.nombres + ' ' + e.apellidos AS estudiante, COUNT(*) AS total_sesiones,
       SUM(CASE WHEN a.estado IN ('PRESENTE','TARDANZA','JUSTIFICADO') THEN 1 ELSE 0 END) AS presencias,
       SUM(CASE WHEN a.estado = 'AUSENTE' THEN 1 ELSE 0 END) AS ausencias
FROM asistencia a
    INNER JOIN matricula m     ON m.matricula_id     = a.matricula_id
    INNER JOIN estudiante e    ON e.estudiante_id    = m.estudiante_id
WHERE m.seccion_id = 1
GROUP BY e.codigo, e.nombres, e.apellidos;
GO
SET SHOWPLAN_TEXT OFF;
GO
PRINT '@@P-04 DESPUES STATS';
SET STATISTICS IO, TIME ON;
SELECT e.codigo, e.nombres + ' ' + e.apellidos AS estudiante, COUNT(*) AS total_sesiones,
       SUM(CASE WHEN a.estado IN ('PRESENTE','TARDANZA','JUSTIFICADO') THEN 1 ELSE 0 END) AS presencias,
       SUM(CASE WHEN a.estado = 'AUSENTE' THEN 1 ELSE 0 END) AS ausencias
FROM asistencia a
    INNER JOIN matricula m     ON m.matricula_id     = a.matricula_id
    INNER JOIN estudiante e    ON e.estudiante_id    = m.estudiante_id
WHERE m.seccion_id = 1
GROUP BY e.codigo, e.nombres, e.apellidos;
SET STATISTICS IO, TIME OFF;
GO
