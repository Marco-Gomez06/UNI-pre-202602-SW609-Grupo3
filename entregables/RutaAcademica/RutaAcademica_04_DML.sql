-- ============================================================
-- RutaAcademica — DML: datos de prueba
-- Reúne, en este orden: 02_dml.sql, 02b_dml_complementario.sql (carpeta scripts/sql del repositorio).
-- Requiere haber ejecutado antes los archivos anteriores de la entrega. Ejecutar con QUOTED_IDENTIFIER ON (sqlcmd -I).
-- ============================================================

-- >>>>> Inicio de 02_dml.sql
-- ============================================================
-- RutaAcademica — DML de datos de prueba
-- Orden de inserción respeta las dependencias de FK
-- ============================================================

USE RutaAcademica;
GO

-- ============================================================
-- Usuarios
-- ============================================================
INSERT INTO usuario (correo_institucional, contrasena_hash, rol, activo) VALUES
('admin@uni.edu.pe',         '$2b$12$admin_hash_placeholder',    'ADMIN',     1),
('gestion01@uni.edu.pe',     '$2b$12$gestion01_hash_placeholder','GESTION',   1),
('docente.ramirez@uni.edu.pe','$2b$12$ramirez_hash_placeholder', 'DOCENTE',   1),
('docente.torres@uni.edu.pe', '$2b$12$torres_hash_placeholder',  'DOCENTE',   1),
('docente.vega@uni.edu.pe',   '$2b$12$vega_hash_placeholder',    'DOCENTE',   1),
('20191234a@uni.edu.pe',      '$2b$12$est01_hash_placeholder',   'ESTUDIANTE',1),
('20191235b@uni.edu.pe',      '$2b$12$est02_hash_placeholder',   'ESTUDIANTE',1),
('20191236c@uni.edu.pe',      '$2b$12$est03_hash_placeholder',   'ESTUDIANTE',1),
('20191237d@uni.edu.pe',      '$2b$12$est04_hash_placeholder',   'ESTUDIANTE',1),
('20191238e@uni.edu.pe',      '$2b$12$est05_hash_placeholder',   'ESTUDIANTE',1);
GO

-- ============================================================
-- Facultades
-- ============================================================
INSERT INTO facultad (codigo, nombre) VALUES
('FIIS', 'Facultad de Ingeniería Industrial y de Sistemas'),
('FIC',  'Facultad de Ingeniería Civil'),
('FIEECS', 'Facultad de Ingeniería Eléctrica, Electrónica y Ciencias de la Computación');
GO

-- ============================================================
-- Planes de estudio
-- ============================================================
INSERT INTO plan_estudio (facultad_id, nombre_carrera, total_creditos, numero_ciclos, estado) VALUES
(1, 'Ingeniería de Software',              220, 10, 'ACTIVO'),
(1, 'Ingeniería de Sistemas de Información', 215, 10, 'ACTIVO'),
(3, 'Ciencias de la Computación',          210, 10, 'ACTIVO');
GO

-- ============================================================
-- Cursos
-- ============================================================
INSERT INTO curso (codigo, nombre, creditos, horas_teoria, horas_practica, horas_laboratorio, estado) VALUES
('SW609',  'Sistemas de Gestión de Base de Datos', 4, 2, 2, 0, 'ACTIVO'),
('SW501',  'Algoritmos y Estructura de Datos',      4, 2, 2, 0, 'ACTIVO'),
('SW502',  'Programación Orientada a Objetos',      4, 2, 0, 2, 'ACTIVO'),
('SW603',  'Ingeniería de Software I',              4, 2, 2, 0, 'ACTIVO'),
('SW604',  'Base de Datos I',                       4, 2, 2, 0, 'ACTIVO'),
('SW605',  'Redes de Computadoras',                 3, 2, 1, 0, 'ACTIVO'),
('SW701',  'Ingeniería de Software II',             4, 2, 2, 0, 'ACTIVO'),
('SW702',  'Seguridad Informática',                 3, 2, 1, 0, 'ACTIVO'),
('SW801',  'Proyecto de Tesis I',                   4, 2, 2, 0, 'ACTIVO'),
('MAT101', 'Cálculo I',                             4, 3, 1, 0, 'ACTIVO');
GO

-- ============================================================
-- Relación plan – curso
-- ============================================================
INSERT INTO plan_curso (plan_estudio_id, curso_id, ciclo_sugerido, es_obligatorio) VALUES
(1, 1, 6, 1), -- SW609 en Ing. Software, ciclo 6
(1, 2, 2, 1), -- SW501
(1, 3, 3, 1), -- SW502
(1, 4, 5, 1), -- SW603
(1, 5, 5, 1), -- SW604
(1, 6, 5, 1), -- SW605
(1, 7, 7, 1), -- SW701
(1, 8, 7, 1), -- SW702
(1, 9, 9, 1), -- SW801
(1,10, 1, 1); -- MAT101
GO

-- ============================================================
-- Prerrequisitos
-- ============================================================
INSERT INTO prerrequisito (curso_id, curso_requisito_id) VALUES
(1, 5), -- SW609 requiere SW604
(5, 2), -- SW604 requiere SW501
(7, 4), -- SW701 requiere SW603
(4, 3); -- SW603 requiere SW502
GO

-- ============================================================
-- Ciclos académicos
-- ============================================================
INSERT INTO ciclo_academico
    (periodo, fecha_inicio, fecha_fin, fecha_inicio_matricula, fecha_fin_matricula,
     fecha_inicio_evaluaciones, fecha_fin_evaluaciones, estado)
