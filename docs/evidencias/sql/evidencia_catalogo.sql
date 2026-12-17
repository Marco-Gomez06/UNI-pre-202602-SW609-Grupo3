-- Evidencia: objetos creados en RutaAcademica según el catálogo, por script de origen
USE RutaAcademica;
SELECT @@SERVERNAME AS instancia, DB_NAME() AS base_de_datos,
       CAST(SERVERPROPERTY('ProductVersion') AS VARCHAR(20)) AS version,
       FORMAT(SYSDATETIME(), 'dd/MM/yyyy HH:mm:ss') AS fecha_verificacion;

WITH objetos AS (
    SELECT o.type_desc AS tipo,
           CASE WHEN o.type IN ('U','PK','F','UQ','C','D') THEN '01_ddl.sql' ELSE '03_objetos.sql' END AS origen
    FROM sys.objects o
    WHERE o.is_ms_shipped = 0
    UNION ALL
    SELECT 'INDEX' + CASE WHEN i.has_filter = 1 THEN ' (FILTERED)' ELSE '' END,
           CASE WHEN i.name IN ('UX_matricula_reserva_vacante_id', 'IX_seccion_vacantes_disponibles')
                THEN '01_ddl.sql' ELSE '06_planes_ejecucion.sql' END
    FROM sys.indexes i INNER JOIN sys.tables t ON t.object_id = i.object_id
    WHERE i.is_primary_key = 0 AND i.is_unique_constraint = 0 AND i.type > 0
)
SELECT origen,
       SUM(CASE WHEN tipo = 'USER_TABLE' THEN 1 ELSE 0 END)             AS tablas,
       SUM(CASE WHEN tipo = 'PRIMARY_KEY_CONSTRAINT' THEN 1 ELSE 0 END) AS pk,
       SUM(CASE WHEN tipo = 'FOREIGN_KEY_CONSTRAINT' THEN 1 ELSE 0 END) AS fk,
       SUM(CASE WHEN tipo = 'UNIQUE_CONSTRAINT' THEN 1 ELSE 0 END)      AS uq,
       SUM(CASE WHEN tipo = 'CHECK_CONSTRAINT' THEN 1 ELSE 0 END)       AS ck,
       SUM(CASE WHEN tipo = 'DEFAULT_CONSTRAINT' THEN 1 ELSE 0 END)     AS df,
       SUM(CASE WHEN tipo LIKE 'INDEX%' THEN 1 ELSE 0 END)              AS indices,
       SUM(CASE WHEN tipo = 'VIEW' THEN 1 ELSE 0 END)                   AS vistas,
       SUM(CASE WHEN tipo = 'SQL_SCALAR_FUNCTION' THEN 1 ELSE 0 END)    AS funciones,
       SUM(CASE WHEN tipo = 'SQL_STORED_PROCEDURE' THEN 1 ELSE 0 END)   AS procedimientos,
       SUM(CASE WHEN tipo = 'SQL_TRIGGER' THEN 1 ELSE 0 END)            AS disparadores,
       (SELECT COUNT(*) FROM sys.columns c INNER JOIN sys.tables x ON x.object_id = c.object_id
        WHERE origen = '01_ddl.sql')                                     AS columnas
FROM objetos GROUP BY origen ORDER BY origen;

SELECT f.name AS fk_compuesta, OBJECT_NAME(f.parent_object_id) AS tabla,
       STRING_AGG(cp.name, ', ') WITHIN GROUP (ORDER BY fc.constraint_column_id) AS columnas, OBJECT_NAME(f.referenced_object_id) AS referencia
FROM sys.foreign_keys f
    INNER JOIN sys.foreign_key_columns fc ON fc.constraint_object_id = f.object_id
    INNER JOIN sys.columns cp ON cp.object_id = fc.parent_object_id AND cp.column_id = fc.parent_column_id
GROUP BY f.name, f.parent_object_id, f.referenced_object_id
HAVING COUNT(*) > 1
ORDER BY tabla, fk_compuesta;
