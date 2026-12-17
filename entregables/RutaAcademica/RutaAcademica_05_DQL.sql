-- ============================================================
-- RutaAcademica — DQL: vista, funciones, procedimientos, disparadores, consultas C-01 a C-28 y pruebas
-- Reúne, en este orden: 03_objetos.sql, 04_consultas_y_pruebas.sql (carpeta scripts/sql del repositorio).
-- Requiere haber ejecutado antes los archivos anteriores de la entrega. Ejecutar con QUOTED_IDENTIFIER ON (sqlcmd -I).
-- ============================================================

-- >>>>> Inicio de 03_objetos.sql
-- ============================================================
-- RutaAcademica — Objetos programables (Parte 3)
-- Vista, funciones, procedimientos almacenados y disparadores.
-- Requiere: 01_ddl.sql, 02_dml.sql y 02b_dml_complementario.sql
-- ============================================================

USE RutaAcademica;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ============================================================
   MÓDULO 1 — Estructura académica (Eustaquio)
   ============================================================ */

-- C-05: Validar prerrequisitos de un curso para un estudiante (RF-13, RN-03)
CREATE OR ALTER PROCEDURE sp_validar_prerrequisitos
    @estudiante_id      INT,
    @curso_id           INT,
    @puede_matricular   BIT          OUTPUT,
    @mensaje            VARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @pendientes INT, @lista VARCHAR(300);

    -- Prerrequisitos que el estudiante todavía no aprobó
    SELECT @pendientes = COUNT(*),
           @lista      = STRING_AGG(cr.codigo, ', ')
    FROM prerrequisito pr
        INNER JOIN curso cr ON cr.curso_id = pr.curso_requisito_id
    WHERE pr.curso_id = @curso_id
      AND NOT EXISTS (
          SELECT 1
          FROM matricula m
              INNER JOIN seccion sec ON sec.seccion_id = m.seccion_id
          WHERE m.estudiante_id = @estudiante_id
            AND sec.curso_id    = pr.curso_requisito_id
            AND m.estado        = 'APROBADO'
      );

    IF @pendientes = 0
    BEGIN
        SET @puede_matricular = 1;
        SET @mensaje = 'El estudiante cumple todos los prerrequisitos.';
    END
    ELSE
    BEGIN
        SET @puede_matricular = 0;
        SET @mensaje = CONCAT('Prerrequisito(s) pendiente(s): ', @lista, '.');
    END;
END;
GO

-- C-21: Reporte de cursos cuello de botella (HAVING + subconsultas + manejo de errores)
CREATE OR ALTER PROCEDURE sp_reporte_cursos_cuello_botella
    @plan_estudio_id    INT,
    @tasa_maxima        DECIMAL(5,2) = 70.00
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM plan_estudio WHERE plan_estudio_id = @plan_estudio_id)
            THROW 50101, 'El plan de estudios indicado no existe.', 1;

        IF @tasa_maxima IS NULL OR @tasa_maxima NOT BETWEEN 0 AND 100
            THROW 50102, 'La tasa máxima de aprobación debe estar entre 0 y 100.', 1;

        SELECT
            pc.ciclo_sugerido,
            c.codigo                                                AS curso_codigo,
            c.nombre                                                AS curso_nombre,
            COUNT(*)                                                AS matriculas_cerradas,
            SUM(CASE WHEN m.estado = 'APROBADO'    THEN 1 ELSE 0 END) AS aprobados,
            SUM(CASE WHEN m.estado = 'DESAPROBADO' THEN 1 ELSE 0 END) AS desaprobados,
            CAST(100.0 * SUM(CASE WHEN m.estado = 'APROBADO' THEN 1 ELSE 0 END)
                 / COUNT(*) AS DECIMAL(5,2))                        AS tasa_aprobacion,
            -- Subconsulta: cuántos cursos exigen este curso (cursos llave)
            (SELECT COUNT(*)
             FROM prerrequisito pr
             WHERE pr.curso_requisito_id = c.curso_id)              AS cursos_que_desbloquea,
            -- Subconsulta: códigos de esos cursos
            ISNULL((SELECT STRING_AGG(c2.codigo, ', ')
                    FROM prerrequisito pr2
                        INNER JOIN curso c2 ON c2.curso_id = pr2.curso_id
                    WHERE pr2.curso_requisito_id = c.curso_id), '—')  AS desbloquea
        FROM plan_curso pc
            INNER JOIN curso c       ON c.curso_id      = pc.curso_id
            INNER JOIN seccion s     ON s.curso_id      = c.curso_id
            INNER JOIN matricula m   ON m.seccion_id    = s.seccion_id
            INNER JOIN estudiante e  ON e.estudiante_id = m.estudiante_id
                                    AND e.plan_estudio_id = pc.plan_estudio_id
        WHERE pc.plan_estudio_id = @plan_estudio_id
          AND m.estado IN ('APROBADO', 'DESAPROBADO')
        GROUP BY pc.ciclo_sugerido, c.curso_id, c.codigo, c.nombre
        HAVING 100.0 * SUM(CASE WHEN m.estado = 'APROBADO' THEN 1 ELSE 0 END)
               / COUNT(*) < @tasa_maxima
        ORDER BY tasa_aprobacion ASC, cursos_que_desbloquea DESC;
    END TRY
    BEGIN CATCH
        DECLARE @err NVARCHAR(2048) = CONCAT(N'sp_reporte_cursos_cuello_botella: ', ERROR_MESSAGE());
        THROW 50100, @err, 1;
    END CATCH;
END;
GO

