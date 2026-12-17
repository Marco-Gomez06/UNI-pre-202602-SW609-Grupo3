-- ============================================================
-- Prueba de concurrencia: verificación del estado final
-- ============================================================
USE RutaAcademica;
GO
SET NOCOUNT ON;
SELECT 'CONFIRMAR' AS escenario, rv.reserva_vacante_id, rv.estado AS estado_reserva,
       (SELECT COUNT(*) FROM matricula m WHERE m.reserva_vacante_id = rv.reserva_vacante_id) AS matriculas_creadas
FROM reserva_vacante rv
WHERE rv.estudiante_id = 9 AND rv.seccion_id = 13 AND rv.fecha_reserva = '2026-07-22 10:00';

SELECT 'RESERVAR' AS escenario, s.vacantes_disponibles,
       (SELECT COUNT(*) FROM reserva_vacante rv WHERE rv.seccion_id = 4 AND rv.fecha_reserva = '2026-07-22 10:00') AS reservas_creadas,
       (SELECT COUNT(*) FROM demanda_insatisfecha d WHERE d.seccion_id = 4 AND d.fecha_intento = '2026-07-22 10:00') AS demanda_registrada
FROM seccion s WHERE s.seccion_id = 4;
GO
