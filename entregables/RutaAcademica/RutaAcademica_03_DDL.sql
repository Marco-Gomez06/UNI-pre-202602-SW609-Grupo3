-- ============================================================
-- RutaAcademica — DDL completo
-- SGBD: Microsoft SQL Server 2025 Express (17.0.1000.7)
-- Collation: Modern_Spanish_CI_AI
-- Responsable DDL: Equipo AcadémicaTech (Grupo 3)
-- ============================================================

-- Opciones requeridas por el índice único filtrado de matricula
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Crear la base de datos
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'RutaAcademica')
BEGIN
    CREATE DATABASE RutaAcademica
        COLLATE Modern_Spanish_CI_AI;
END;
GO

USE RutaAcademica;
GO

-- ============================================================
-- MÓDULO TRANSVERSAL — Seguridad, configuración y auditoría
-- ============================================================

-- Tabla: usuario
CREATE TABLE usuario (
    usuario_id          INT             IDENTITY(1,1)   NOT NULL,
    correo_institucional VARCHAR(100)                   NOT NULL,
    contrasena_hash     VARCHAR(255)                    NOT NULL,
    rol                 VARCHAR(20)                     NOT NULL,
    activo              BIT                             NOT NULL    CONSTRAINT DF_usuario_activo DEFAULT 1,
    CONSTRAINT PK_usuario                   PRIMARY KEY (usuario_id),
    CONSTRAINT UQ_usuario_correo            UNIQUE      (correo_institucional),
    CONSTRAINT CK_usuario_rol               CHECK       (rol IN ('ESTUDIANTE','DOCENTE','GESTION','ADMIN'))
);
GO

-- ============================================================
-- MÓDULO 1 — Estructura académica
-- ============================================================

-- Tabla: facultad
CREATE TABLE facultad (
    facultad_id INT             IDENTITY(1,1)   NOT NULL,
    codigo      VARCHAR(20)                     NOT NULL,
    nombre      VARCHAR(100)                    NOT NULL,
    CONSTRAINT PK_facultad          PRIMARY KEY (facultad_id),
    CONSTRAINT UQ_facultad_codigo   UNIQUE      (codigo)
);
GO

-- Tabla: plan_estudio
CREATE TABLE plan_estudio (
    plan_estudio_id INT             IDENTITY(1,1)   NOT NULL,
    facultad_id     INT                             NOT NULL,
    nombre_carrera  VARCHAR(100)                    NOT NULL,
    total_creditos  INT                             NOT NULL,
    numero_ciclos   INT                             NOT NULL,
    estado          VARCHAR(20)                     NOT NULL,
    CONSTRAINT PK_plan_estudio          PRIMARY KEY (plan_estudio_id),
    CONSTRAINT FK_plan_estudio_facultad FOREIGN KEY (facultad_id) REFERENCES facultad(facultad_id),
    CONSTRAINT CK_plan_estudio_estado   CHECK       (estado IN ('ACTIVO','INACTIVO'))
);
GO

-- Tabla: curso
CREATE TABLE curso (
    curso_id            INT         IDENTITY(1,1)   NOT NULL,
    codigo              VARCHAR(20)                 NOT NULL,
    nombre              VARCHAR(100)                NOT NULL,
    creditos            INT                         NOT NULL,
    horas_teoria        INT                         NOT NULL,
    horas_practica      INT                         NOT NULL,
    horas_laboratorio   INT                         NOT NULL,
    estado              VARCHAR(20)                 NOT NULL,
    CONSTRAINT PK_curso             PRIMARY KEY (curso_id),
    CONSTRAINT UQ_curso_codigo      UNIQUE      (codigo),
    CONSTRAINT CK_curso_estado      CHECK       (estado IN ('ACTIVO','INACTIVO'))
);
GO