-- C-22: Reporte de la malla con cursor (CURSOR + IF-ELSE + manejo de errores)
CREATE OR ALTER PROCEDURE sp_reporte_malla_prerrequisitos
    @plan_estudio_id INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @reporte TABLE (
        ciclo_sugerido  INT,
        curso_codigo    VARCHAR(20),
        curso_nombre    VARCHAR(100),
        creditos        INT,
        prerrequisitos  VARCHAR(200),
        observacion     VARCHAR(200)
    );

    DECLARE @curso_id INT, @ciclo INT, @codigo VARCHAR(20), @nombre VARCHAR(100),
            @creditos INT, @n_pre INT, @lista VARCHAR(200), @ciclo_pre INT, @fuera_plan INT;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM plan_estudio WHERE plan_estudio_id = @plan_estudio_id)
            THROW 50103, 'El plan de estudios indicado no existe.', 1;

        DECLARE cur_malla CURSOR LOCAL FAST_FORWARD FOR
            SELECT c.curso_id, pc.ciclo_sugerido, c.codigo, c.nombre, c.creditos
            FROM plan_curso pc
                INNER JOIN curso c ON c.curso_id = pc.curso_id
            WHERE pc.plan_estudio_id = @plan_estudio_id
            ORDER BY pc.ciclo_sugerido, c.codigo;

        OPEN cur_malla;
        FETCH NEXT FROM cur_malla INTO @curso_id, @ciclo, @codigo, @nombre, @creditos;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Prerrequisitos del curso y el ciclo más alto en que se sugieren
            SELECT @n_pre      = COUNT(*),
                   @lista      = STRING_AGG(cr.codigo, ', '),
                   @ciclo_pre  = MAX(pcr.ciclo_sugerido),
                   @fuera_plan = SUM(CASE WHEN pcr.curso_id IS NULL THEN 1 ELSE 0 END)
            FROM prerrequisito pr
                INNER JOIN curso cr       ON cr.curso_id = pr.curso_requisito_id
                LEFT  JOIN plan_curso pcr ON pcr.curso_id = pr.curso_requisito_id
                                         AND pcr.plan_estudio_id = @plan_estudio_id
            WHERE pr.curso_id = @curso_id;

            IF @n_pre = 0
                INSERT INTO @reporte VALUES (@ciclo, @codigo, @nombre, @creditos, '—',
                    'Curso de entrada: no tiene prerrequisitos');
            ELSE IF @fuera_plan > 0
                INSERT INTO @reporte VALUES (@ciclo, @codigo, @nombre, @creditos, @lista,
                    'ALERTA: un prerrequisito no pertenece a este plan');
            ELSE IF @ciclo_pre >= @ciclo
                INSERT INTO @reporte VALUES (@ciclo, @codigo, @nombre, @creditos, @lista,
                    CONCAT('ALERTA: el prerrequisito se sugiere en el ciclo ', @ciclo_pre,
                           ', no antes del ciclo ', @ciclo));
            ELSE
                INSERT INTO @reporte VALUES (@ciclo, @codigo, @nombre, @creditos, @lista,
                    'Secuencia correcta');

            FETCH NEXT FROM cur_malla INTO @curso_id, @ciclo, @codigo, @nombre, @creditos;
        END;

        CLOSE cur_malla;
        DEALLOCATE cur_malla;

        SELECT * FROM @reporte ORDER BY ciclo_sugerido, curso_codigo;

        SELECT COUNT(*)                                                 AS cursos_revisados,
               SUM(CASE WHEN prerrequisitos = '—' THEN 1 ELSE 0 END)    AS cursos_de_entrada,
               SUM(CASE WHEN observacion LIKE 'ALERTA%' THEN 1 ELSE 0 END) AS alertas
        FROM @reporte;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_malla') >= 0  CLOSE cur_malla;
        IF CURSOR_STATUS('local', 'cur_malla') = -1  DEALLOCATE cur_malla;
        DECLARE @err NVARCHAR(2048) = CONCAT(N'sp_reporte_malla_prerrequisitos: ', ERROR_MESSAGE());
        THROW 50100, @err, 1;
    END CATCH;
END;
GO

-- T-01: Disparador de control — impide prerrequisitos circulares (RF-02)
CREATE OR ALTER TRIGGER trg_prerrequisito_control
ON prerrequisito
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @curso VARCHAR(20);

    -- Recorre la cadena de requisitos desde cada fila nueva. Si vuelve al
    -- curso de origen, la nueva relación formaría un ciclo.
    WITH cadena AS (
        SELECT i.curso_id AS origen, i.curso_requisito_id AS actual, 1 AS nivel
        FROM inserted i
        UNION ALL
        SELECT c.origen, p.curso_requisito_id, c.nivel + 1
        FROM cadena c
            INNER JOIN prerrequisito p ON p.curso_id = c.actual
        WHERE c.nivel < 50
    )
    SELECT TOP 1 @curso = cu.codigo
    FROM cadena ca
        INNER JOIN curso cu ON cu.curso_id = ca.origen
    WHERE ca.actual = ca.origen;

    IF @curso IS NOT NULL
    BEGIN
        DECLARE @msg NVARCHAR(400) = CONCAT(
            N'RF-02: la relación forma un ciclo de prerrequisitos que vuelve al curso ', @curso, N'.');
        THROW 50201, @msg, 1;
    END;
END;
GO

/* ============================================================
   MÓDULO 2 — Docentes, secciones y aulas (Gomez)
   ============================================================ */

-- C-08: Créditos matriculados por estudiante en un ciclo (RF-13, RN-02)
CREATE OR ALTER FUNCTION fn_creditos_matriculados (
    @estudiante_id      INT,
    @ciclo_academico_id INT
)
RETURNS INT
AS
BEGIN
    DECLARE @total_creditos INT;

    SELECT @total_creditos = ISNULL(SUM(c.creditos), 0)
    FROM matricula m
        INNER JOIN seccion s ON s.seccion_id = m.seccion_id
        INNER JOIN curso c   ON c.curso_id   = s.curso_id
    WHERE m.estudiante_id      = @estudiante_id
      AND s.ciclo_academico_id = @ciclo_academico_id
      AND m.estado             = 'MATRICULADO';

    RETURN @total_creditos;
END;
GO

-- C-10: Aprobar una ampliación de vacantes (RF-08, RN-08)
-- El límite de aforo lo controla T-02 y la auditoría la registra T-03.
CREATE OR ALTER PROCEDURE sp_aprobar_ampliacion
    @ampliacion_vacantes_id INT,
    @usuario_aprueba_id     INT,
    @cantidad_aprobada      INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @cantidad_aprobada IS NULL OR @cantidad_aprobada <= 0
            THROW 50001, 'La cantidad aprobada debe ser mayor que cero.', 1;

        IF NOT EXISTS (SELECT 1 FROM usuario
                       WHERE usuario_id = @usuario_aprueba_id
                         AND rol IN ('GESTION', 'ADMIN') AND activo = 1)
            THROW 50002, 'Solo personal de gestión o administración puede aprobar ampliaciones.', 1;

        BEGIN TRANSACTION;

        UPDATE ampliacion_vacantes
        SET cantidad_aprobada  = @cantidad_aprobada,
            usuario_aprueba_id = @usuario_aprueba_id,
            estado             = 'APROBADA',
            fecha_resolucion   = GETDATE()
        WHERE ampliacion_vacantes_id = @ampliacion_vacantes_id
          AND estado                 = 'PENDIENTE';

        IF @@ROWCOUNT = 0
            THROW 50003, 'La solicitud no existe o ya fue resuelta.', 1;

        UPDATE s
        SET vacantes_totales     = s.vacantes_totales     + @cantidad_aprobada,
            vacantes_disponibles = s.vacantes_disponibles + @cantidad_aprobada
        FROM seccion s
            INNER JOIN ampliacion_vacantes av ON av.seccion_id = s.seccion_id
        WHERE av.ampliacion_vacantes_id = @ampliacion_vacantes_id;

        COMMIT TRANSACTION;
        SELECT 'Ampliación aprobada' AS resultado, @cantidad_aprobada AS vacantes_agregadas;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- C-23: Reporte de secciones críticas por demanda insatisfecha (HAVING + subconsulta + manejo de errores)