VALUES
('2026-1', '2026-04-07', '2026-07-25',
 '2026-03-10 08:00', '2026-03-20 18:00',
 '2026-06-15', '2026-07-25', 'CERRADO'),
('2026-2', '2026-08-11', '2026-11-28',
 '2026-07-21 08:00', '2026-07-31 18:00',
 '2026-10-20', '2026-11-28', 'ACTIVO');
GO

-- ============================================================
-- Turnos de matrícula (ciclo 2026-2)
-- ============================================================
INSERT INTO turno_matricula
    (ciclo_academico_id, numero_turno, promedio_minimo, promedio_maximo,
     tope_creditos, fecha_hora_inicio, fecha_hora_fin)
VALUES
(2, 1, 14.00, 20.00, 28, '2026-07-21 08:00', '2026-07-21 23:59'),
(2, 2, 12.00, 13.99, 26, '2026-07-22 08:00', '2026-07-22 23:59'),
(2, 3, 10.00, 11.99, 24, '2026-07-23 08:00', '2026-07-23 23:59'),
(2, 4,  8.00,  9.99, 20, '2026-07-24 08:00', '2026-07-24 23:59'),
(2, 5,  0.00,  7.99, 15, '2026-07-25 08:00', '2026-07-25 23:59');
GO

-- ============================================================
-- Docentes
-- ============================================================
INSERT INTO docente (usuario_id, facultad_id, codigo, nombres, apellidos, regimen_dedicacion, categoria) VALUES
(3, 1, 'D-0101', 'Carlos Alberto', 'Ramírez Flores',   'TIEMPO_COMPLETO', 'PRINCIPAL'),
(4, 1, 'D-0102', 'María Elena',    'Torres Gutiérrez', 'TIEMPO_COMPLETO', 'ASOCIADO'),
(5, 1, 'D-0103', 'Jorge Luis',     'Vega Palacios',    'TIEMPO_PARCIAL',  'AUXILIAR');
GO

-- ============================================================
-- Aulas
-- ============================================================
INSERT INTO aula (facultad_id, codigo, nombre, ubicacion, capacidad, tipo) VALUES
(1, 'FIIS-A101', 'Aula A101',         'Pabellón A, Piso 1', 40, 'TEORIA'),
(1, 'FIIS-A102', 'Aula A102',         'Pabellón A, Piso 1', 40, 'TEORIA'),
(1, 'FIIS-LAB01','Laboratorio Lab-01','Pabellón B, Piso 2', 30, 'LABORATORIO'),
(1, 'FIIS-B201', 'Aula B201',         'Pabellón B, Piso 2', 50, 'TEORIA');
GO

-- ============================================================
-- Secciones (ciclo 2026-2)
-- ============================================================
INSERT INTO seccion
    (curso_id, ciclo_academico_id, docente_id, aula_id, codigo_seccion,
     vacantes_totales, vacantes_disponibles, modalidad)
VALUES
(1, 2, 1, 1, 'A', 40, 15, 'PRESENCIAL'), -- SW609-A: Ramírez, aula A101
(1, 2, 2, 2, 'B', 40, 22, 'PRESENCIAL'), -- SW609-B: Torres, aula A102
(5, 2, 1, 1, 'A', 40, 10, 'PRESENCIAL'), -- SW604-A
(2, 2, 3, 4, 'A', 50, 30, 'HIBRIDA');   -- SW501-A: Vega, aula B201
GO

-- ============================================================
-- Horarios de secciones
-- ============================================================
INSERT INTO horario_seccion (seccion_id, dia_semana, hora_inicio, hora_fin, tipo_sesion) VALUES
(1, 2, '10:00', '12:00', 'TEORIA'),     -- SW609-A: martes 10-12
(1, 4, '10:00', '12:00', 'PRACTICA'),   -- SW609-A: jueves 10-12
(2, 2, '14:00', '16:00', 'TEORIA'),     -- SW609-B: martes 14-16
(2, 4, '14:00', '16:00', 'PRACTICA'),   -- SW609-B: jueves 14-16
(3, 1, '08:00', '10:00', 'TEORIA'),     -- SW604-A: lunes 8-10
(3, 3, '08:00', '10:00', 'PRACTICA'),   -- SW604-A: miércoles 8-10
(4, 1, '10:00', '12:00', 'TEORIA'),     -- SW501-A: lunes 10-12
(4, 3, '10:00', '12:00', 'PRACTICA');   -- SW501-A: miércoles 10-12
GO

-- ============================================================
-- Estudiantes
-- ============================================================
INSERT INTO estudiante
    (usuario_id, plan_estudio_id, codigo, nombres, apellidos,
     ciclo_actual, promedio_ponderado, estado_academico)
VALUES
(6,  1, '20191234A', 'Lucía',    'Mendoza Torres',    6, 15.50, 'REGULAR'),
(7,  1, '20191235B', 'Rodrigo',  'Silva Paredes',     6, 12.80, 'REGULAR'),
(8,  1, '20191236C', 'Valeria',  'Castro Quispe',     6, 11.20, 'REPITENCIA_2'),
(9,  1, '20191237D', 'Sebastián','Flores Mamani',     5,  9.40, 'REPITENCIA_3'),
(10, 1, '20191238E', 'Gabriela', 'Rojas Ccencho',     6, 14.10, 'REGULAR');
GO

-- ============================================================
-- Reservas de vacante
-- ============================================================
INSERT INTO reserva_vacante
    (estudiante_id, seccion_id, fecha_reserva, fecha_vencimiento, estado)