-- Tabla: plan_curso (relación N:M entre plan_estudio y curso)
CREATE TABLE plan_curso (
    plan_estudio_id INT     NOT NULL,
    curso_id        INT     NOT NULL,
    ciclo_sugerido  INT     NOT NULL,
    es_obligatorio  BIT     NOT NULL,
    CONSTRAINT PK_plan_curso                    PRIMARY KEY (plan_estudio_id, curso_id),
    CONSTRAINT FK_plan_curso_plan_estudio        FOREIGN KEY (plan_estudio_id) REFERENCES plan_estudio(plan_estudio_id),
    CONSTRAINT FK_plan_curso_curso              FOREIGN KEY (curso_id)         REFERENCES curso(curso_id)
);
GO

-- Tabla: prerrequisito (relación reflexiva en curso)
CREATE TABLE prerrequisito (
    curso_id            INT NOT NULL,
    curso_requisito_id  INT NOT NULL,
    CONSTRAINT PK_prerrequisito                     PRIMARY KEY (curso_id, curso_requisito_id),
    CONSTRAINT FK_prerrequisito_curso               FOREIGN KEY (curso_id)           REFERENCES curso(curso_id),
    CONSTRAINT FK_prerrequisito_curso_req           FOREIGN KEY (curso_requisito_id) REFERENCES curso(curso_id),
    CONSTRAINT CK_prerrequisito_no_recursivo        CHECK       (curso_id <> curso_requisito_id)
);
GO

-- Tabla: ciclo_academico
CREATE TABLE ciclo_academico (
    ciclo_academico_id          INT         IDENTITY(1,1)   NOT NULL,
    periodo                     VARCHAR(10)                 NOT NULL,
    fecha_inicio                DATE                        NOT NULL,
    fecha_fin                   DATE                        NOT NULL,
    fecha_inicio_matricula      DATETIME                    NOT NULL,
    fecha_fin_matricula         DATETIME                    NOT NULL,
    fecha_inicio_evaluaciones   DATE                        NOT NULL,
    fecha_fin_evaluaciones      DATE                        NOT NULL,
    estado                      VARCHAR(20)                 NOT NULL,
    CONSTRAINT PK_ciclo_academico           PRIMARY KEY (ciclo_academico_id),
    CONSTRAINT UQ_ciclo_academico_periodo   UNIQUE      (periodo),
    CONSTRAINT CK_ciclo_academico_estado    CHECK       (estado IN ('PLANIFICADO','ACTIVO','CERRADO'))
);
GO

-- Tabla: turno_matricula
CREATE TABLE turno_matricula (
    turno_matricula_id  INT             IDENTITY(1,1)   NOT NULL,
    ciclo_academico_id  INT                             NOT NULL,
    numero_turno        INT                             NOT NULL,
    promedio_minimo     DECIMAL(4,2)                    NOT NULL,
    promedio_maximo     DECIMAL(4,2)                    NOT NULL,
    tope_creditos       INT                             NOT NULL,
    fecha_hora_inicio   DATETIME                        NOT NULL,
    fecha_hora_fin      DATETIME                        NOT NULL,
    CONSTRAINT PK_turno_matricula                   PRIMARY KEY (turno_matricula_id),
    CONSTRAINT FK_turno_matricula_ciclo             FOREIGN KEY (ciclo_academico_id) REFERENCES ciclo_academico(ciclo_academico_id),
    CONSTRAINT UQ_turno_matricula_ciclo_numero      UNIQUE      (ciclo_academico_id, numero_turno)
);
GO

-- ============================================================
-- MÓDULO 2 — Docentes, secciones y aulas
-- ============================================================