CREATE OR ALTER PROCEDURE sp_reporte_secciones_criticas
    @periodo            VARCHAR(10),
    @minimo_intentos    INT = 2
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM ciclo_academico WHERE periodo = @periodo)
            THROW 50301, 'El periodo indicado no existe.', 1;

        IF @minimo_intentos IS NULL OR @minimo_intentos < 1
            THROW 50302, 'El mínimo de intentos debe ser al menos 1.', 1;

        SELECT
            c.codigo                                        AS curso_codigo,
            s.codigo_seccion,
            d.apellidos                                     AS docente,
            a.codigo                                        AS aula,
            a.capacidad                                     AS aforo_aula,
            s.vacantes_totales,
            CAST(100.0 * (s.vacantes_totales - s.vacantes_disponibles)
                 / s.vacantes_totales AS DECIMAL(5,2))       AS pct_ocupacion,
            COUNT(*)                                        AS intentos_fallidos,
            COUNT(DISTINCT di.estudiante_id)                AS estudiantes_afectados,
            SUM(CASE WHEN di.motivo = 'RESERVA_VENCIDA' THEN 1 ELSE 0 END) AS por_reserva_vencida,
            -- Subconsulta: vacantes ya ampliadas en la sección
            ISNULL((SELECT SUM(av.cantidad_aprobada)
                    FROM ampliacion_vacantes av
                    WHERE av.seccion_id = s.seccion_id
                      AND av.estado     = 'APROBADA'), 0)   AS vacantes_ya_ampliadas,
            CASE
                WHEN a.capacidad - s.vacantes_totales >= COUNT(DISTINCT di.estudiante_id)
                    THEN 'Ampliar vacantes en la misma aula'
                WHEN a.capacidad > s.vacantes_totales
                    THEN 'Ampliar lo que permite el aula y abrir otra sección'
                ELSE 'Aula al límite: abrir una nueva sección'
            END                                             AS recomendacion
        FROM demanda_insatisfecha di
            INNER JOIN seccion s            ON s.seccion_id          = di.seccion_id
            INNER JOIN curso c              ON c.curso_id            = s.curso_id
            INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
            INNER JOIN docente d            ON d.docente_id          = s.docente_id
            INNER JOIN aula a               ON a.aula_id             = s.aula_id
        WHERE ca.periodo = @periodo
        GROUP BY c.codigo, s.seccion_id, s.codigo_seccion, d.apellidos,
                 a.codigo, a.capacidad, s.vacantes_totales, s.vacantes_disponibles
        HAVING COUNT(*) >= @minimo_intentos
        ORDER BY intentos_fallidos DESC, pct_ocupacion DESC;
    END TRY
    BEGIN CATCH
        DECLARE @err NVARCHAR(2048) = CONCAT(N'sp_reporte_secciones_criticas: ', ERROR_MESSAGE());
        THROW 50300, @err, 1;
    END CATCH;
END;
GO

-- C-24: Reporte de carga docente con cursor (CURSOR + IF-ELSE + manejo de errores)
CREATE OR ALTER PROCEDURE sp_reporte_carga_docente
    @periodo        VARCHAR(10),
    @max_horas_tc   INT = 20,
    @max_horas_tp   INT = 10
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @reporte TABLE (
        docente_codigo  VARCHAR(20),
        docente         VARCHAR(200),
        regimen         VARCHAR(30),
        secciones       INT,
        horas_semana    DECIMAL(5,1),
        cruces          INT,
        estado          VARCHAR(30),
        detalle         VARCHAR(200)
    );

    DECLARE @ciclo_id INT, @docente_id INT, @codigo VARCHAR(20), @nombre VARCHAR(200),
            @regimen VARCHAR(30), @secciones INT, @horas DECIMAL(5,1), @cruces INT, @tope INT;

    BEGIN TRY
        SELECT @ciclo_id = ciclo_academico_id FROM ciclo_academico WHERE periodo = @periodo;
        IF @ciclo_id IS NULL
            THROW 50303, 'El periodo indicado no existe.', 1;

        DECLARE cur_docente CURSOR LOCAL FAST_FORWARD FOR
            SELECT docente_id, codigo, nombres + ' ' + apellidos, regimen_dedicacion
            FROM docente
            ORDER BY apellidos;

        OPEN cur_docente;
        FETCH NEXT FROM cur_docente INTO @docente_id, @codigo, @nombre, @regimen;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Secciones y horas semanales en el ciclo
            SELECT @secciones = COUNT(DISTINCT s.seccion_id),
                   @horas     = ISNULL(SUM(DATEDIFF(MINUTE, hs.hora_inicio, hs.hora_fin)) / 60.0, 0)
            FROM seccion s
                LEFT JOIN horario_seccion hs ON hs.seccion_id = s.seccion_id
            WHERE s.docente_id = @docente_id
              AND s.ciclo_academico_id = @ciclo_id;

            -- Bloques del mismo docente que se superponen (RF-06)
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

            SET @tope = CASE WHEN @regimen = 'TIEMPO_COMPLETO' THEN @max_horas_tc ELSE @max_horas_tp END;

            IF @secciones = 0
                INSERT INTO @reporte VALUES (@codigo, @nombre, @regimen, 0, 0, 0,
                    'SIN CARGA', 'Disponible para asumir secciones');
            ELSE IF @cruces > 0
                INSERT INTO @reporte VALUES (@codigo, @nombre, @regimen, @secciones, @horas, @cruces,
                    'CRUCE DE HORARIO', 'Reprogramar: tiene bloques superpuestos');
            ELSE IF @horas > @tope
                INSERT INTO @reporte VALUES (@codigo, @nombre, @regimen, @secciones, @horas, 0,
                    'SOBRECARGA', CONCAT('Supera el máximo de ', @tope, ' h para su régimen'));
            ELSE
                INSERT INTO @reporte VALUES (@codigo, @nombre, @regimen, @secciones, @horas, 0,
                    'CARGA ADECUADA', CONCAT('Usa ', @horas, ' de ', @tope, ' h disponibles'));

            FETCH NEXT FROM cur_docente INTO @docente_id, @codigo, @nombre, @regimen;
        END;

        CLOSE cur_docente;
        DEALLOCATE cur_docente;

        SELECT * FROM @reporte ORDER BY estado, docente;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_docente') >= 0  CLOSE cur_docente;
        IF CURSOR_STATUS('local', 'cur_docente') = -1  DEALLOCATE cur_docente;
        DECLARE @err NVARCHAR(2048) = CONCAT(N'sp_reporte_carga_docente: ', ERROR_MESSAGE());
        THROW 50300, @err, 1;
    END CATCH;
END;
GO

-- T-02: Disparador de control — las vacantes no superan el aforo del aula (RN-07, RN-08)
CREATE OR ALTER TRIGGER trg_seccion_control_capacidad
ON seccion
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT (UPDATE(vacantes_totales) OR UPDATE(aula_id))
        RETURN;

    DECLARE @msg NVARCHAR(400);

    SELECT TOP 1 @msg = CONCAT(
        N'RN-07: la sección ', i.seccion_id, N' tendría ', i.vacantes_totales,
        N' vacantes, pero el aula ', a.codigo, N' solo tiene aforo para ', a.capacidad, N'.')
    FROM inserted i
        INNER JOIN aula a ON a.aula_id = i.aula_id
    WHERE i.vacantes_totales > a.capacidad;

    IF @msg IS NOT NULL
        THROW 50202, @msg, 1;
