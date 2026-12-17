/* ============================================================
   RutaAcademica — Inventario de objetos leído del catálogo
   Lista cada objeto realmente creado en SQL Server (tablas, columnas,
   restricciones, índices y objetos programables) con su script de origen.
   Lo usa inventario_xlsx.ps1 para armar RutaAcademica_06_InventarioObjetos.xlsx.
   Salida: una fila por objeto, columnas separadas por tabulador.
   ============================================================ */
USE RutaAcademica;
SET NOCOUNT ON;

WITH filas AS (
    -- Tablas
    SELECT 1 AS orden, 'Tabla' AS tipo, t.name AS nombre, t.name AS tabla, '' AS columnas,
           '' AS tipo_dato, 'No aplica' AS permite_null, '' AS tabla_ref, '' AS columna_ref,
           CONCAT('Tabla de usuario; ', (SELECT SUM(p.rows) FROM sys.partitions p
                                         WHERE p.object_id = t.object_id AND p.index_id IN (0, 1)),
                  ' filas tras la carga') AS definicion,
           '01_ddl.sql' AS origen, t.create_date AS creado
    FROM sys.tables t
    UNION ALL
    -- Columnas
    SELECT 2, 'Columna', c.name, t.name, c.name,
           UPPER(ty.name) + CASE
               WHEN ty.name IN ('varchar', 'char', 'nvarchar', 'nchar')
                   THEN '(' + CASE WHEN c.max_length = -1 THEN 'MAX'
                                   WHEN ty.name LIKE 'n%' THEN CAST(c.max_length / 2 AS VARCHAR(10))
                                   ELSE CAST(c.max_length AS VARCHAR(10)) END + ')'
               WHEN ty.name IN ('decimal', 'numeric')
                   THEN CONCAT('(', c.precision, ',', c.scale, ')')
               ELSE '' END,
           CASE WHEN c.is_nullable = 1 THEN 'Sí' ELSE 'No' END, '', '',
           CONCAT_WS('; ',
               CASE WHEN c.is_identity = 1 THEN 'IDENTITY(1,1)' END,
               CASE WHEN dc.definition IS NOT NULL THEN 'DEFAULT ' + dc.definition END),
           '01_ddl.sql', t.create_date
    FROM sys.columns c
        INNER JOIN sys.tables t  ON t.object_id = c.object_id
        INNER JOIN sys.types ty  ON ty.user_type_id = c.user_type_id
        LEFT JOIN sys.default_constraints dc ON dc.object_id = c.default_object_id
    UNION ALL
    -- Claves primarias y restricciones UNIQUE
    SELECT CASE kc.type WHEN 'PK' THEN 3 ELSE 5 END,
           CASE kc.type WHEN 'PK' THEN 'Clave primaria' ELSE 'Restricción UNIQUE' END,
           kc.name, t.name,
           (SELECT STRING_AGG(c.name, ', ') WITHIN GROUP (ORDER BY ic.key_ordinal)
            FROM sys.index_columns ic INNER JOIN sys.columns c
                 ON c.object_id = ic.object_id AND c.column_id = ic.column_id
            WHERE ic.object_id = kc.parent_object_id AND ic.index_id = kc.unique_index_id),
           '', 'No aplica', '', '',
           CASE kc.type WHEN 'PK' THEN 'PRIMARY KEY ' ELSE 'UNIQUE ' END
               + (SELECT type_desc FROM sys.indexes i
                  WHERE i.object_id = kc.parent_object_id AND i.index_id = kc.unique_index_id),
           '01_ddl.sql', kc.create_date
    FROM sys.key_constraints kc
        INNER JOIN sys.tables t ON t.object_id = kc.parent_object_id
    UNION ALL
    -- Claves foráneas (simples y compuestas)
    SELECT 4, 'Clave foránea', fk.name, OBJECT_NAME(fk.parent_object_id),
           STRING_AGG(cp.name, ', ') WITHIN GROUP (ORDER BY fkc.constraint_column_id),
           '', 'No aplica', OBJECT_NAME(fk.referenced_object_id),
           STRING_AGG(cr.name, ', ') WITHIN GROUP (ORDER BY fkc.constraint_column_id),
           CASE WHEN COUNT(*) > 1 THEN 'FOREIGN KEY compuesta' ELSE 'FOREIGN KEY' END
               + '; ON DELETE ' + REPLACE(fk.delete_referential_action_desc, '_', ' '),
           '01_ddl.sql', fk.create_date
    FROM sys.foreign_keys fk
        INNER JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
        INNER JOIN sys.columns cp ON cp.object_id = fkc.parent_object_id     AND cp.column_id = fkc.parent_column_id
        INNER JOIN sys.columns cr ON cr.object_id = fkc.referenced_object_id AND cr.column_id = fkc.referenced_column_id
    GROUP BY fk.name, fk.parent_object_id, fk.referenced_object_id, fk.delete_referential_action_desc, fk.create_date
    UNION ALL
    -- Restricciones CHECK
    SELECT 6, 'Restricción CHECK', cc.name, OBJECT_NAME(cc.parent_object_id),
           ISNULL(COL_NAME(cc.parent_object_id, cc.parent_column_id), '(varias columnas)'),
           '', 'No aplica', '', '', 'CHECK ' + cc.definition, '01_ddl.sql', cc.create_date
    FROM sys.check_constraints cc
    UNION ALL
    -- Restricciones DEFAULT
    SELECT 7, 'Restricción DEFAULT', dc.name, OBJECT_NAME(dc.parent_object_id),
           COL_NAME(dc.parent_object_id, dc.parent_column_id),
           '', 'No aplica', '', '', 'DEFAULT ' + dc.definition, '01_ddl.sql', dc.create_date
    FROM sys.default_constraints dc
    UNION ALL
    -- Índices que no respaldan una PK o UNIQUE
    SELECT 8, 'Índice', i.name, OBJECT_NAME(i.object_id),
           (SELECT STRING_AGG(c.name, ', ') WITHIN GROUP (ORDER BY ic.key_ordinal, ic.index_column_id)
            FROM sys.index_columns ic INNER JOIN sys.columns c
                 ON c.object_id = ic.object_id AND c.column_id = ic.column_id
            WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id AND ic.is_included_column = 0),
           '', 'No aplica', '', '',
           CONCAT_WS('; ',
               CASE WHEN i.is_unique = 1 THEN 'UNIQUE ' ELSE '' END + i.type_desc,
               (SELECT 'INCLUDE (' + STRING_AGG(c.name, ', ') + ')'
                FROM sys.index_columns ic INNER JOIN sys.columns c
                     ON c.object_id = ic.object_id AND c.column_id = ic.column_id
                WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id AND ic.is_included_column = 1),
               CASE WHEN i.has_filter = 1 THEN 'WHERE ' + i.filter_definition END),
           CASE WHEN i.name IN ('UX_matricula_reserva_vacante_id', 'IX_seccion_vacantes_disponibles')
                THEN '01_ddl.sql' ELSE '06_planes_ejecucion.sql' END,
           o.create_date
    FROM sys.indexes i
        INNER JOIN sys.tables o ON o.object_id = i.object_id
    WHERE i.type > 0 AND i.is_primary_key = 0 AND i.is_unique_constraint = 0
    UNION ALL
    -- Vista, funciones, procedimientos y disparadores
    SELECT CASE o.type WHEN 'V' THEN 9 WHEN 'FN' THEN 10 WHEN 'P' THEN 11 ELSE 12 END,
           CASE o.type WHEN 'V' THEN 'Vista' WHEN 'FN' THEN 'Función escalar'
                       WHEN 'P' THEN 'Procedimiento almacenado' ELSE 'Disparador' END,
           o.name, ISNULL(OBJECT_NAME(o.parent_object_id), ''), '', '', 'No aplica', '', '',
           CASE
               WHEN o.type = 'TR' THEN 'AFTER ' + (SELECT STRING_AGG(te.type_desc, ', ')
                                                   FROM sys.trigger_events te WHERE te.object_id = o.object_id) COLLATE DATABASE_DEFAULT
               WHEN o.type IN ('P', 'FN') THEN ISNULL('Parámetros: ' + (SELECT STRING_AGG(
                        p.name + CASE WHEN p.is_output = 1 THEN ' OUTPUT' ELSE '' END, ', ')
                        WITHIN GROUP (ORDER BY p.parameter_id)
                        FROM sys.parameters p WHERE p.object_id = o.object_id AND p.parameter_id > 0) COLLATE DATABASE_DEFAULT,
                        'Sin parámetros')
               ELSE 'Vista sobre ' + (SELECT STRING_AGG(r.referenced_entity_name, ', ')
                                      FROM sys.sql_expression_dependencies r
                                      WHERE r.referencing_id = o.object_id) COLLATE DATABASE_DEFAULT
           END,
           '03_objetos.sql', o.create_date
    FROM sys.objects o
    WHERE o.type IN ('V', 'FN', 'P', 'TR') AND o.is_ms_shipped = 0
)
SELECT orden, tipo, nombre, tabla, ISNULL(columnas, ''), tipo_dato, permite_null,
       tabla_ref, ISNULL(columna_ref, ''), ISNULL(definicion, ''), origen,
       CONVERT(VARCHAR(19), creado, 120)
FROM filas
ORDER BY tabla, orden, nombre;