-- Tabla: docente
CREATE TABLE docente (
    docente_id          INT         IDENTITY(1,1)   NOT NULL,
    usuario_id          INT                         NOT NULL,
    facultad_id         INT                         NOT NULL,
    codigo              VARCHAR(20)                 NOT NULL,
    nombres             VARCHAR(100)                NOT NULL,
    apellidos           VARCHAR(100)                NOT NULL,
    regimen_dedicacion  VARCHAR(30)                 NOT NULL,
    categoria           VARCHAR(30)                 NOT NULL,
    CONSTRAINT PK_docente                   PRIMARY KEY (docente_id),
    CONSTRAINT FK_docente_usuario           FOREIGN KEY (usuario_id)   REFERENCES usuario(usuario_id),
    CONSTRAINT FK_docente_facultad          FOREIGN KEY (facultad_id)  REFERENCES facultad(facultad_id),
    CONSTRAINT UQ_docente_usuario_id        UNIQUE      (usuario_id),
    CONSTRAINT UQ_docente_codigo            UNIQUE      (codigo),
    CONSTRAINT CK_docente_regimen           CHECK       (regimen_dedicacion IN ('TIEMPO_COMPLETO','TIEMPO_PARCIAL')),
    CONSTRAINT CK_docente_categoria         CHECK       (categoria IN ('AUXILIAR','ASOCIADO','PRINCIPAL'))
);
GO

-- Tabla: aula
CREATE TABLE aula (
    aula_id     INT         IDENTITY(1,1)   NOT NULL,
    facultad_id INT                         NOT NULL,
    codigo      VARCHAR(20)                 NOT NULL,
    nombre      VARCHAR(100)                NOT NULL,
    ubicacion   VARCHAR(150)                NOT NULL,
    capacidad   INT                         NOT NULL,
    tipo        VARCHAR(20)                 NOT NULL,
    CONSTRAINT PK_aula              PRIMARY KEY (aula_id),
    CONSTRAINT FK_aula_facultad     FOREIGN KEY (facultad_id) REFERENCES facultad(facultad_id),
    CONSTRAINT UQ_aula_codigo       UNIQUE      (codigo),
    CONSTRAINT CK_aula_tipo         CHECK       (tipo IN ('TEORIA','LABORATORIO','TALLER'))
);
GO

-- Tabla: seccion
CREATE TABLE seccion (
    seccion_id          INT         IDENTITY(1,1)   NOT NULL,
    curso_id            INT                         NOT NULL,
    ciclo_academico_id  INT                         NOT NULL,
    docente_id          INT                         NOT NULL,
    aula_id             INT                         NOT NULL,
    codigo_seccion      VARCHAR(10)                 NOT NULL,
    vacantes_totales    INT                         NOT NULL,
    vacantes_disponibles INT                        NOT NULL,
    modalidad           VARCHAR(20)                 NOT NULL,
    CONSTRAINT PK_seccion                       PRIMARY KEY (seccion_id),
    CONSTRAINT FK_seccion_curso                 FOREIGN KEY (curso_id)           REFERENCES curso(curso_id),
    CONSTRAINT FK_seccion_ciclo_academico       FOREIGN KEY (ciclo_academico_id) REFERENCES ciclo_academico(ciclo_academico_id),
    CONSTRAINT FK_seccion_docente               FOREIGN KEY (docente_id)         REFERENCES docente(docente_id),
    CONSTRAINT FK_seccion_aula                  FOREIGN KEY (aula_id)            REFERENCES aula(aula_id),
    CONSTRAINT UQ_seccion_curso_ciclo_codigo    UNIQUE      (curso_id, ciclo_academico_id, codigo_seccion),
    CONSTRAINT CK_seccion_vacantes_disp         CHECK       (vacantes_disponibles >= 0 AND vacantes_disponibles <= vacantes_totales),
    CONSTRAINT CK_seccion_modalidad             CHECK       (modalidad IN ('PRESENCIAL','VIRTUAL','HIBRIDA'))
);
GO

-- Crear índice para consultas de vacantes en tiempo real (RNF-01)
CREATE NONCLUSTERED INDEX IX_seccion_vacantes_disponibles
    ON seccion(vacantes_disponibles)
    INCLUDE (vacantes_totales, modalidad);
GO