END;
GO

-- T-03: Disparador histórico — registra cada cambio de una ampliación (RNF-08, RN-08)
CREATE OR ALTER TRIGGER trg_ampliacion_historico
ON ampliacion_vacantes
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO auditoria (usuario_id, tabla_afectada, registro_afectado, operacion, fecha_hora, detalle)
    SELECT
        CASE WHEN d.ampliacion_vacantes_id IS NULL THEN i.usuario_solicita_id
             ELSE ISNULL(i.usuario_aprueba_id, i.usuario_solicita_id) END,
        'ampliacion_vacantes',
        CAST(i.ampliacion_vacantes_id AS VARCHAR(20)),
        CASE WHEN d.ampliacion_vacantes_id IS NULL THEN 'INSERT' ELSE 'UPDATE' END,
        GETDATE(),
        CASE WHEN d.ampliacion_vacantes_id IS NULL
             THEN CONCAT('Solicitud de ', i.cantidad_solicitada, ' vacante(s) para la sección ',
                         i.seccion_id, '. Motivo: ', i.motivo)
             ELSE CONCAT('Estado: ', d.estado, ' -> ', i.estado,
                         '; cantidad aprobada: ', ISNULL(CAST(i.cantidad_aprobada AS VARCHAR(10)), '—'))
        END
    FROM inserted i
        LEFT JOIN deleted d ON d.ampliacion_vacantes_id = i.ampliacion_vacantes_id;
END;
GO

/* ============================================================
   MÓDULO 3 — Estudiantes y matrícula (Muñoz)
   ============================================================ */

-- C-15: Promedio ponderado acumulado de un estudiante (RF-04, RN-01)
CREATE OR ALTER FUNCTION fn_promedio_ponderado (@estudiante_id INT)
RETURNS DECIMAL(4,2)
AS
BEGIN
    DECLARE @promedio DECIMAL(4,2);

    SELECT @promedio = CAST(
        ISNULL(SUM(c.creditos * m.nota_final) / NULLIF(SUM(c.creditos), 0), 0)
        AS DECIMAL(4,2))
    FROM matricula m
        INNER JOIN seccion s ON s.seccion_id = m.seccion_id
        INNER JOIN curso c   ON c.curso_id   = s.curso_id
    WHERE m.estudiante_id = @estudiante_id
      AND m.nota_final IS NOT NULL
      AND m.estado IN ('APROBADO', 'DESAPROBADO');

    RETURN @promedio;
END;
GO

-- C-14 (a): Reservar una vacante de forma atómica (RF-12, RNF-04, RN-09)
CREATE OR ALTER PROCEDURE sp_reservar_vacante
    @estudiante_id      INT,
    @seccion_id         INT,
    @fecha              DATETIME = NULL,
    @reserva_vacante_id INT          OUTPUT,
    @mensaje            VARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @fecha = ISNULL(@fecha, GETDATE());
    SET @reserva_vacante_id = NULL;

    DECLARE @minutos INT = ISNULL((SELECT TRY_CAST(valor AS INT) FROM parametro_sistema
                                   WHERE clave = 'TIEMPO_RESERVA_MINUTOS'), 15);
    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM reserva_vacante
                   WHERE estudiante_id = @estudiante_id AND seccion_id = @seccion_id
                     AND estado = 'ACTIVA' AND fecha_vencimiento > @fecha)
            THROW 50401, 'El estudiante ya tiene una reserva activa en esta sección.', 1;

        -- Descuento atómico: solo tiene éxito si todavía queda cupo.
        -- Si dos estudiantes compiten por la última vacante, el gestor
        -- serializa ambas sentencias y solo una afecta la fila.
        UPDATE seccion
        SET vacantes_disponibles = vacantes_disponibles - 1
        WHERE seccion_id = @seccion_id
          AND vacantes_disponibles > 0;

        IF @@ROWCOUNT = 0
        BEGIN
            INSERT INTO demanda_insatisfecha (seccion_id, estudiante_id, fecha_intento, motivo)
            VALUES (@seccion_id, @estudiante_id, @fecha, 'SIN_VACANTES');
            COMMIT TRANSACTION;
            SET @mensaje = 'No quedan vacantes: el intento se registró como demanda insatisfecha.';
            RETURN;
        END;

        INSERT INTO reserva_vacante (estudiante_id, seccion_id, fecha_reserva, fecha_vencimiento, estado)
        VALUES (@estudiante_id, @seccion_id, @fecha, DATEADD(MINUTE, @minutos, @fecha), 'ACTIVA');

        SET @reserva_vacante_id = SCOPE_IDENTITY();
        COMMIT TRANSACTION;
        SET @mensaje = CONCAT('Vacante reservada hasta las ',
                              FORMAT(DATEADD(MINUTE, @minutos, @fecha), 'HH:mm'), '.');
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @reserva_vacante_id = NULL;
        SET @mensaje = ERROR_MESSAGE();
    END CATCH;
END;
GO

