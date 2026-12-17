-- ============================================================
-- Verificación de la ejecución integral: consulta el catálogo de SQL Server
-- para listar los objetos creados, su origen (script) y las filas cargadas.
-- Se ejecuta al final de ejecutar_todo.ps1; su salida es salidas\08_verificacion_catalogo.txt
-- ============================================================
USE RutaAcademica;
GO
SET NOCOUNT ON;

PRINT '@@INSTANCIA';
SELECT @@SERVERNAME AS instancia, DB_NAME() AS base_de_datos,
       CAST(SERVERPROPERTY('ProductVersion') AS VARCHAR(20)) AS version,
       CAST(SERVERPROPERTY('Edition') AS VARCHAR(60)) AS edicion,
       FORMAT(SYSDATETIME(), 'dd/MM/yyyy HH:mm:ss') AS fecha_verificacion;

PRINT '@@RESUMEN';
-- Objetos por tipo y script de origen
WITH objetos AS (
    SELECT o.type_desc AS tipo,
           CASE WHEN o.type IN ('U','PK','F','UQ','C','D') THEN '01_ddl.sql'
                ELSE '03_objetos.sql' END AS origen
    FROM sys.objects o
    WHERE o.is_ms_shipped = 0
    UNION ALL
    SELECT 'INDEX' + CASE WHEN i.has_filter = 1 THEN ' (FILTERED)' ELSE '' END,
           CASE WHEN i.name IN ('UX_matricula_reserva_vacante_id', 'IX_seccion_vacantes_disponibles')
                THEN '01_ddl.sql' ELSE '06_planes_ejecucion.sql' END
    FROM sys.indexes i
        INNER JOIN sys.tables t ON t.object_id = i.object_id
    WHERE i.is_primary_key = 0 AND i.is_unique_constraint = 0 AND i.type > 0
)
SELECT origen, tipo, COUNT(*) AS cantidad
FROM objetos
GROUP BY origen, tipo
ORDER BY origen, tipo;

PRINT '@@TABLAS';
-- Tablas con columnas, PK, FK, UNIQUE, CHECK y filas cargadas
SELECT t.name AS tabla,
       (SELECT COUNT(*) FROM sys.columns c WHERE c.object_id = t.object_id) AS columnas,
       (SELECT k.name FROM sys.key_constraints k WHERE k.parent_object_id = t.object_id AND k.type = 'PK') AS pk,
       (SELECT COUNT(*) FROM sys.foreign_keys f WHERE f.parent_object_id = t.object_id) AS fk,
       (SELECT COUNT(*) FROM sys.key_constraints k WHERE k.parent_object_id = t.object_id AND k.type = 'UQ') AS uq,
       (SELECT COUNT(*) FROM sys.check_constraints c WHERE c.parent_object_id = t.object_id) AS ck,
       (SELECT SUM(p.rows) FROM sys.partitions p WHERE p.object_id = t.object_id AND p.index_id IN (0,1)) AS filas
FROM sys.tables t
ORDER BY t.name;

SELECT COUNT(*) AS total_tablas,
       (SELECT COUNT(*) FROM sys.columns c INNER JOIN sys.tables t2 ON t2.object_id = c.object_id) AS total_columnas,
       (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'PK') AS total_pk,
       (SELECT COUNT(*) FROM sys.foreign_keys) AS total_fk,
       (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'UQ') AS total_uq,
       (SELECT COUNT(*) FROM sys.check_constraints) AS total_ck
FROM sys.tables;

PRINT '@@FK';
-- Claves foráneas con sus columnas (las compuestas muestran ambas columnas)
SELECT f.name AS fk, OBJECT_NAME(f.parent_object_id) AS tabla,
       STRING_AGG(cp.name, ', ') WITHIN GROUP (ORDER BY fc.constraint_column_id) AS columnas,
       OBJECT_NAME(f.referenced_object_id) AS referencia,
       STRING_AGG(cr.name, ', ') WITHIN GROUP (ORDER BY fc.constraint_column_id) AS columnas_referencia
FROM sys.foreign_keys f
    INNER JOIN sys.foreign_key_columns fc ON fc.constraint_object_id = f.object_id
    INNER JOIN sys.columns cp ON cp.object_id = fc.parent_object_id     AND cp.column_id = fc.parent_column_id
    INNER JOIN sys.columns cr ON cr.object_id = fc.referenced_object_id AND cr.column_id = fc.referenced_column_id
GROUP BY f.name, f.parent_object_id, f.referenced_object_id
ORDER BY tabla, fk;

PRINT '@@INDICES';
SELECT OBJECT_NAME(i.object_id) AS tabla, i.name AS indice, i.type_desc AS tipo,
       i.is_unique AS unico, ISNULL(i.filter_definition, '') AS filtro,
       CASE WHEN i.name IN ('UX_matricula_reserva_vacante_id', 'IX_seccion_vacantes_disponibles')
                THEN '01_ddl.sql' ELSE '06_planes_ejecucion.sql' END AS origen
FROM sys.indexes i
    INNER JOIN sys.tables t ON t.object_id = i.object_id
WHERE i.is_primary_key = 0 AND i.is_unique_constraint = 0 AND i.type > 0
ORDER BY tabla, indice;

PRINT '@@PROGRAMABLES';
SELECT o.name AS objeto, o.type_desc AS tipo,
       ISNULL(OBJECT_NAME(o.parent_object_id), '') AS tabla,
       FORMAT(o.create_date, 'dd/MM/yyyy HH:mm:ss') AS creado,
       '03_objetos.sql' AS origen
FROM sys.objects o
WHERE o.type IN ('P','FN','IF','TF','V','TR') AND o.is_ms_shipped = 0
ORDER BY o.type_desc, o.name;
GO