-- Tabla: horario_seccion
CREATE TABLE horario_seccion (
    horario_seccion_id  INT         IDENTITY(1,1)   NOT NULL,
    seccion_id          INT                         NOT NULL,
    dia_semana          TINYINT                     NOT NULL,
    hora_inicio         TIME                        NOT NULL,
    hora_fin            TIME                        NOT NULL,
    tipo_sesion         VARCHAR(20)                 NOT NULL,
    CONSTRAINT PK_horario_seccion           PRIMARY KEY (horario_seccion_id),
    CONSTRAINT FK_horario_seccion_seccion   FOREIGN KEY (seccion_id) REFERENCES seccion(seccion_id),
    CONSTRAINT CK_horario_seccion_dia       CHECK       (dia_semana BETWEEN 1 AND 6),
    CONSTRAINT CK_horario_seccion_horas     CHECK       (hora_fin > hora_inicio),
    CONSTRAINT CK_horario_seccion_tipo      CHECK       (tipo_sesion IN ('TEORIA','PRACTICA','LABORATORIO'))
);
GO

-- Tabla: ampliacion_vacantes
CREATE TABLE ampliacion_vacantes (
    ampliacion_vacantes_id  INT             IDENTITY(1,1)   NOT NULL,
    seccion_id              INT                             NOT NULL,
    usuario_solicita_id     INT                             NOT NULL,
    usuario_aprueba_id      INT                             NULL,
    cantidad_solicitada     INT                             NOT NULL,
    cantidad_aprobada       INT                             NULL,
    motivo                  VARCHAR(255)                    NOT NULL,
    estado                  VARCHAR(20)                     NOT NULL,
    fecha_solicitud         DATETIME                        NOT NULL,
    fecha_resolucion        DATETIME                        NULL,
    CONSTRAINT PK_ampliacion_vacantes               PRIMARY KEY (ampliacion_vacantes_id),
    CONSTRAINT FK_ampliacion_vacantes_seccion        FOREIGN KEY (seccion_id)          REFERENCES seccion(seccion_id),
    CONSTRAINT FK_ampliacion_vacantes_solicita       FOREIGN KEY (usuario_solicita_id) REFERENCES usuario(usuario_id),
    CONSTRAINT FK_ampliacion_vacantes_aprueba        FOREIGN KEY (usuario_aprueba_id)  REFERENCES usuario(usuario_id),
    CONSTRAINT CK_ampliacion_vacantes_estado         CHECK       (estado IN ('PENDIENTE','APROBADA','RECHAZADA'))
);
GO

-- Tabla: demanda_insatisfecha
CREATE TABLE demanda_insatisfecha (
    demanda_insatisfecha_id INT             IDENTITY(1,1)   NOT NULL,
    seccion_id              INT                             NOT NULL,
    estudiante_id           INT                             NOT NULL,
    fecha_intento           DATETIME                        NOT NULL,
    motivo                  VARCHAR(30)                     NOT NULL,
    CONSTRAINT PK_demanda_insatisfecha              PRIMARY KEY (demanda_insatisfecha_id),
    CONSTRAINT FK_demanda_insatisfecha_seccion      FOREIGN KEY (seccion_id)    REFERENCES seccion(seccion_id),
    CONSTRAINT CK_demanda_insatisfecha_motivo       CHECK       (motivo IN ('SIN_VACANTES','RESERVA_VENCIDA'))
);
-- FK a estudiante se añade tras crear esa tabla
GO

-- ============================================================
-- MÓDULO 3 — Estudiantes y matrícula
-- ============================================================