-- C-14 (b): Confirmar matrícula validando reglas (RF-13, RN-02, RN-03, RN-04, RN-09)
CREATE OR ALTER PROCEDURE sp_confirmar_matricula
    @reserva_vacante_id     INT,
    @usuario_registra_id    INT,
    @fecha                  DATETIME = NULL,
    @resultado              BIT          OUTPUT,
    @mensaje                VARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @fecha = ISNULL(@fecha, GETDATE());
    SET @resultado = 0;

    DECLARE @estudiante_id INT, @seccion_id INT, @ciclo_id INT, @curso_id INT, @estado_reserva VARCHAR(20),
            @vencimiento DATETIME, @tope INT, @cred_actuales INT, @cred_nuevo INT,
            @veces INT, @cruces INT, @cruces_lab INT, @ok BIT;

    BEGIN TRY
        -- Todas las lecturas y validaciones ocurren dentro de la transacción.
        -- UPDLOCK + HOLDLOCK bloquea la fila de la reserva hasta el COMMIT: si dos
        -- sesiones confirman la misma reserva a la vez, la segunda espera y luego
        -- ve la reserva ya CONFIRMADA, por lo que es rechazada.
        BEGIN TRANSACTION;

        SELECT @estudiante_id  = rv.estudiante_id,
               @seccion_id     = rv.seccion_id,
               @estado_reserva = rv.estado,
               @vencimiento    = rv.fecha_vencimiento
        FROM reserva_vacante rv WITH (UPDLOCK, HOLDLOCK)
        WHERE rv.reserva_vacante_id = @reserva_vacante_id;

        IF @estudiante_id IS NULL
            THROW 50501, 'La reserva no existe.', 1;
        IF @estado_reserva <> 'ACTIVA'
            THROW 50502, 'La reserva no está activa (ya fue confirmada, vencida o cancelada).', 1;
        -- RN-09: vigencia de la reserva. Se rechaza sin tocar la reserva ni la matrícula;
        -- sp_liberar_reservas_vencidas devuelve después la vacante.
        IF @vencimiento <= @fecha
            THROW 50503, 'La reserva venció: la vacante será liberada (RN-09).', 1;

        -- Cupo: la vacante se descontó al reservar (sp_reservar_vacante). Se comprueba que la
        -- sección siga con vacantes coherentes (no negativas) y se bloquea su fila.
        SELECT @ciclo_id = s.ciclo_academico_id, @curso_id = s.curso_id, @cred_nuevo = c.creditos
        FROM seccion s WITH (UPDLOCK, HOLDLOCK)
            INNER JOIN curso c ON c.curso_id = s.curso_id
        WHERE s.seccion_id = @seccion_id
          AND s.vacantes_disponibles >= 0;
        IF @ciclo_id IS NULL
            THROW 50504, 'La sección no tiene cupo válido.', 1;

        -- RN-03: prerrequisitos
        EXEC sp_validar_prerrequisitos @estudiante_id, @curso_id, @ok OUTPUT, @mensaje OUTPUT;
        IF @ok = 0
            THROW 50505, @mensaje, 1;

        -- RN-02: tope de créditos del turno
        SELECT @tope = tm.tope_creditos
        FROM turno_matricula tm
            INNER JOIN estudiante e
                ON e.promedio_ponderado BETWEEN tm.promedio_minimo AND tm.promedio_maximo
        WHERE tm.ciclo_academico_id = @ciclo_id AND e.estudiante_id = @estudiante_id;

        SET @cred_actuales = dbo.fn_creditos_matriculados(@estudiante_id, @ciclo_id);
        IF @cred_actuales + @cred_nuevo > ISNULL(@tope, 999)
        BEGIN
            SET @mensaje = CONCAT('Supera el tope de ', @tope, ' créditos de su turno (ya tiene ',
                                  @cred_actuales, ' y el curso suma ', @cred_nuevo, ').');
            THROW 50506, @mensaje, 1;
        END;

        -- RN-04: máximo dos cruces y ninguno que involucre laboratorio
        SELECT @cruces     = COUNT(*),
               @cruces_lab = SUM(CASE WHEN hn.tipo_sesion = 'LABORATORIO'
                                        OR hm.tipo_sesion = 'LABORATORIO' THEN 1 ELSE 0 END)
        FROM horario_seccion hn
            INNER JOIN horario_seccion hm ON hm.dia_semana = hn.dia_semana
                                         AND hm.hora_inicio < hn.hora_fin
                                         AND hn.hora_inicio < hm.hora_fin
            INNER JOIN matricula m ON m.seccion_id = hm.seccion_id
            INNER JOIN seccion sm  ON sm.seccion_id = m.seccion_id
        WHERE hn.seccion_id = @seccion_id
          AND m.estudiante_id = @estudiante_id
          AND m.estado = 'MATRICULADO'
          AND sm.ciclo_academico_id = @ciclo_id;

        IF @cruces_lab > 0 OR @cruces > 2
        BEGIN
            SET @mensaje = CONCAT('Cruce de horario no permitido (', @cruces, ' cruce(s), ',
                                  ISNULL(@cruces_lab, 0), ' con laboratorio).');
            THROW 50507, @mensaje, 1;
        END;

        -- RN-06: máximo cuatro matrículas en el mismo curso
        SELECT @veces = COUNT(*) + 1
        FROM matricula m INNER JOIN seccion s ON s.seccion_id = m.seccion_id
        WHERE m.estudiante_id = @estudiante_id AND s.curso_id = @curso_id;

        IF @veces > 4
            THROW 50508, 'RN-06: el estudiante ya llevó este curso cuatro veces.', 1;

        INSERT INTO matricula
            (estudiante_id, seccion_id, reserva_vacante_id, usuario_registra_id,
             tipo_registro, numero_matricula_curso, estado, fecha_matricula)
        VALUES
            (@estudiante_id, @seccion_id, @reserva_vacante_id, @usuario_registra_id,
             'REGULAR', @veces, 'MATRICULADO', @fecha);

        UPDATE reserva_vacante SET estado = 'CONFIRMADA'
        WHERE reserva_vacante_id = @reserva_vacante_id
          AND estado = 'ACTIVA';

        COMMIT TRANSACTION;
        SET @resultado = 1;
        SET @mensaje   = CONCAT('Matrícula confirmada (vez n.° ', @veces, ' en el curso).');
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @resultado = 0;
        SET @mensaje   = ERROR_MESSAGE();
    END CATCH;
END;
GO

-- C-25: Reporte de cursos con repitencia (HAVING + subconsultas + manejo de errores)
CREATE OR ALTER PROCEDURE sp_reporte_cursos_repitencia
    @minimo_repitentes INT = 2
AS
BEGIN
    SET NOCOUNT ON;
    SET ANSI_WARNINGS OFF;  -- evita el aviso por NULL ignorados en COUNT(DISTINCT CASE ...)
    BEGIN TRY
        IF @minimo_repitentes IS NULL OR @minimo_repitentes < 1
            THROW 50501, 'El mínimo de repitentes debe ser al menos 1.', 1;

        DECLARE @ciclo_activo INT = (SELECT ciclo_academico_id FROM ciclo_academico WHERE estado = 'ACTIVO');
        IF @ciclo_activo IS NULL
            THROW 50502, 'No hay un ciclo académico activo.', 1;

        SELECT
            c.codigo                                                    AS curso_codigo,
            c.nombre                                                    AS curso_nombre,
            COUNT(*)                                                    AS matriculas,
            COUNT(DISTINCT m.estudiante_id)                             AS estudiantes,
            COUNT(DISTINCT CASE WHEN m.numero_matricula_curso >= 2
                                THEN m.estudiante_id END)               AS repitentes,
            MAX(m.numero_matricula_curso)                               AS max_veces,
            SUM(CASE WHEN m.estado = 'DESAPROBADO' THEN 1 ELSE 0 END)   AS desaprobaciones,
            -- Subconsulta: repitentes del ciclo activo sin tutor (incumplen RN-12)
            (SELECT COUNT(DISTINCT m2.estudiante_id)
             FROM matricula m2
                 INNER JOIN seccion s2 ON s2.seccion_id = m2.seccion_id
             WHERE s2.curso_id = c.curso_id
               AND s2.ciclo_academico_id = @ciclo_activo
               AND m2.estado = 'MATRICULADO'
               AND m2.numero_matricula_curso >= 2
               AND NOT EXISTS (SELECT 1 FROM asignacion_tutor at2
                               WHERE at2.estudiante_id = m2.estudiante_id
                                 AND at2.ciclo_academico_id = @ciclo_activo
                                 AND at2.estado = 'VIGENTE'))   AS repitentes_sin_tutor
        FROM matricula m
            INNER JOIN seccion s ON s.seccion_id = m.seccion_id
            INNER JOIN curso c   ON c.curso_id   = s.curso_id
        GROUP BY c.curso_id, c.codigo, c.nombre
        HAVING COUNT(DISTINCT CASE WHEN m.numero_matricula_curso >= 2
                                   THEN m.estudiante_id END) >= @minimo_repitentes
        ORDER BY repitentes DESC, desaprobaciones DESC;
    END TRY
    BEGIN CATCH
        DECLARE @err NVARCHAR(2048) = CONCAT(N'sp_reporte_cursos_repitencia: ', ERROR_MESSAGE());
        THROW 50500, @err, 1;
    END CATCH;
