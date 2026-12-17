-- ============================================================
-- Prueba de concurrencia: preparación (se ejecuta al final, después de 06)
-- Escenario CONFIRMAR: Andrea (estudiante 9) reserva SW502-A (sección 13) y dos
--   sesiones intentan confirmar la misma reserva al mismo tiempo.
-- Escenario RESERVAR: SW501-A (sección 4) se deja con una sola vacante y dos
--   estudiantes, Fernanda (11) y Renata (15), compiten por ella al mismo tiempo.
-- La base se reconstruye con 00_reset.sql en cada ejecución completa.
-- ============================================================
USE RutaAcademica;
GO
SET NOCOUNT ON;
DECLARE @reserva INT, @msg VARCHAR(500);
EXEC sp_reservar_vacante @estudiante_id = 9, @seccion_id = 13, @fecha = '2026-07-22 10:00',
     @reserva_vacante_id = @reserva OUTPUT, @mensaje = @msg OUTPUT;
SELECT 'Preparación' AS paso, @reserva AS reserva_andrea, @msg AS mensaje;

UPDATE seccion SET vacantes_disponibles = 1 WHERE seccion_id = 4;
SELECT 'Preparación' AS paso, seccion_id, vacantes_disponibles FROM seccion WHERE seccion_id = 4;
GO