-- Tabla: estudiante
CREATE TABLE estudiante (
    estudiante_id       INT             IDENTITY(1,1)   NOT NULL,
    usuario_id          INT                             NOT NULL,
    plan_estudio_id     INT                             NOT NULL,
    codigo              VARCHAR(20)                     NOT NULL,
    nombres             VARCHAR(100)                    NOT NULL,
    apellidos           VARCHAR(100)                    NOT NULL,
    ciclo_actual        INT                             NOT NULL,
    promedio_ponderado  DECIMAL(4,2)                    NOT NULL,
    estado_academico    VARCHAR(30)                     NOT NULL,
    CONSTRAINT PK_estudiante                    PRIMARY KEY (estudiante_id),
    CONSTRAINT FK_estudiante_usuario            FOREIGN KEY (usuario_id)      REFERENCES usuario(usuario_id),
    CONSTRAINT FK_estudiante_plan_estudio        FOREIGN KEY (plan_estudio_id) REFERENCES plan_estudio(plan_estudio_id),
    CONSTRAINT UQ_estudiante_usuario_id         UNIQUE      (usuario_id),
    CONSTRAINT UQ_estudiante_codigo             UNIQUE      (codigo),
    CONSTRAINT CK_estudiante_promedio           CHECK       (promedio_ponderado BETWEEN 0 AND 20),
    CONSTRAINT CK_estudiante_estado             CHECK       (estado_academico IN ('REGULAR','REPITENCIA_2','REPITENCIA_3','SEPARADO'))
);
GO

-- Ahora añadir FK de demanda_insatisfecha a estudiante
ALTER TABLE demanda_insatisfecha
    ADD CONSTRAINT FK_demanda_insatisfecha_estudiante
    FOREIGN KEY (estudiante_id) REFERENCES estudiante(estudiante_id);
GO

-- Tabla: reserva_vacante
CREATE TABLE reserva_vacante (
    reserva_vacante_id  INT         IDENTITY(1,1)   NOT NULL,
    estudiante_id       INT                         NOT NULL,
    seccion_id          INT                         NOT NULL,
    fecha_reserva       DATETIME                    NOT NULL,
    fecha_vencimiento   DATETIME                    NOT NULL,
    estado              VARCHAR(20)                 NOT NULL,
    CONSTRAINT PK_reserva_vacante               PRIMARY KEY (reserva_vacante_id),
    CONSTRAINT FK_reserva_vacante_estudiante    FOREIGN KEY (estudiante_id) REFERENCES estudiante(estudiante_id),
    CONSTRAINT FK_reserva_vacante_seccion       FOREIGN KEY (seccion_id)    REFERENCES seccion(seccion_id),
    CONSTRAINT CK_reserva_vacante_vencimiento   CHECK       (fecha_vencimiento > fecha_reserva),
    CONSTRAINT CK_reserva_vacante_estado        CHECK       (estado IN ('ACTIVA','CONFIRMADA','VENCIDA','CANCELADA'))
);
GO

-- Tabla: matricula
CREATE TABLE matricula (
    matricula_id            INT             IDENTITY(1,1)   NOT NULL,
    estudiante_id           INT                             NOT NULL,
    seccion_id              INT                             NOT NULL,
    reserva_vacante_id      INT                             NULL,
    usuario_registra_id     INT                             NOT NULL,
    tipo_registro           VARCHAR(20)                     NOT NULL,
    motivo_rectificacion    VARCHAR(255)                    NULL,
    numero_matricula_curso  INT                             NOT NULL,
    estado                  VARCHAR(20)                     NOT NULL,
    nota_final              DECIMAL(4,2)                    NULL,
    fecha_matricula         DATETIME                        NOT NULL,
    CONSTRAINT PK_matricula                         PRIMARY KEY (matricula_id),
    CONSTRAINT FK_matricula_estudiante              FOREIGN KEY (estudiante_id)       REFERENCES estudiante(estudiante_id),
    CONSTRAINT FK_matricula_seccion                 FOREIGN KEY (seccion_id)          REFERENCES seccion(seccion_id),
    CONSTRAINT FK_matricula_reserva_vacante         FOREIGN KEY (reserva_vacante_id)  REFERENCES reserva_vacante(reserva_vacante_id),
    CONSTRAINT FK_matricula_usuario_registra        FOREIGN KEY (usuario_registra_id) REFERENCES usuario(usuario_id),
    CONSTRAINT UQ_matricula_estudiante_seccion      UNIQUE      (estudiante_id, seccion_id),
    -- Clave alterna referenciada por calificacion y asistencia para exigir la misma sección
    CONSTRAINT UQ_matricula_id_seccion              UNIQUE      (matricula_id, seccion_id),
    CONSTRAINT CK_matricula_tipo_registro           CHECK       (tipo_registro IN ('REGULAR','RECTIFICACION')),
    CONSTRAINT CK_matricula_estado                  CHECK       (estado IN ('MATRICULADO','RETIRADO','APROBADO','DESAPROBADO')),
    CONSTRAINT CK_matricula_nota_final              CHECK       (nota_final IS NULL OR nota_final BETWEEN 0 AND 20),
    CONSTRAINT CK_matricula_numero_curso            CHECK       (numero_matricula_curso BETWEEN 1 AND 4)
);
GO

