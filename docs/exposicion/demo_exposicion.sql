-- ============================================================
-- RutaAcademica — Demostraciones en vivo de la exposición del TF1
-- Abrir en SSMS conectado a .\SQLEXPRESS. Para cada demo: seleccionar SOLO su bloque y pulsar F5.
-- Ninguna demo deja cambios: las reglas rechazan la operación y no se guarda nada,
-- así que se pueden repetir en los ensayos.
-- Requisito: la base cargada con scripts\sql\ejecutar_todo.ps1 (ver el guion).
-- ============================================================
USE RutaAcademica;
GO

-- ---------- Demo 1 (Eustaquio) · T-01: prerrequisitos circulares ----------
-- Cadena actual: SW501 -> SW604 -> SW609. Intentamos que SW501 exija SW609.
BEGIN TRY
    INSERT INTO prerrequisito (curso_id, curso_requisito_id) VALUES (2, 1);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_numero, ERROR_MESSAGE() AS error_mensaje;
END CATCH;
SELECT COUNT(*) AS relaciones_guardadas FROM prerrequisito WHERE curso_id = 2 AND curso_requisito_id = 1;
GO

-- ---------- Demo 2 (Gomez) · T-02: vacantes dentro del aforo del aula ----------
-- La sección 1 está en un aula de 40 asientos. Intentamos subirla a 60 vacantes.
BEGIN TRY
    UPDATE seccion SET vacantes_totales = 60 WHERE seccion_id = 1;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error_numero, ERROR_MESSAGE() AS error_mensaje;
END CATCH;
SELECT s.seccion_id, s.vacantes_totales, a.codigo AS aula, a.capacidad
FROM seccion s INNER JOIN aula a ON a.aula_id = s.aula_id
WHERE s.seccion_id = 1;
GO

-- ---------- Demo 4 (Paucar) · FK compuestas: nota y asistencia de otra sección ----------
-- Camila (matrícula 38) está en SW604-A; la evaluación 1 y la sesión 1 son de SW609-A.
BEGIN TRY
    INSERT INTO calificacion (evaluacion_id, matricula_id, seccion_id, nota, fecha_registro)
    VALUES (1, 38, 1, 15.00, GETDATE());
END TRY
BEGIN CATCH
    SELECT 'Nota de otra sección' AS caso, ERROR_MESSAGE() AS resultado;
END CATCH;
BEGIN TRY
    INSERT INTO asistencia (sesion_clase_id, matricula_id, seccion_id, estado)
    VALUES (1, 38, (SELECT seccion_id FROM matricula WHERE matricula_id = 38), 'PRESENTE');
END TRY
BEGIN CATCH
    SELECT 'Asistencia de otra sección' AS caso, ERROR_MESSAGE() AS resultado;
END CATCH;
-- Panel de riesgo de la sección SW609-A (vista que alimentan T-05 y T-06)
SELECT m.matricula_id, e.nombres + ' ' + e.apellidos AS estudiante,
       ir.nota_promedio_parcial, ir.porcentaje_asistencia, ir.nivel_riesgo
FROM matricula m
    INNER JOIN estudiante e ON e.estudiante_id = m.estudiante_id
    LEFT JOIN indicador_riesgo ir ON ir.matricula_id = m.matricula_id
WHERE m.seccion_id = 1
ORDER BY CASE ir.nivel_riesgo WHEN 'ALTO' THEN 1 WHEN 'MEDIO' THEN 2 WHEN 'BAJO' THEN 3 ELSE 4 END;
GO
