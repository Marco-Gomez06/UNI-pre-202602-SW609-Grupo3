-- Evidencia: las FK compuestas impiden notas y asistencias de una matrícula de otra sección
-- Camila (matrícula 38) está en SW604-A; la evaluación 1 y la sesión 1 son de SW609-A
USE RutaAcademica;
GO
INSERT INTO calificacion (evaluacion_id, matricula_id, seccion_id, nota, fecha_registro)
VALUES (1, 38, 1, 15.00, GETDATE());
GO
INSERT INTO asistencia (sesion_clase_id, matricula_id, seccion_id, estado)
VALUES (1, 38, (SELECT seccion_id FROM matricula WHERE matricula_id = 38), 'PRESENTE');
GO
SELECT
    (SELECT COUNT(*) FROM calificacion c INNER JOIN matricula m ON m.matricula_id = c.matricula_id
        INNER JOIN evaluacion e ON e.evaluacion_id = c.evaluacion_id
     WHERE m.seccion_id <> e.seccion_id) AS calificaciones_inconsistentes,
    (SELECT COUNT(*) FROM asistencia a INNER JOIN matricula m ON m.matricula_id = a.matricula_id
        INNER JOIN sesion_clase s ON s.sesion_clase_id = a.sesion_clase_id
     WHERE m.seccion_id <> s.seccion_id) AS asistencias_inconsistentes;
GO