-- Una reserva origina como máximo una matrícula. Se usa un índice único filtrado
-- porque en SQL Server una restricción UNIQUE solo admite un valor NULL, y las
-- rectificaciones fuera de turno (RF-16) se registran sin reserva.
CREATE UNIQUE NONCLUSTERED INDEX UX_matricula_reserva_vacante_id
    ON matricula(reserva_vacante_id)
    WHERE reserva_vacante_id IS NOT NULL;
GO

-- ============================================================
-- MÓDULO 4 — Evaluación, asistencia y riesgo
-- ============================================================

-- Tabla: evaluacion
CREATE TABLE evaluacion (
    evaluacion_id       INT             IDENTITY(1,1)   NOT NULL,
    seccion_id          INT                             NOT NULL,
    nombre              VARCHAR(100)                    NOT NULL,
    fecha               DATE                            NOT NULL,
    peso_porcentual     DECIMAL(5,2)                    NOT NULL,
    CONSTRAINT PK_evaluacion                PRIMARY KEY (evaluacion_id),
    CONSTRAINT FK_evaluacion_seccion        FOREIGN KEY (seccion_id) REFERENCES seccion(seccion_id),
    CONSTRAINT UQ_evaluacion_id_seccion     UNIQUE      (evaluacion_id, seccion_id),
    CONSTRAINT CK_evaluacion_peso           CHECK       (peso_porcentual BETWEEN 0 AND 100)
);
GO

-- Tabla: calificacion
CREATE TABLE calificacion (
    calificacion_id INT             IDENTITY(1,1)   NOT NULL,
    evaluacion_id   INT                             NOT NULL,
    matricula_id    INT                             NOT NULL,
    seccion_id      INT                             NOT NULL,
    nota            DECIMAL(4,2)                    NOT NULL,
    fecha_registro  DATETIME                        NOT NULL,
    CONSTRAINT PK_calificacion                      PRIMARY KEY (calificacion_id),
    -- FK compuestas: la evaluación y la matrícula deben pertenecer a la misma sección
    CONSTRAINT FK_calificacion_evaluacion           FOREIGN KEY (evaluacion_id, seccion_id) REFERENCES evaluacion(evaluacion_id, seccion_id),
    CONSTRAINT FK_calificacion_matricula            FOREIGN KEY (matricula_id, seccion_id)  REFERENCES matricula(matricula_id, seccion_id),
    CONSTRAINT UQ_calificacion_eval_matricula       UNIQUE      (evaluacion_id, matricula_id),
    CONSTRAINT CK_calificacion_nota                 CHECK       (nota BETWEEN 0 AND 20)
);
GO

