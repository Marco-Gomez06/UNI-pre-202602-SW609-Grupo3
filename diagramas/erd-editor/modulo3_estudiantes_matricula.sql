-- RutaAcademica — Módulo 3 (Muñoz): Estudiantes y matrícula
-- DDL simplificado para ERD Editor (Import SQL DDL). Generado por generar_diagramas.js.
-- Las FK hacia tablas de otros módulos se omiten en las vistas por módulo.

CREATE TABLE usuario (
    usuario_id INT NOT NULL,
    correo_institucional VARCHAR(100) NOT NULL,
    contrasena_hash VARCHAR(255) NOT NULL,
    rol VARCHAR(20) NOT NULL,
    activo BIT NOT NULL,
    CONSTRAINT PK_usuario PRIMARY KEY (usuario_id),
    CONSTRAINT UQ_usuario_correo UNIQUE (correo_institucional)
);

CREATE TABLE plan_estudio (
    plan_estudio_id INT NOT NULL,
    facultad_id INT NOT NULL,
    nombre_carrera VARCHAR(100) NOT NULL,
    total_creditos INT NOT NULL,
    numero_ciclos INT NOT NULL,
    estado VARCHAR(20) NOT NULL,
    CONSTRAINT PK_plan_estudio PRIMARY KEY (plan_estudio_id)
);

CREATE TABLE seccion (
    seccion_id INT NOT NULL,
    curso_id INT NOT NULL,
    ciclo_academico_id INT NOT NULL,
    docente_id INT NOT NULL,
    aula_id INT NOT NULL,
    codigo_seccion VARCHAR(10) NOT NULL,
    vacantes_totales INT NOT NULL,
    vacantes_disponibles INT NOT NULL,
    modalidad VARCHAR(20) NOT NULL,
    CONSTRAINT PK_seccion PRIMARY KEY (seccion_id),
    CONSTRAINT UQ_seccion_curso_ciclo_codigo UNIQUE (curso_id, ciclo_academico_id, codigo_seccion)
);

CREATE TABLE estudiante (
    estudiante_id INT NOT NULL,
    usuario_id INT NOT NULL,
    plan_estudio_id INT NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    ciclo_actual INT NOT NULL,
    promedio_ponderado DECIMAL(4,2) NOT NULL,
    estado_academico VARCHAR(30) NOT NULL,
    CONSTRAINT PK_estudiante PRIMARY KEY (estudiante_id),
    CONSTRAINT FK_estudiante_usuario FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id),
    CONSTRAINT FK_estudiante_plan_estudio FOREIGN KEY (plan_estudio_id) REFERENCES plan_estudio(plan_estudio_id),
    CONSTRAINT UQ_estudiante_usuario_id UNIQUE (usuario_id),
    CONSTRAINT UQ_estudiante_codigo UNIQUE (codigo)
);

CREATE TABLE demanda_insatisfecha (
    demanda_insatisfecha_id INT NOT NULL,
    seccion_id INT NOT NULL,
    estudiante_id INT NOT NULL,
    fecha_intento DATETIME NOT NULL,
    motivo VARCHAR(30) NOT NULL,
    CONSTRAINT PK_demanda_insatisfecha PRIMARY KEY (demanda_insatisfecha_id),
    CONSTRAINT FK_demanda_insatisfecha_seccion FOREIGN KEY (seccion_id) REFERENCES seccion(seccion_id),
    CONSTRAINT FK_demanda_insatisfecha_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiante(estudiante_id)
);

CREATE TABLE reserva_vacante (
    reserva_vacante_id INT NOT NULL,
    estudiante_id INT NOT NULL,
    seccion_id INT NOT NULL,
    fecha_reserva DATETIME NOT NULL,
    fecha_vencimiento DATETIME NOT NULL,
    estado VARCHAR(20) NOT NULL,
    CONSTRAINT PK_reserva_vacante PRIMARY KEY (reserva_vacante_id),
    CONSTRAINT FK_reserva_vacante_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiante(estudiante_id),
    CONSTRAINT FK_reserva_vacante_seccion FOREIGN KEY (seccion_id) REFERENCES seccion(seccion_id)
);

CREATE TABLE matricula (
    matricula_id INT NOT NULL,
    estudiante_id INT NOT NULL,
    seccion_id INT NOT NULL,
    reserva_vacante_id INT NULL,
    usuario_registra_id INT NOT NULL,
    tipo_registro VARCHAR(20) NOT NULL,
    motivo_rectificacion VARCHAR(255) NULL,
    numero_matricula_curso INT NOT NULL,
    estado VARCHAR(20) NOT NULL,
    nota_final DECIMAL(4,2) NULL,
    fecha_matricula DATETIME NOT NULL,
    CONSTRAINT PK_matricula PRIMARY KEY (matricula_id),
    CONSTRAINT FK_matricula_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiante(estudiante_id),
    CONSTRAINT FK_matricula_seccion FOREIGN KEY (seccion_id) REFERENCES seccion(seccion_id),
    CONSTRAINT FK_matricula_reserva_vacante FOREIGN KEY (reserva_vacante_id) REFERENCES reserva_vacante(reserva_vacante_id),
    CONSTRAINT FK_matricula_usuario_registra FOREIGN KEY (usuario_registra_id) REFERENCES usuario(usuario_id),
    CONSTRAINT UQ_matricula_estudiante_seccion UNIQUE (estudiante_id, seccion_id),
    CONSTRAINT UQ_matricula_id_seccion UNIQUE (matricula_id, seccion_id)
);