VALUES
(1, 1, '2026-07-21 08:05', '2026-07-21 08:20', 'CONFIRMADA'),
(2, 1, '2026-07-22 08:10', '2026-07-22 08:25', 'CONFIRMADA'),
(3, 2, '2026-07-23 09:00', '2026-07-23 09:15', 'CONFIRMADA'),
(4, 2, '2026-07-25 08:30', '2026-07-25 08:45', 'CONFIRMADA'),
(5, 1, '2026-07-22 08:50', '2026-07-22 09:05', 'CONFIRMADA');
GO

-- ============================================================
-- Matrículas
-- ============================================================
INSERT INTO matricula
    (estudiante_id, seccion_id, reserva_vacante_id, usuario_registra_id,
     tipo_registro, numero_matricula_curso, estado, fecha_matricula)
VALUES
(1, 1, 1, 6,  'REGULAR', 1, 'MATRICULADO', '2026-07-21 08:21'),
(2, 1, 2, 7,  'REGULAR', 2, 'MATRICULADO', '2026-07-22 08:26'),
(3, 2, 3, 8,  'REGULAR', 2, 'MATRICULADO', '2026-07-23 09:16'),
(4, 2, 4, 9,  'REGULAR', 3, 'MATRICULADO', '2026-07-25 08:46'),
(5, 1, 5, 10, 'REGULAR', 1, 'MATRICULADO', '2026-07-22 09:06');
GO

-- ============================================================
-- Evaluaciones
-- ============================================================
INSERT INTO evaluacion (seccion_id, nombre, fecha, peso_porcentual) VALUES
(1, 'Práctica Calificada 1', '2026-09-05', 15.00),
(1, 'Práctica Calificada 2', '2026-10-10', 15.00),
(1, 'Examen Parcial',        '2026-10-17', 30.00),
(1, 'Práctica Calificada 3', '2026-11-07', 15.00),
(1, 'Examen Final',          '2026-11-21', 25.00),
(2, 'Práctica Calificada 1', '2026-09-05', 15.00),
(2, 'Examen Parcial',        '2026-10-17', 35.00),
(2, 'Examen Final',          '2026-11-21', 50.00);
GO

-- ============================================================
-- Calificaciones
-- ============================================================
INSERT INTO calificacion (evaluacion_id, matricula_id, seccion_id, nota, fecha_registro)
SELECT v.evaluacion_id, v.matricula_id, ev.seccion_id, v.nota, v.fecha_registro
FROM (VALUES
-- Sección 1 (SW609-A)
(1, 1, 16.00, '2026-09-05 23:00'), -- Lucía PC1
(1, 2, 12.00, '2026-09-05 23:00'), -- Rodrigo PC1
(1, 5, 15.00, '2026-09-05 23:00'), -- Gabriela PC1
(2, 1, 17.00, '2026-10-10 23:00'), -- Lucía PC2
(2, 2, 11.50, '2026-10-10 23:00'), -- Rodrigo PC2
(2, 5, 14.00, '2026-10-10 23:00'), -- Gabriela PC2
(3, 1, 18.00, '2026-10-17 23:00'), -- Lucía EP
(3, 2,  9.00, '2026-10-17 23:00'), -- Rodrigo EP
(3, 5, 15.50, '2026-10-17 23:00')
) AS v (evaluacion_id, matricula_id, nota, fecha_registro)
    INNER JOIN evaluacion ev ON ev.evaluacion_id = v.evaluacion_id; -- Gabriela EP
GO

-- ============================================================
-- Sesiones de clase
-- ============================================================
INSERT INTO sesion_clase (seccion_id, fecha, tema) VALUES
(1, '2026-08-12', 'Introducción a los SGBD relacionales y no relacionales'),
(1, '2026-08-14', 'Modelo entidad-relación lógico y físico'),
(1, '2026-08-19', 'SQL: DDL — CREATE TABLE y restricciones'),
(1, '2026-08-21', 'SQL: DML — INSERT, UPDATE, DELETE'),
(1, '2026-08-26', 'Normalización hasta 3FN'),
(1, '2026-09-02', 'Consultas avanzadas: JOINs y subconsultas'),
(2, '2026-08-12', 'Introducción a los SGBD relacionales y no relacionales'),
(2, '2026-08-14', 'Modelo entidad-relación lógico y físico');
GO

-- ============================================================
-- Asistencias
-- ============================================================
INSERT INTO asistencia (sesion_clase_id, matricula_id, seccion_id, estado)
SELECT v.sesion_clase_id, v.matricula_id, sc.seccion_id, v.estado
FROM (VALUES
-- Sección 1 (sesiones 1-6)
(1, 1, 'PRESENTE'), (1, 2, 'PRESENTE'), (1, 5, 'PRESENTE'),
(2, 1, 'PRESENTE'), (2, 2, 'AUSENTE'),  (2, 5, 'PRESENTE'),
(3, 1, 'PRESENTE'), (3, 2, 'TARDANZA'), (3, 5, 'PRESENTE'),
(4, 1, 'PRESENTE'), (4, 2, 'AUSENTE'),  (4, 5, 'JUSTIFICADO'),
(5, 1, 'PRESENTE'), (5, 2, 'AUSENTE'),  (5, 5, 'PRESENTE'),
(6, 1, 'PRESENTE'), (6, 2, 'PRESENTE'), (6, 5, 'PRESENTE')
) AS v (sesion_clase_id, matricula_id, estado)
    INNER JOIN sesion_clase sc ON sc.sesion_clase_id = v.sesion_clase_id;
GO

-- ============================================================
-- Indicadores de riesgo
-- ============================================================
INSERT INTO indicador_riesgo
    (matricula_id, nota_promedio_parcial, porcentaje_asistencia, nivel_riesgo, fecha_calculo)
