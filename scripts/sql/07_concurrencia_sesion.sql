-- ============================================================
-- Prueba de concurrencia: una sesión. Se ejecuta en dos procesos sqlcmd en paralelo.
-- Variables: ESCENARIO = CONFIRMAR | RESERVAR, ROL = A | B
-- La sesión A abre una transacción externa, ejecuta el procedimiento y mantiene
-- los bloqueos 5 segundos; la sesión B arranca 1 segundo después.
-- ============================================================
USE RutaAcademica;
GO
SET NOCOUNT ON;
DECLARE @escenario VARCHAR(10) = '$(ESCENARIO)', @rol CHAR(1) = '$(ROL)';
DECLARE @reserva INT, @msg VARCHAR(500), @ok BIT, @inicio DATETIME2(3), @fin DATETIME2(3);
DECLARE @estudiante INT = CASE @rol WHEN 'A' THEN 11 ELSE 15 END;

IF @rol = 'B' WAITFOR DELAY '00:00:01';
SET @inicio = SYSDATETIME();

IF @escenario = 'CONFIRMAR'
BEGIN
    SELECT @reserva = reserva_vacante_id FROM reserva_vacante
    WHERE estudiante_id = 9 AND seccion_id = 13 AND fecha_reserva = '2026-07-22 10:00';
    IF @rol = 'A' BEGIN TRANSACTION;
    EXEC sp_confirmar_matricula @reserva_vacante_id = @reserva, @usuario_registra_id = 11,
         @fecha = '2026-07-22 10:02', @resultado = @ok OUTPUT, @mensaje = @msg OUTPUT;
END
ELSE
BEGIN
    IF @rol = 'A' BEGIN TRANSACTION;
    EXEC sp_reservar_vacante @estudiante_id = @estudiante,
         @seccion_id = 4, @fecha = '2026-07-22 10:00',
         @reserva_vacante_id = @reserva OUTPUT, @mensaje = @msg OUTPUT;
    SET @ok = CASE WHEN @reserva IS NULL THEN 0 ELSE 1 END;
END;

IF @rol = 'A'
BEGIN
    WAITFOR DELAY '00:00:05';      -- mantiene los bloqueos mientras B intenta lo mismo
    COMMIT TRANSACTION;
END;
SET @fin = SYSDATETIME();

SELECT @escenario AS escenario, 'Sesión ' + @rol AS sesion, @ok AS resultado, @msg AS mensaje,
       FORMAT(@inicio, 'HH:mm:ss.fff') AS inicio, FORMAT(@fin, 'HH:mm:ss.fff') AS fin,
       DATEDIFF(MILLISECOND, @inicio, @fin) AS duracion_ms;
GO