END;
GO

-- C-26: Liberar reservas vencidas con cursor (CURSOR + IF-ELSE + manejo de errores, RN-09)
CREATE OR ALTER PROCEDURE sp_liberar_reservas_vencidas
    @fecha_corte DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET @fecha_corte = ISNULL(@fecha_corte, GETDATE());

    DECLARE @reporte TABLE (
        reserva_id      INT,
        estudiante      VARCHAR(20),
        curso           VARCHAR(20),
        seccion         VARCHAR(10),
        vencio          DATETIME,
        accion          VARCHAR(200)
    );

    DECLARE @reserva_id INT, @estudiante_id INT, @seccion_id INT, @curso_id INT, @ciclo_id INT,
            @cod_est VARCHAR(20), @cod_curso VARCHAR(20), @cod_sec VARCHAR(10),
            @vencio DATETIME, @accion VARCHAR(200),
            @liberadas INT = 0, @con_demanda INT = 0, @errores INT = 0;

    -- STATIC: el cursor trabaja sobre una copia, porque el bucle modifica reserva_vacante
    DECLARE cur_reservas CURSOR LOCAL STATIC FOR
        SELECT rv.reserva_vacante_id, rv.estudiante_id, rv.seccion_id, s.curso_id,
               s.ciclo_academico_id, e.codigo, c.codigo, s.codigo_seccion, rv.fecha_vencimiento
        FROM reserva_vacante rv
            INNER JOIN seccion s    ON s.seccion_id    = rv.seccion_id
            INNER JOIN curso c      ON c.curso_id      = s.curso_id
            INNER JOIN estudiante e ON e.estudiante_id = rv.estudiante_id
        WHERE rv.estado = 'ACTIVA'
          AND rv.fecha_vencimiento <= @fecha_corte
        ORDER BY rv.fecha_vencimiento;

    OPEN cur_reservas;
    FETCH NEXT FROM cur_reservas INTO @reserva_id, @estudiante_id, @seccion_id, @curso_id,
                                      @ciclo_id, @cod_est, @cod_curso, @cod_sec, @vencio;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRY
            BEGIN TRANSACTION;

            UPDATE reserva_vacante SET estado = 'VENCIDA'
            WHERE reserva_vacante_id = @reserva_id AND estado = 'ACTIVA';

            IF @@ROWCOUNT = 0
                SET @accion = 'Sin cambios: la reserva ya no estaba activa';
            ELSE
            BEGIN
                -- Devuelve el cupo a la sección
                UPDATE seccion SET vacantes_disponibles = vacantes_disponibles + 1
                WHERE seccion_id = @seccion_id;
                SET @liberadas += 1;

                IF EXISTS (SELECT 1
                           FROM matricula m INNER JOIN seccion s2 ON s2.seccion_id = m.seccion_id
                           WHERE m.estudiante_id = @estudiante_id AND s2.curso_id = @curso_id
                             AND s2.ciclo_academico_id = @ciclo_id AND m.estado = 'MATRICULADO')
                    SET @accion = 'Cupo liberado; ya está matriculado en otra sección del curso';
                ELSE
                BEGIN
                    INSERT INTO demanda_insatisfecha (seccion_id, estudiante_id, fecha_intento, motivo)
                    VALUES (@seccion_id, @estudiante_id, @vencio, 'RESERVA_VENCIDA');
                    SET @con_demanda += 1;
                    SET @accion = 'Cupo liberado; se registró demanda insatisfecha';
                END;
            END;

            COMMIT TRANSACTION;
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
            SET @errores += 1;
            SET @accion = CONCAT('ERROR: ', ERROR_MESSAGE());
        END CATCH;

        INSERT INTO @reporte VALUES (@reserva_id, @cod_est, @cod_curso, @cod_sec, @vencio, @accion);

        FETCH NEXT FROM cur_reservas INTO @reserva_id, @estudiante_id, @seccion_id, @curso_id,
                                          @ciclo_id, @cod_est, @cod_curso, @cod_sec, @vencio;
    END;

    CLOSE cur_reservas;
    DEALLOCATE cur_reservas;

    SELECT * FROM @reporte ORDER BY vencio;
    SELECT @fecha_corte AS fecha_corte, @liberadas AS reservas_liberadas,
           @con_demanda AS demandas_registradas, @errores AS errores;
END;
GO

-- T-04: Disparador histórico — bitácora de toda operación sobre matricula (RNF-08)
CREATE OR ALTER TRIGGER trg_matricula_historico
ON matricula
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO auditoria (usuario_id, tabla_afectada, registro_afectado, operacion, fecha_hora, detalle)
    SELECT
        COALESCE(i.usuario_registra_id, d.usuario_registra_id),
        'matricula',
        CAST(COALESCE(i.matricula_id, d.matricula_id) AS VARCHAR(20)),
        CASE WHEN i.matricula_id IS NOT NULL AND d.matricula_id IS NOT NULL THEN 'UPDATE'
             WHEN i.matricula_id IS NOT NULL THEN 'INSERT'
             ELSE 'DELETE' END,
        GETDATE(),
        CONCAT(
            'antes: ',
            CASE WHEN d.matricula_id IS NULL THEN '—' ELSE
                (SELECT d.estudiante_id, d.seccion_id, d.estado, d.nota_final, d.numero_matricula_curso
                 FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) END,
            ' | después: ',
            CASE WHEN i.matricula_id IS NULL THEN '—' ELSE
                (SELECT i.estudiante_id, i.seccion_id, i.estado, i.nota_final, i.numero_matricula_curso
                 FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) END)
    FROM inserted i
        FULL OUTER JOIN deleted d ON d.matricula_id = i.matricula_id;
END;
GO

/* ============================================================
   MÓDULO 4 — Evaluación, asistencia y riesgo (Paucar)
   ============================================================ */