-- Tabla: sesion_clase
CREATE TABLE sesion_clase (
    sesion_clase_id INT             IDENTITY(1,1)   NOT NULL,
    seccion_id      INT                             NOT NULL,
    fecha           DATE                            NOT NULL,
    tema            VARCHAR(255)                    NULL,
    CONSTRAINT PK_sesion_clase              PRIMARY KEY (sesion_clase_id),
    CONSTRAINT FK_sesion_clase_seccion      FOREIGN KEY (seccion_id) REFERENCES seccion(seccion_id),
    CONSTRAINT UQ_sesion_clase_id_seccion   UNIQUE      (sesion_clase_id, seccion_id)
);
GO

-- Tabla: asistencia
CREATE TABLE asistencia (
    asistencia_id       INT         IDENTITY(1,1)   NOT NULL,
    sesion_clase_id     INT                         NOT NULL,
    matricula_id        INT                         NOT NULL,
    seccion_id          INT                         NOT NULL,
    estado              VARCHAR(20)                 NOT NULL,
    CONSTRAINT PK_asistencia                        PRIMARY KEY (asistencia_id),
    -- FK compuestas: la sesión y la matrícula deben pertenecer a la misma sección
    CONSTRAINT FK_asistencia_sesion_clase           FOREIGN KEY (sesion_clase_id, seccion_id) REFERENCES sesion_clase(sesion_clase_id, seccion_id),
    CONSTRAINT FK_asistencia_matricula              FOREIGN KEY (matricula_id, seccion_id)    REFERENCES matricula(matricula_id, seccion_id),
    CONSTRAINT UQ_asistencia_sesion_matricula       UNIQUE      (sesion_clase_id, matricula_id),
    CONSTRAINT CK_asistencia_estado                 CHECK       (estado IN ('PRESENTE','AUSENTE','TARDANZA','JUSTIFICADO'))
);
GO

-- Tabla: indicador_riesgo
CREATE TABLE indicador_riesgo (
    indicador_riesgo_id     INT             IDENTITY(1,1)   NOT NULL,
    matricula_id            INT                             NOT NULL,
    nota_promedio_parcial   DECIMAL(4,2)                    NULL,
    porcentaje_asistencia   DECIMAL(5,2)                    NULL,
    nivel_riesgo            VARCHAR(20)                     NOT NULL,
    fecha_calculo           DATETIME                        NOT NULL,
    CONSTRAINT PK_indicador_riesgo                  PRIMARY KEY (indicador_riesgo_id),
    CONSTRAINT FK_indicador_riesgo_matricula        FOREIGN KEY (matricula_id) REFERENCES matricula(matricula_id),
    CONSTRAINT UQ_indicador_riesgo_matricula        UNIQUE      (matricula_id),
    CONSTRAINT CK_indicador_riesgo_pct_asist        CHECK       (porcentaje_asistencia IS NULL OR porcentaje_asistencia BETWEEN 0 AND 100),
    CONSTRAINT CK_indicador_riesgo_nivel            CHECK       (nivel_riesgo IN ('BAJO','MEDIO','ALTO'))
);
GO

-- Tabla: alerta_riesgo
CREATE TABLE alerta_riesgo (
    alerta_riesgo_id    INT         IDENTITY(1,1)   NOT NULL,
    matricula_id        INT                         NOT NULL,
    docente_id          INT                         NULL,
    fecha_generacion    DATETIME                    NOT NULL,
    motivo              VARCHAR(30)                 NOT NULL,
    estado              VARCHAR(20)                 NOT NULL,
    CONSTRAINT PK_alerta_riesgo             PRIMARY KEY (alerta_riesgo_id),
    CONSTRAINT FK_alerta_riesgo_matricula   FOREIGN KEY (matricula_id) REFERENCES matricula(matricula_id),
    CONSTRAINT FK_alerta_riesgo_docente     FOREIGN KEY (docente_id)   REFERENCES docente(docente_id),
    CONSTRAINT CK_alerta_riesgo_motivo      CHECK       (motivo IN ('NOTA_BAJA','INASISTENCIA','AMBOS')),
    CONSTRAINT CK_alerta_riesgo_estado      CHECK       (estado IN ('ACTIVA','ATENDIDA','DESCARTADA'))
);
GO

