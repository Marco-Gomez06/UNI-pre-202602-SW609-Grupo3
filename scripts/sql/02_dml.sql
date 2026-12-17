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