-- Vista de cálculo del indicador de riesgo (RF-19, RN-11)
-- Nota parcial: promedio ponderado por el peso de las evaluaciones ya rendidas.
-- Asistencia: PRESENTE, TARDANZA y JUSTIFICADO cuentan como asistencia.
-- Nivel: ALTO si incumple ambos umbrales, MEDIO si incumple uno, BAJO si ninguno.
CREATE OR ALTER VIEW vw_indicador_calculado
AS
WITH umbral AS (
    SELECT
        ISNULL((SELECT TRY_CAST(valor AS DECIMAL(5,2)) FROM parametro_sistema
                WHERE clave = 'UMBRAL_ALERTA_NOTA'), 10.5)       AS nota_min,
        ISNULL((SELECT TRY_CAST(valor AS DECIMAL(5,2)) FROM parametro_sistema
                WHERE clave = 'UMBRAL_ALERTA_ASISTENCIA'), 70)   AS asistencia_min
),
notas AS (
    SELECT cal.matricula_id,
           CAST(SUM(cal.nota * ev.peso_porcentual) / NULLIF(SUM(ev.peso_porcentual), 0)
                AS DECIMAL(4,2)) AS nota
    FROM calificacion cal
        INNER JOIN evaluacion ev ON ev.evaluacion_id = cal.evaluacion_id
    GROUP BY cal.matricula_id
),
asis AS (
    SELECT matricula_id,
           CAST(100.0 * SUM(CASE WHEN estado IN ('PRESENTE', 'TARDANZA', 'JUSTIFICADO') THEN 1 ELSE 0 END)
                / COUNT(*) AS DECIMAL(5,2)) AS pct
    FROM asistencia
    GROUP BY matricula_id
)
SELECT
    m.matricula_id,
    n.nota  AS nota_promedio_parcial,
    a.pct   AS porcentaje_asistencia,
    CASE
        WHEN n.nota < u.nota_min AND a.pct < u.asistencia_min THEN 'ALTO'
        WHEN n.nota < u.nota_min OR  a.pct < u.asistencia_min THEN 'MEDIO'
        ELSE 'BAJO'
    END     AS nivel_riesgo
FROM matricula m
    LEFT JOIN notas n ON n.matricula_id = m.matricula_id
    LEFT JOIN asis  a ON a.matricula_id = m.matricula_id
    CROSS JOIN umbral u
WHERE n.matricula_id IS NOT NULL OR a.matricula_id IS NOT NULL;
GO

-- T-05: Disparador de control — recalcula el riesgo al registrar o corregir notas (RF-19)
CREATE OR ALTER TRIGGER trg_calificacion_recalcular_riesgo
ON calificacion
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    MERGE indicador_riesgo AS t
    USING (SELECT v.*
           FROM vw_indicador_calculado v
           WHERE v.matricula_id IN (SELECT matricula_id FROM inserted
                                    UNION SELECT matricula_id FROM deleted)) AS s
        ON t.matricula_id = s.matricula_id
    WHEN MATCHED THEN
        UPDATE SET nota_promedio_parcial = s.nota_promedio_parcial,
                   porcentaje_asistencia = s.porcentaje_asistencia,
                   nivel_riesgo          = s.nivel_riesgo,
                   fecha_calculo         = GETDATE()
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (matricula_id, nota_promedio_parcial, porcentaje_asistencia, nivel_riesgo, fecha_calculo)
        VALUES (s.matricula_id, s.nota_promedio_parcial, s.porcentaje_asistencia, s.nivel_riesgo, GETDATE());
END;
GO

-- T-06: Disparador de control — recalcula el riesgo al registrar o corregir asistencia (RF-18, RF-19)
CREATE OR ALTER TRIGGER trg_asistencia_recalcular_riesgo
ON asistencia
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    MERGE indicador_riesgo AS t
    USING (SELECT v.*
           FROM vw_indicador_calculado v
           WHERE v.matricula_id IN (SELECT matricula_id FROM inserted
                                    UNION SELECT matricula_id FROM deleted)) AS s
        ON t.matricula_id = s.matricula_id
    WHEN MATCHED THEN
        UPDATE SET nota_promedio_parcial = s.nota_promedio_parcial,
                   porcentaje_asistencia = s.porcentaje_asistencia,
                   nivel_riesgo          = s.nivel_riesgo,
                   fecha_calculo         = GETDATE()
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (matricula_id, nota_promedio_parcial, porcentaje_asistencia, nivel_riesgo, fecha_calculo)
        VALUES (s.matricula_id, s.nota_promedio_parcial, s.porcentaje_asistencia, s.nivel_riesgo, GETDATE());
END;
GO

-- Carga inicial: calcula el indicador de todas las matrículas con notas o asistencia
-- registradas antes de crear los disparadores.
MERGE indicador_riesgo AS t
USING vw_indicador_calculado AS s
    ON t.matricula_id = s.matricula_id
WHEN MATCHED THEN
    UPDATE SET nota_promedio_parcial = s.nota_promedio_parcial,
               porcentaje_asistencia = s.porcentaje_asistencia,
               nivel_riesgo          = s.nivel_riesgo,
               fecha_calculo         = GETDATE()
WHEN NOT MATCHED BY TARGET THEN
    INSERT (matricula_id, nota_promedio_parcial, porcentaje_asistencia, nivel_riesgo, fecha_calculo)
    VALUES (s.matricula_id, s.nota_promedio_parcial, s.porcentaje_asistencia, s.nivel_riesgo, GETDATE());
GO

-- C-27: Reporte de secciones con riesgo sobre el promedio (HAVING + subconsulta + manejo de errores)
CREATE OR ALTER PROCEDURE sp_reporte_secciones_riesgo
    @periodo VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM ciclo_academico WHERE periodo = @periodo)
            THROW 50601, 'El periodo indicado no existe.', 1;

        SELECT
            c.codigo                                                        AS curso_codigo,
            s.codigo_seccion,
            d.apellidos                                                     AS docente,
            COUNT(*)                                                        AS estudiantes_medidos,
            SUM(CASE WHEN ir.nivel_riesgo = 'ALTO'  THEN 1 ELSE 0 END)      AS riesgo_alto,
            SUM(CASE WHEN ir.nivel_riesgo = 'MEDIO' THEN 1 ELSE 0 END)      AS riesgo_medio,
            CAST(100.0 * SUM(CASE WHEN ir.nivel_riesgo IN ('MEDIO', 'ALTO') THEN 1 ELSE 0 END)
                 / COUNT(*) AS DECIMAL(5,2))                                AS pct_en_riesgo,
            CAST(AVG(ir.nota_promedio_parcial) AS DECIMAL(4,2))             AS nota_media,
            CAST(AVG(ir.porcentaje_asistencia) AS DECIMAL(5,2))             AS asistencia_media
        FROM indicador_riesgo ir
            INNER JOIN matricula m          ON m.matricula_id        = ir.matricula_id
            INNER JOIN seccion s            ON s.seccion_id          = m.seccion_id
            INNER JOIN curso c              ON c.curso_id            = s.curso_id
            INNER JOIN docente d            ON d.docente_id          = s.docente_id
            INNER JOIN ciclo_academico ca   ON ca.ciclo_academico_id = s.ciclo_academico_id
        WHERE ca.periodo = @periodo
          AND m.estado   = 'MATRICULADO'
        GROUP BY c.codigo, s.seccion_id, s.codigo_seccion, d.apellidos
        -- Solo las secciones cuyo porcentaje en riesgo supera el promedio del ciclo
        HAVING 100.0 * SUM(CASE WHEN ir.nivel_riesgo IN ('MEDIO', 'ALTO') THEN 1 ELSE 0 END) / COUNT(*)
             > (SELECT 100.0 * SUM(CASE WHEN ir2.nivel_riesgo IN ('MEDIO', 'ALTO') THEN 1 ELSE 0 END)
                       / NULLIF(COUNT(*), 0)
                FROM indicador_riesgo ir2
                    INNER JOIN matricula m2         ON m2.matricula_id         = ir2.matricula_id
                    INNER JOIN seccion s2           ON s2.seccion_id           = m2.seccion_id
                    INNER JOIN ciclo_academico ca2  ON ca2.ciclo_academico_id  = s2.ciclo_academico_id
                WHERE ca2.periodo = @periodo AND m2.estado = 'MATRICULADO')
        ORDER BY pct_en_riesgo DESC;
    END TRY
    BEGIN CATCH
        DECLARE @err NVARCHAR(2048) = CONCAT(N'sp_reporte_secciones_riesgo: ', ERROR_MESSAGE());
        THROW 50600, @err, 1;
    END CATCH;