-- Tabla: asignacion_tutor
CREATE TABLE asignacion_tutor (
    asignacion_tutor_id INT         IDENTITY(1,1)   NOT NULL,
    docente_id          INT                         NOT NULL,
    estudiante_id       INT                         NOT NULL,
    ciclo_academico_id  INT                         NOT NULL,
    fecha_asignacion    DATE                        NOT NULL,
    estado              VARCHAR(20)                 NOT NULL,
    CONSTRAINT PK_asignacion_tutor                  PRIMARY KEY (asignacion_tutor_id),
    CONSTRAINT FK_asignacion_tutor_docente          FOREIGN KEY (docente_id)         REFERENCES docente(docente_id),
    CONSTRAINT FK_asignacion_tutor_estudiante       FOREIGN KEY (estudiante_id)      REFERENCES estudiante(estudiante_id),
    CONSTRAINT FK_asignacion_tutor_ciclo            FOREIGN KEY (ciclo_academico_id) REFERENCES ciclo_academico(ciclo_academico_id),
    CONSTRAINT UQ_asignacion_tutor_est_ciclo        UNIQUE      (estudiante_id, ciclo_academico_id),
    CONSTRAINT CK_asignacion_tutor_estado           CHECK       (estado IN ('VIGENTE','FINALIZADA'))
);
GO

-- Tabla: sesion_tutoria
CREATE TABLE sesion_tutoria (
    sesion_tutoria_id   INT             IDENTITY(1,1)   NOT NULL,
    asignacion_tutor_id INT                             NOT NULL,
    fecha               DATETIME                        NOT NULL,
    duracion_minutos    INT                             NOT NULL,
    temas_tratados      VARCHAR(500)                    NOT NULL,
    compromisos         VARCHAR(500)                    NULL,
    CONSTRAINT PK_sesion_tutoria                    PRIMARY KEY (sesion_tutoria_id),
    CONSTRAINT FK_sesion_tutoria_asignacion         FOREIGN KEY (asignacion_tutor_id) REFERENCES asignacion_tutor(asignacion_tutor_id)
);
GO

-- ============================================================
-- MÓDULO TRANSVERSAL — Configuración y auditoría
-- ============================================================

-- Tabla: parametro_sistema
CREATE TABLE parametro_sistema (
    parametro_sistema_id    INT             IDENTITY(1,1)   NOT NULL,
    clave                   VARCHAR(100)                    NOT NULL,
    valor                   VARCHAR(255)                    NOT NULL,
    descripcion             VARCHAR(500)                    NOT NULL,
    usuario_modifica_id     INT                             NOT NULL,
    fecha_modificacion      DATETIME                        NOT NULL,
    CONSTRAINT PK_parametro_sistema                 PRIMARY KEY (parametro_sistema_id),
    CONSTRAINT FK_parametro_sistema_usuario         FOREIGN KEY (usuario_modifica_id) REFERENCES usuario(usuario_id),
    CONSTRAINT UQ_parametro_sistema_clave           UNIQUE      (clave)
);
GO

-- Tabla: auditoria
CREATE TABLE auditoria (
    auditoria_id        INT             IDENTITY(1,1)   NOT NULL,
    usuario_id          INT                             NOT NULL,
    tabla_afectada      VARCHAR(100)                    NOT NULL,
    registro_afectado   VARCHAR(100)                    NOT NULL,
    operacion           VARCHAR(20)                     NOT NULL,
    fecha_hora          DATETIME                        NOT NULL,
    detalle             VARCHAR(MAX)                    NULL,
    CONSTRAINT PK_auditoria                 PRIMARY KEY (auditoria_id),
    CONSTRAINT FK_auditoria_usuario         FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id),
    CONSTRAINT CK_auditoria_operacion       CHECK       (operacion IN ('INSERT','UPDATE','DELETE'))
);
GO
