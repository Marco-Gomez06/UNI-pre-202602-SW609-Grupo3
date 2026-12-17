-- RutaAcademica — Módulo 2 (Gomez): Docentes, secciones y aulas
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

CREATE TABLE facultad (
    facultad_id INT NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    CONSTRAINT PK_facultad PRIMARY KEY (facultad_id),
    CONSTRAINT UQ_facultad_codigo UNIQUE (codigo)
);

CREATE TABLE curso (
    curso_id INT NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    creditos INT NOT NULL,
    horas_teoria INT NOT NULL,
    horas_practica INT NOT NULL,
    horas_laboratorio INT NOT NULL,
    estado VARCHAR(20) NOT NULL,
    CONSTRAINT PK_curso PRIMARY KEY (curso_id),
    CONSTRAINT UQ_curso_codigo UNIQUE (codigo)
);

CREATE TABLE ciclo_academico (
    ciclo_academico_id INT NOT NULL,
    periodo VARCHAR(10) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    fecha_inicio_matricula DATETIME NOT NULL,
    fecha_fin_matricula DATETIME NOT NULL,
    fecha_inicio_evaluaciones DATE NOT NULL,
    fecha_fin_evaluaciones DATE NOT NULL,
    estado VARCHAR(20) NOT NULL,
    CONSTRAINT PK_ciclo_academico PRIMARY KEY (ciclo_academico_id),
    CONSTRAINT UQ_ciclo_academico_periodo UNIQUE (periodo)
);

CREATE TABLE docente (
    docente_id INT NOT NULL,
    usuario_id INT NOT NULL,
    facultad_id INT NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    regimen_dedicacion VARCHAR(30) NOT NULL,
    categoria VARCHAR(30) NOT NULL,
    CONSTRAINT PK_docente PRIMARY KEY (docente_id),
    CONSTRAINT FK_docente_usuario FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id),
    CONSTRAINT FK_docente_facultad FOREIGN KEY (facultad_id) REFERENCES facultad(facultad_id),
    CONSTRAINT UQ_docente_usuario_id UNIQUE (usuario_id),
    CONSTRAINT UQ_docente_codigo UNIQUE (codigo)
);

CREATE TABLE aula (
    aula_id INT NOT NULL,
    facultad_id INT NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    ubicacion VARCHAR(150) NOT NULL,
    capacidad INT NOT NULL,
    tipo VARCHAR(20) NOT NULL,
    CONSTRAINT PK_aula PRIMARY KEY (aula_id),
    CONSTRAINT FK_aula_facultad FOREIGN KEY (facultad_id) REFERENCES facultad(facultad_id),
    CONSTRAINT UQ_aula_codigo UNIQUE (codigo)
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
    CONSTRAINT FK_seccion_curso FOREIGN KEY (curso_id) REFERENCES curso(curso_id),
    CONSTRAINT FK_seccion_ciclo_academico FOREIGN KEY (ciclo_academico_id) REFERENCES ciclo_academico(ciclo_academico_id),
    CONSTRAINT FK_seccion_docente FOREIGN KEY (docente_id) REFERENCES docente(docente_id),
    CONSTRAINT FK_seccion_aula FOREIGN KEY (aula_id) REFERENCES aula(aula_id),
    CONSTRAINT UQ_seccion_curso_ciclo_codigo UNIQUE (curso_id, ciclo_academico_id, codigo_seccion)
);

CREATE TABLE horario_seccion (
    horario_seccion_id INT NOT NULL,
    seccion_id INT NOT NULL,
    dia_semana TINYINT NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    tipo_sesion VARCHAR(20) NOT NULL,
    CONSTRAINT PK_horario_seccion PRIMARY KEY (horario_seccion_id),
    CONSTRAINT FK_horario_seccion_seccion FOREIGN KEY (seccion_id) REFERENCES seccion(seccion_id)
);

CREATE TABLE ampliacion_vacantes (
    ampliacion_vacantes_id INT NOT NULL,
    seccion_id INT NOT NULL,
    usuario_solicita_id INT NOT NULL,
    usuario_aprueba_id INT NULL,
    cantidad_solicitada INT NOT NULL,
    cantidad_aprobada INT NULL,
    motivo VARCHAR(255) NOT NULL,
    estado VARCHAR(20) NOT NULL,
    fecha_solicitud DATETIME NOT NULL,
    fecha_resolucion DATETIME NULL,
    CONSTRAINT PK_ampliacion_vacantes PRIMARY KEY (ampliacion_vacantes_id),
    CONSTRAINT FK_ampliacion_vacantes_seccion FOREIGN KEY (seccion_id) REFERENCES seccion(seccion_id),
    CONSTRAINT FK_ampliacion_vacantes_solicita FOREIGN KEY (usuario_solicita_id) REFERENCES usuario(usuario_id),
    CONSTRAINT FK_ampliacion_vacantes_aprueba FOREIGN KEY (usuario_aprueba_id) REFERENCES usuario(usuario_id)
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