END;
GO

-- C-28: Generar alertas de riesgo con cursor (CURSOR + IF-ELSE + manejo de errores, RF-20)
CREATE OR ALTER PROCEDURE sp_generar_alertas_riesgo
    @periodo VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @reporte TABLE (
        estudiante      VARCHAR(20),
        curso           VARCHAR(20),
        nivel_riesgo    VARCHAR(20),
        nota            DECIMAL(4,2),
        asistencia      DECIMAL(5,2),
        notificado_a    VARCHAR(200),
        accion          VARCHAR(200)
    );

    DECLARE @matricula_id INT, @estudiante_id INT, @ciclo_id INT, @docente_seccion INT,
            @cod_est VARCHAR(20), @cod_curso VARCHAR(20), @nivel VARCHAR(20),
            @nota DECIMAL(4,2), @asis DECIMAL(5,2), @motivo VARCHAR(30),
            @tutor INT, @destino INT, @destino_nombre VARCHAR(200), @accion VARCHAR(200),
            @nota_min DECIMAL(5,2), @asis_min DECIMAL(5,2), @creadas INT = 0;

    BEGIN TRY
        SELECT @ciclo_id = ciclo_academico_id FROM ciclo_academico WHERE periodo = @periodo;
        IF @ciclo_id IS NULL
            THROW 50603, 'El periodo indicado no existe.', 1;

        SELECT @nota_min = ISNULL(TRY_CAST(valor AS DECIMAL(5,2)), 10.5)
        FROM parametro_sistema WHERE clave = 'UMBRAL_ALERTA_NOTA';
        SELECT @asis_min = ISNULL(TRY_CAST(valor AS DECIMAL(5,2)), 70)
        FROM parametro_sistema WHERE clave = 'UMBRAL_ALERTA_ASISTENCIA';

        DECLARE cur_riesgo CURSOR LOCAL STATIC FOR
            SELECT ir.matricula_id, m.estudiante_id, s.docente_id, e.codigo, c.codigo,
                   ir.nivel_riesgo, ir.nota_promedio_parcial, ir.porcentaje_asistencia
            FROM indicador_riesgo ir
                INNER JOIN matricula m  ON m.matricula_id  = ir.matricula_id
                INNER JOIN seccion s    ON s.seccion_id    = m.seccion_id
                INNER JOIN curso c      ON c.curso_id      = s.curso_id
                INNER JOIN estudiante e ON e.estudiante_id = m.estudiante_id
            WHERE s.ciclo_academico_id = @ciclo_id
              AND m.estado = 'MATRICULADO'
              AND ir.nivel_riesgo IN ('MEDIO', 'ALTO')
            ORDER BY CASE ir.nivel_riesgo WHEN 'ALTO' THEN 1 ELSE 2 END, e.codigo;

        OPEN cur_riesgo;
        FETCH NEXT FROM cur_riesgo INTO @matricula_id, @estudiante_id, @docente_seccion,
                                        @cod_est, @cod_curso, @nivel, @nota, @asis;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Destinatario: el tutor vigente; si no tiene, el docente de la sección
            SET @tutor = NULL;
            SELECT @tutor = docente_id FROM asignacion_tutor
            WHERE estudiante_id = @estudiante_id AND ciclo_academico_id = @ciclo_id AND estado = 'VIGENTE';
            SET @destino = ISNULL(@tutor, @docente_seccion);
            SELECT @destino_nombre = CONCAT(apellidos, CASE WHEN @tutor IS NULL
                                     THEN ' (docente, sin tutor asignado)' ELSE ' (tutor)' END)
            FROM docente WHERE docente_id = @destino;

            IF EXISTS (SELECT 1 FROM alerta_riesgo WHERE matricula_id = @matricula_id AND estado = 'ACTIVA')
                SET @accion = 'Ya tenía una alerta activa: no se duplica';
            ELSE
            BEGIN
                IF @nota < @nota_min AND @asis < @asis_min
                    SET @motivo = 'AMBOS';
                ELSE IF @nota < @nota_min
                    SET @motivo = 'NOTA_BAJA';
                ELSE
                    SET @motivo = 'INASISTENCIA';

                INSERT INTO alerta_riesgo (matricula_id, docente_id, fecha_generacion, motivo, estado)
                VALUES (@matricula_id, @destino, GETDATE(), @motivo, 'ACTIVA');

                SET @creadas += 1;
                SET @accion = CONCAT('Alerta creada por ', @motivo);
            END;

            INSERT INTO @reporte VALUES (@cod_est, @cod_curso, @nivel, @nota, @asis, @destino_nombre, @accion);

            FETCH NEXT FROM cur_riesgo INTO @matricula_id, @estudiante_id, @docente_seccion,
                                            @cod_est, @cod_curso, @nivel, @nota, @asis;
        END;

        CLOSE cur_riesgo;
        DEALLOCATE cur_riesgo;

        SELECT * FROM @reporte;
        SELECT COUNT(*) AS estudiantes_en_riesgo, @creadas AS alertas_creadas FROM @reporte;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_riesgo') >= 0  CLOSE cur_riesgo;
        IF CURSOR_STATUS('local', 'cur_riesgo') = -1  DEALLOCATE cur_riesgo;
        DECLARE @err NVARCHAR(2048) = CONCAT(N'sp_generar_alertas_riesgo: ', ERROR_MESSAGE());
        THROW 50600, @err, 1;
    END CATCH;
END;
GO
GO
-- <<<<< Fin de 03_objetos.sql

-- >>>>> Inicio de 04_consultas_y_pruebas.sql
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
GO
-- <<<<< Fin de 04_consultas_y_pruebas.sql