VALUES
(1, 17.00, 100.00, 'BAJO',  '2026-10-18 06:00'), -- Lucía
(2,  9.00,  50.00, 'ALTO',  '2026-10-18 06:00'), -- Rodrigo
(5, 15.00, 83.33,  'BAJO',  '2026-10-18 06:00'); -- Gabriela
GO

-- ============================================================
-- Alertas de riesgo
-- ============================================================
INSERT INTO alerta_riesgo (matricula_id, docente_id, fecha_generacion, motivo, estado) VALUES
(2, 1, '2026-10-18 06:05', 'AMBOS',       'ACTIVA'),   -- Rodrigo: nota baja + inasistencia
(3, 2, '2026-10-18 06:05', 'NOTA_BAJA',   'ACTIVA'),   -- Valeria
(4, 2, '2026-10-18 06:05', 'INASISTENCIA','ACTIVA');   -- Sebastián
GO

-- ============================================================
-- Asignación de tutor
-- ============================================================
INSERT INTO asignacion_tutor
    (docente_id, estudiante_id, ciclo_academico_id, fecha_asignacion, estado)
VALUES
(1, 2, 2, '2026-10-19', 'VIGENTE'), -- Ramírez tutora a Rodrigo
(2, 3, 2, '2026-10-19', 'VIGENTE'), -- Torres tutora a Valeria
(2, 4, 2, '2026-10-19', 'VIGENTE'); -- Torres tutora a Sebastián
GO

-- ============================================================
-- Sesiones de tutoría
-- ============================================================
INSERT INTO sesion_tutoria
    (asignacion_tutor_id, fecha, duracion_minutos, temas_tratados, compromisos)
VALUES
(1, '2026-10-22 12:00', 60,
 'Revisión de errores en el examen parcial; estrategias de estudio para SQL',
 'Rodrigo se compromete a asistir a las asesorías de los viernes y entregar los laboratorios pendientes.'),
(2, '2026-10-22 13:00', 45,
 'Análisis de nota parcial baja; plan de recuperación para el examen final',
 'Valeria presentará resúmenes semanales del avance en los temas de riesgo.'),
(3, '2026-10-23 10:00', 60,
 'Plan de asistencia y estrategias de recuperación académica',
 'Sebastián justificará ausencias pasadas y se compromete a asistir al 100% desde esta semana.');
GO

-- ============================================================
-- Demanda insatisfecha
-- ============================================================
INSERT INTO demanda_insatisfecha (seccion_id, estudiante_id, fecha_intento, motivo) VALUES
(1, 4, '2026-07-21 08:30', 'SIN_VACANTES'),
(3, 2, '2026-07-22 08:40', 'SIN_VACANTES');
GO

-- ============================================================
-- Ampliación de vacantes
-- ============================================================
INSERT INTO ampliacion_vacantes
    (seccion_id, usuario_solicita_id, usuario_aprueba_id, cantidad_solicitada,
     cantidad_aprobada, motivo, estado, fecha_solicitud, fecha_resolucion)
VALUES
(1, 2, 1, 10, 10,
 'Alta demanda insatisfecha: 15 estudiantes sin vacante en SW609-A',
 'APROBADA', '2026-07-22 09:00', '2026-07-22 11:00');
GO

-- ============================================================
-- Parámetros de sistema
-- ============================================================
INSERT INTO parametro_sistema
    (clave, valor, descripcion, usuario_modifica_id, fecha_modificacion)
VALUES
('TIEMPO_RESERVA_MINUTOS',     '15',
 'Minutos máximos que una vacante puede estar reservada sin confirmación.',
 1, '2026-07-20 10:00'),
('UMBRAL_ALERTA_NOTA',         '10.5',
 'Nota promedio parcial por debajo de la cual se genera alerta de riesgo.',
 1, '2026-07-20 10:00'),
('UMBRAL_ALERTA_ASISTENCIA',   '70',
 'Porcentaje de asistencia por debajo del cual se genera alerta de riesgo.',
 1, '2026-07-20 10:00');
GO

-- ============================================================
-- Auditoría (ejemplos de trazabilidad)
-- ============================================================
INSERT INTO auditoria (usuario_id, tabla_afectada, registro_afectado, operacion, fecha_hora, detalle)
VALUES
(1, 'ampliacion_vacantes', '1', 'INSERT',
 '2026-07-22 09:00', 'Solicitud de ampliación para sección SW609-A. Cantidad: 10.'),
(1, 'ampliacion_vacantes', '1', 'UPDATE',
 '2026-07-22 11:00', 'Estado cambiado de PENDIENTE a APROBADA. Aprobado por usuario_id=1.'),
(6, 'matricula', '1', 'INSERT',
 '2026-07-21 08:21', 'Matrícula regular de estudiante 20191234A en SW609-A, ciclo 2026-2.');
GO
GO
-- <<<<< Fin de 02_dml.sql

-- >>>>> Inicio de 02b_dml_complementario.sql
-- ============================================================
-- RutaAcademica — DML complementario (Parte 2B)
-- Historial de ciclos anteriores, más estudiantes, repitentes,
-- calificaciones y asistencias para los reportes del TF1.
-- Se ejecuta después de la Parte 2 y conserva sus identificadores.
-- ============================================================

USE RutaAcademica;
GO

-- ------------------------------------------------------------
-- Ciclo académico anterior (id 3)
-- ------------------------------------------------------------
INSERT INTO ciclo_academico
    (periodo, fecha_inicio, fecha_fin, fecha_inicio_matricula, fecha_fin_matricula,
     fecha_inicio_evaluaciones, fecha_fin_evaluaciones, estado)
VALUES
('2025-2', '2025-08-11', '2025-11-29',
 '2025-07-21 08:00', '2025-07-31 18:00',
 '2025-10-20', '2025-11-29', 'CERRADO');
GO

-- ------------------------------------------------------------
-- Usuarios: 10 estudiantes (ids 11-20) y 2 docentes (ids 21-22)
-- ------------------------------------------------------------
INSERT INTO usuario (correo_institucional, contrasena_hash, rol, activo) VALUES
('20201101f@uni.edu.pe', '$2b$12$est06_hash_placeholder', 'ESTUDIANTE', 1),
('20201102g@uni.edu.pe', '$2b$12$est07_hash_placeholder', 'ESTUDIANTE', 1),
('20201103h@uni.edu.pe', '$2b$12$est08_hash_placeholder', 'ESTUDIANTE', 1),
('20201104j@uni.edu.pe', '$2b$12$est09_hash_placeholder', 'ESTUDIANTE', 1),
('20201105k@uni.edu.pe', '$2b$12$est10_hash_placeholder', 'ESTUDIANTE', 1),
('20201106l@uni.edu.pe', '$2b$12$est11_hash_placeholder', 'ESTUDIANTE', 1),
('20201107m@uni.edu.pe', '$2b$12$est12_hash_placeholder', 'ESTUDIANTE', 1),
('20201108n@uni.edu.pe', '$2b$12$est13_hash_placeholder', 'ESTUDIANTE', 1),
('20201109p@uni.edu.pe', '$2b$12$est14_hash_placeholder', 'ESTUDIANTE', 1),
('20201110q@uni.edu.pe', '$2b$12$est15_hash_placeholder', 'ESTUDIANTE', 1),
('docente.huaman@uni.edu.pe',  '$2b$12$huaman_hash_placeholder',  'DOCENTE', 1),
('docente.salinas@uni.edu.pe', '$2b$12$salinas_hash_placeholder', 'DOCENTE', 1);
GO

-- ------------------------------------------------------------
-- Docentes (ids 4-5). El docente 5 no tiene secciones en 2026-2.
-- ------------------------------------------------------------
INSERT INTO docente (usuario_id, facultad_id, codigo, nombres, apellidos, regimen_dedicacion, categoria) VALUES
(21, 1, 'D-0104', 'Ana Lucía', 'Huamán Rojas',  'TIEMPO_COMPLETO', 'ASOCIADO'),
(22, 1, 'D-0105', 'Pedro',     'Salinas Cueva', 'TIEMPO_PARCIAL',  'AUXILIAR');
GO

-- ------------------------------------------------------------
-- Estudiantes (ids 6-15). usuario_id = estudiante_id + 5
-- ------------------------------------------------------------
INSERT INTO estudiante
    (usuario_id, plan_estudio_id, codigo, nombres, apellidos,
     ciclo_actual, promedio_ponderado, estado_academico)
VALUES
(11, 1, '20201101F', 'Diego',    'Paredes Luna',     5, 13.20, 'REGULAR'),
(12, 1, '20201102G', 'Camila',   'Huerta Ríos',      5, 10.80, 'REPITENCIA_2'),
(13, 1, '20201103H', 'Mateo',    'Salazar Vílchez',  4,  8.90, 'REPITENCIA_3'),
(14, 1, '20201104J', 'Andrea',   'Poma Chávez',      5, 16.40, 'REGULAR'),
(15, 1, '20201105K', 'Joaquín',  'Ríos Herrera',     4,  7.60, 'REPITENCIA_3'),
(16, 1, '20201106L', 'Fernanda', 'Lazo Medina',      3, 12.10, 'REGULAR'),
(17, 1, '20201107M', 'Nicolás',  'Cárdenas Soto',    3, 11.50, 'REPITENCIA_2'),
(18, 1, '20201108N', 'Ximena',   'Quispe Arias',     5, 14.70, 'REGULAR'),
(19, 1, '20201109P', 'Bruno',    'Aguilar Neyra',    4,  9.80, 'REGULAR'),
(20, 1, '20201110Q', 'Renata',   'Villanueva Paz',   3, 13.60, 'REGULAR');
GO

-- ------------------------------------------------------------
-- Prerrequisitos adicionales del plan
-- ------------------------------------------------------------
INSERT INTO prerrequisito (curso_id, curso_requisito_id) VALUES
(9, 7),  -- SW801 requiere SW701
(8, 6);  -- SW702 requiere SW605
GO

-- ------------------------------------------------------------
-- Secciones de ciclos cerrados (ids 5-12) y nuevas del ciclo activo (ids 13-14)
-- ------------------------------------------------------------
INSERT INTO seccion
    (curso_id, ciclo_academico_id, docente_id, aula_id, codigo_seccion,
     vacantes_totales, vacantes_disponibles, modalidad)
VALUES
-- 2025-2 (ciclo 3)
(1, 3, 2, 2, 'A', 40,  0, 'PRESENCIAL'),  -- 5:  SW609-A
(5, 3, 1, 1, 'A', 40,  0, 'PRESENCIAL'),  -- 6:  SW604-A
(2, 3, 3, 4, 'A', 50,  0, 'HIBRIDA'),     -- 7:  SW501-A
-- 2026-1 (ciclo 1)
(1, 1, 2, 2, 'A', 40,  0, 'PRESENCIAL'),  -- 8:  SW609-A
(5, 1, 1, 1, 'A', 40,  0, 'PRESENCIAL'),  -- 9:  SW604-A
(2, 1, 3, 4, 'A', 50,  0, 'HIBRIDA'),     -- 10: SW501-A
(3, 1, 4, 3, 'A', 30,  0, 'PRESENCIAL'),  -- 11: SW502-A
(4, 1, 4, 2, 'B', 40,  0, 'PRESENCIAL'),  -- 12: SW603-B
-- 2026-2 (ciclo 2, activo)
(3, 2, 4, 3, 'A', 30, 12, 'PRESENCIAL'),  -- 13: SW502-A
(4, 2, 4, 2, 'C', 35, 13, 'PRESENCIAL');  -- 14: SW603-C (aula de 40, admite ampliación)
GO

INSERT INTO horario_seccion (seccion_id, dia_semana, hora_inicio, hora_fin, tipo_sesion) VALUES
(13, 2, '08:00', '10:00', 'LABORATORIO'),  -- SW502-A: martes 8-10
(13, 5, '08:00', '10:00', 'TEORIA'),       -- SW502-A: viernes 8-10
(14, 1, '14:00', '16:00', 'TEORIA'),       -- SW603-C: lunes 14-16
(14, 3, '14:00', '16:00', 'PRACTICA');     -- SW603-C: miércoles 14-16
GO

-- ------------------------------------------------------------
-- Historial de matrículas (ids 6-36) y matrículas nuevas del ciclo activo (ids 37-47)
-- usuario_registra_id = usuario del propio estudiante
-- ------------------------------------------------------------
INSERT INTO matricula
    (estudiante_id, seccion_id, reserva_vacante_id, usuario_registra_id,
     tipo_registro, numero_matricula_curso, estado, nota_final, fecha_matricula)
VALUES
-- 2025-2
( 4, 5, NULL,  9, 'REGULAR', 1, 'DESAPROBADO',  7.50, '2025-07-25 08:40'), -- 6
( 4, 6, NULL,  9, 'REGULAR', 1, 'APROBADO',    11.00, '2025-07-25 08:41'), -- 7
( 3, 6, NULL,  8, 'REGULAR', 1, 'APROBADO',    12.50, '2025-07-23 09:10'), -- 8
( 2, 6, NULL,  7, 'REGULAR', 1, 'APROBADO',    13.00, '2025-07-22 08:20'), -- 9
( 1, 6, NULL,  6, 'REGULAR', 1, 'APROBADO',    17.00, '2025-07-21 08:10'), -- 10
( 5, 6, NULL, 10, 'REGULAR', 1, 'APROBADO',    15.50, '2025-07-22 08:55'), -- 11
(10, 6, NULL, 15, 'REGULAR', 1, 'DESAPROBADO',  6.00, '2025-07-25 09:00'), -- 12
(10, 7, NULL, 15, 'REGULAR', 1, 'APROBADO',    10.50, '2025-07-25 09:01'), -- 13
( 8, 7, NULL, 13, 'REGULAR', 1, 'DESAPROBADO',  8.00, '2025-07-24 08:30'), -- 14
( 7, 7, NULL, 12, 'REGULAR', 1, 'APROBADO',    12.00, '2025-07-23 08:15'), -- 15
( 6, 7, NULL, 11, 'REGULAR', 1, 'APROBADO',    14.00, '2025-07-22 08:05'), -- 16
( 9, 7, NULL, 14, 'REGULAR', 1, 'APROBADO',    17.50, '2025-07-21 08:02'), -- 17
(13, 7, NULL, 18, 'REGULAR', 1, 'APROBADO',    15.00, '2025-07-21 08:30'), -- 18
(14, 7, NULL, 19, 'REGULAR', 1, 'DESAPROBADO',  9.00, '2025-07-24 08:45'), -- 19
-- 2026-1
( 4, 8, NULL,  9, 'REGULAR', 2, 'DESAPROBADO',  8.00, '2026-03-14 08:20'), -- 20
( 2, 8, NULL,  7, 'REGULAR', 1, 'DESAPROBADO',  9.50, '2026-03-11 08:15'), -- 21
( 3, 8, NULL,  8, 'REGULAR', 1, 'DESAPROBADO', 10.00, '2026-03-12 08:40'), -- 22
(10, 9, NULL, 15, 'REGULAR', 2, 'DESAPROBADO',  7.00, '2026-03-14 09:10'), -- 23
( 7, 9, NULL, 12, 'REGULAR', 1, 'DESAPROBADO',  9.00, '2026-03-12 09:00'), -- 24
( 6, 9, NULL, 11, 'REGULAR', 1, 'APROBADO',    13.50, '2026-03-11 08:30'), -- 25
( 9, 9, NULL, 14, 'REGULAR', 1, 'APROBADO',    18.00, '2026-03-10 08:05'), -- 26
(13, 9, NULL, 18, 'REGULAR', 1, 'APROBADO',    14.50, '2026-03-10 08:20'), -- 27
( 8,10, NULL, 13, 'REGULAR', 2, 'DESAPROBADO',  9.50, '2026-03-14 08:35'), -- 28
(14,10, NULL, 19, 'REGULAR', 2, 'APROBADO',    11.00, '2026-03-13 08:25'), -- 29
(11,10, NULL, 16, 'REGULAR', 1, 'APROBADO',    12.50, '2026-03-11 09:20'), -- 30
(12,10, NULL, 17, 'REGULAR', 1, 'DESAPROBADO',  8.50, '2026-03-12 09:30'), -- 31
(15,10, NULL, 20, 'REGULAR', 1, 'APROBADO',    14.00, '2026-03-11 09:40'), -- 32
( 1,12, NULL,  6, 'REGULAR', 1, 'APROBADO',    16.00, '2026-03-10 08:12'), -- 33
(11,11, NULL, 16, 'REGULAR', 1, 'APROBADO',    13.00, '2026-03-11 09:25'), -- 34
(15,11, NULL, 20, 'REGULAR', 1, 'APROBADO',    15.00, '2026-03-11 09:45'), -- 35
(12,11, NULL, 17, 'REGULAR', 1, 'DESAPROBADO',  9.00, '2026-03-12 09:35'), -- 36
-- 2026-2 (ciclo activo)
(10, 3, NULL, 15, 'REGULAR', 3, 'MATRICULADO', NULL, '2026-07-25 08:10'), -- 37
( 7, 3, NULL, 12, 'REGULAR', 2, 'MATRICULADO', NULL, '2026-07-23 08:50'), -- 38
( 8, 4, NULL, 13, 'REGULAR', 3, 'MATRICULADO', NULL, '2026-07-24 08:12'), -- 39
(12, 4, NULL, 17, 'REGULAR', 2, 'MATRICULADO', NULL, '2026-07-23 09:05'), -- 40
( 6, 2, NULL, 11, 'REGULAR', 1, 'MATRICULADO', NULL, '2026-07-22 08:12'), -- 41
( 9, 1, NULL, 14, 'REGULAR', 1, 'MATRICULADO', NULL, '2026-07-21 08:04'), -- 42
(13, 2, NULL, 18, 'REGULAR', 1, 'MATRICULADO', NULL, '2026-07-21 08:35'), -- 43
(14, 3, NULL, 19, 'REGULAR', 1, 'MATRICULADO', NULL, '2026-07-24 08:08'), -- 44
(11,14, NULL, 16, 'REGULAR', 1, 'MATRICULADO', NULL, '2026-07-23 09:15'), -- 45
(15,14, NULL, 20, 'REGULAR', 1, 'MATRICULADO', NULL, '2026-07-23 09:50'), -- 46
(12,13, NULL, 17, 'REGULAR', 2, 'MATRICULADO', NULL, '2026-07-23 09:08'); -- 47
GO

-- ------------------------------------------------------------
-- Tutores del ciclo activo para dos repitentes más.
-- Mateo (8) y Nicolás (12) quedan sin tutor a propósito (incumplen RN-12).
-- ------------------------------------------------------------
INSERT INTO asignacion_tutor
    (docente_id, estudiante_id, ciclo_academico_id, fecha_asignacion, estado)
VALUES
(1,  7, 2, '2026-10-19', 'VIGENTE'), -- Ramírez tutora a Camila
(2, 10, 2, '2026-10-19', 'VIGENTE'); -- Torres tutora a Joaquín
GO

-- ------------------------------------------------------------
-- Evaluaciones de SW604-A (sección 3, ids 9-12) y SW501-A (sección 4, ids 13-14)
-- ------------------------------------------------------------
INSERT INTO evaluacion (seccion_id, nombre, fecha, peso_porcentual) VALUES
(3, 'Práctica Calificada 1', '2026-09-05', 20.00),
(3, 'Práctica Calificada 2', '2026-10-10', 20.00),
(3, 'Examen Parcial',        '2026-10-17', 30.00),
(3, 'Examen Final',          '2026-11-21', 30.00),
(4, 'Práctica Calificada 1', '2026-09-12', 25.00),
(4, 'Examen Parcial',        '2026-10-17', 35.00);
GO

INSERT INTO calificacion (evaluacion_id, matricula_id, seccion_id, nota, fecha_registro)
SELECT v.evaluacion_id, v.matricula_id, ev.seccion_id, v.nota, v.fecha_registro
FROM (VALUES
-- SW609-B (sección 2): PC1 (6) y examen parcial (7)
(6,  3,  9.50, '2026-09-05 23:00'), (7,  3, 10.00, '2026-10-17 23:00'), -- Valeria
(6,  4,  7.00, '2026-09-05 23:00'), (7,  4,  8.50, '2026-10-17 23:00'), -- Sebastián
(6, 41, 13.00, '2026-09-05 23:00'), (7, 41, 14.00, '2026-10-17 23:00'), -- Diego
(6, 43, 16.00, '2026-09-05 23:00'), (7, 43, 15.00, '2026-10-17 23:00'), -- Ximena
-- SW604-A (sección 3)
(9, 37,  8.00, '2026-09-05 23:00'), (10, 37,  7.50, '2026-10-10 23:00'), (11, 37,  6.00, '2026-10-17 23:00'), -- Joaquín
(9, 38, 11.00, '2026-09-05 23:00'), (10, 38, 10.00, '2026-10-10 23:00'), (11, 38,  9.50, '2026-10-17 23:00'), -- Camila
(9, 44, 14.00, '2026-09-05 23:00'), (10, 44, 13.00, '2026-10-10 23:00'), (11, 44, 15.00, '2026-10-17 23:00'), -- Bruno
-- SW501-A (sección 4)
(13, 39,  9.00, '2026-09-12 23:00'), (14, 39,  8.00, '2026-10-17 23:00'), -- Mateo
(13, 40, 12.00, '2026-09-12 23:00'), (14, 40, 11.00, '2026-10-17 23:00')
) AS v (evaluacion_id, matricula_id, nota, fecha_registro)
    INNER JOIN evaluacion ev ON ev.evaluacion_id = v.evaluacion_id; -- Nicolás
GO

-- ------------------------------------------------------------
-- Sesiones de clase: sección 2 (ids 9-12), sección 3 (ids 13-18), sección 4 (ids 19-22)
-- ------------------------------------------------------------
INSERT INTO sesion_clase (seccion_id, fecha, tema) VALUES
(2, '2026-08-19', 'SQL: DDL — CREATE TABLE y restricciones'),
(2, '2026-08-21', 'SQL: DML — INSERT, UPDATE, DELETE'),
(2, '2026-08-26', 'Normalización hasta 3FN'),
(2, '2026-09-02', 'Consultas avanzadas: JOINs y subconsultas'),
(3, '2026-08-10', 'Modelo relacional'),
(3, '2026-08-12', 'Álgebra relacional'),
(3, '2026-08-17', 'SQL básico'),
(3, '2026-08-19', 'Agrupamiento y funciones de agregado'),
(3, '2026-08-24', 'Subconsultas'),
(3, '2026-08-26', 'Vistas e índices'),
(4, '2026-08-10', 'Complejidad algorítmica'),
(4, '2026-08-12', 'Listas enlazadas'),
(4, '2026-08-17', 'Pilas y colas'),
(4, '2026-08-19', 'Árboles binarios');
GO

INSERT INTO asistencia (sesion_clase_id, matricula_id, seccion_id, estado)
SELECT v.sesion_clase_id, v.matricula_id, sc.seccion_id, v.estado
FROM (VALUES
-- Sección 2 (sesiones 7, 8, 9, 10, 11, 12)
(7, 3,'PRESENTE'), (8, 3,'PRESENTE'), (9, 3,'AUSENTE'),  (10, 3,'PRESENTE'), (11, 3,'AUSENTE'),  (12, 3,'PRESENTE'),
(7, 4,'AUSENTE'),  (8, 4,'AUSENTE'),  (9, 4,'PRESENTE'), (10, 4,'AUSENTE'),  (11, 4,'PRESENTE'), (12, 4,'AUSENTE'),
(7,41,'PRESENTE'), (8,41,'PRESENTE'), (9,41,'PRESENTE'), (10,41,'PRESENTE'), (11,41,'PRESENTE'), (12,41,'PRESENTE'),
(7,43,'PRESENTE'), (8,43,'PRESENTE'), (9,43,'PRESENTE'), (10,43,'TARDANZA'), (11,43,'PRESENTE'), (12,43,'PRESENTE'),
-- Sección 3 (sesiones 13-18)
(13,37,'AUSENTE'),  (14,37,'AUSENTE'),  (15,37,'PRESENTE'), (16,37,'AUSENTE'),  (17,37,'PRESENTE'), (18,37,'AUSENTE'),
(13,38,'PRESENTE'), (14,38,'PRESENTE'), (15,38,'PRESENTE'), (16,38,'AUSENTE'),  (17,38,'PRESENTE'), (18,38,'PRESENTE'),
(13,44,'PRESENTE'), (14,44,'PRESENTE'), (15,44,'PRESENTE'), (16,44,'PRESENTE'), (17,44,'PRESENTE'), (18,44,'JUSTIFICADO'),
-- Sección 4 (sesiones 19-22)
(19,39,'PRESENTE'), (20,39,'AUSENTE'),  (21,39,'AUSENTE'),  (22,39,'PRESENTE'),
(19,40,'PRESENTE'), (20,40,'PRESENTE'), (21,40,'PRESENTE'), (22,40,'PRESENTE')
) AS v (sesion_clase_id, matricula_id, estado)
    INNER JOIN sesion_clase sc ON sc.sesion_clase_id = v.sesion_clase_id;
GO

-- ------------------------------------------------------------
-- Más demanda insatisfecha del proceso 2026-2
-- ------------------------------------------------------------
INSERT INTO demanda_insatisfecha (seccion_id, estudiante_id, fecha_intento, motivo) VALUES
(1,  6, '2026-07-21 08:31', 'SIN_VACANTES'),
(1, 13, '2026-07-21 08:33', 'SIN_VACANTES'),
(3,  7, '2026-07-22 08:45', 'SIN_VACANTES'),
(3, 10, '2026-07-24 08:05', 'SIN_VACANTES'),
(3, 14, '2026-07-24 08:07', 'RESERVA_VENCIDA'),
(4,  8, '2026-07-24 08:10', 'SIN_VACANTES'),
(2,  3, '2026-07-23 09:02', 'SIN_VACANTES');
GO

-- ------------------------------------------------------------
-- Ampliación pendiente (id 2) para probar sp_aprobar_ampliacion
-- ------------------------------------------------------------
INSERT INTO ampliacion_vacantes
    (seccion_id, usuario_solicita_id, usuario_aprueba_id, cantidad_solicitada,
     cantidad_aprobada, motivo, estado, fecha_solicitud, fecha_resolucion)
VALUES
(14, 2, NULL, 5, NULL,
 'Estudiantes que aprobaron SW502 en 2026-1 sin vacante en SW603-C',
 'PENDIENTE', '2026-07-24 10:00', NULL);
GO

-- ------------------------------------------------------------
-- Reservas sin confirmar (ids 6-9) para probar sp_liberar_reservas_vencidas
-- El cupo ya fue descontado de vacantes_disponibles al reservar.
-- ------------------------------------------------------------
INSERT INTO reserva_vacante
    (estudiante_id, seccion_id, fecha_reserva, fecha_vencimiento, estado)
VALUES
(11,  1, '2026-07-22 10:00', '2026-07-22 10:15', 'ACTIVA'), -- Fernanda: vencida
( 6,  1, '2026-07-21 09:00', '2026-07-21 09:15', 'ACTIVA'), -- Diego: vencida, ya matriculado en SW609-B
(14, 13, '2026-07-23 10:00', '2026-07-23 10:15', 'ACTIVA'), -- Bruno: vencida
( 9, 14, '2026-07-31 17:50', '2026-07-31 18:05', 'ACTIVA'); -- Andrea: aún vigente al corte de las 18:00
GO
GO
-- <<<<< Fin de 02b_dml_complementario.sql

