-- RutaAcademica — Módulo 1 (Eustaquio): Estructura académica
-- DDL simplificado para ERD Editor (Import SQL DDL). Generado por generar_diagramas.js.
-- Las FK hacia tablas de otros módulos se omiten en las vistas por módulo.

CREATE TABLE facultad (
    facultad_id INT NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    CONSTRAINT PK_facultad PRIMARY KEY (facultad_id),
    CONSTRAINT UQ_facultad_codigo UNIQUE (codigo)
);

CREATE TABLE plan_estudio (
    plan_estudio_id INT NOT NULL,
    facultad_id INT NOT NULL,
    nombre_carrera VARCHAR(100) NOT NULL,
    total_creditos INT NOT NULL,
    numero_ciclos INT NOT NULL,
    estado VARCHAR(20) NOT NULL,
    CONSTRAINT PK_plan_estudio PRIMARY KEY (plan_estudio_id),
    CONSTRAINT FK_plan_estudio_facultad FOREIGN KEY (facultad_id) REFERENCES facultad(facultad_id)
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

CREATE TABLE plan_curso (
    plan_estudio_id INT NOT NULL,
    curso_id INT NOT NULL,
    ciclo_sugerido INT NOT NULL,
    es_obligatorio BIT NOT NULL,
    CONSTRAINT PK_plan_curso PRIMARY KEY (plan_estudio_id, curso_id),
    CONSTRAINT FK_plan_curso_plan_estudio FOREIGN KEY (plan_estudio_id) REFERENCES plan_estudio(plan_estudio_id),
    CONSTRAINT FK_plan_curso_curso FOREIGN KEY (curso_id) REFERENCES curso(curso_id)
);

CREATE TABLE prerrequisito (
    curso_id INT NOT NULL,
    curso_requisito_id INT NOT NULL,
    CONSTRAINT PK_prerrequisito PRIMARY KEY (curso_id, curso_requisito_id),
    CONSTRAINT FK_prerrequisito_curso FOREIGN KEY (curso_id) REFERENCES curso(curso_id),
    CONSTRAINT FK_prerrequisito_curso_req FOREIGN KEY (curso_requisito_id) REFERENCES curso(curso_id)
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

CREATE TABLE turno_matricula (
    turno_matricula_id INT NOT NULL,
    ciclo_academico_id INT NOT NULL,
    numero_turno INT NOT NULL,
    promedio_minimo DECIMAL(4,2) NOT NULL,
    promedio_maximo DECIMAL(4,2) NOT NULL,
    tope_creditos INT NOT NULL,
    fecha_hora_inicio DATETIME NOT NULL,
    fecha_hora_fin DATETIME NOT NULL,
    CONSTRAINT PK_turno_matricula PRIMARY KEY (turno_matricula_id),
    CONSTRAINT FK_turno_matricula_ciclo FOREIGN KEY (ciclo_academico_id) REFERENCES ciclo_academico(ciclo_academico_id),
    CONSTRAINT UQ_turno_matricula_ciclo_numero UNIQUE (ciclo_academico_id, numero_turno)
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
    CONSTRAINT FK_estudiante_plan_estudio FOREIGN KEY (plan_estudio_id) REFERENCES plan_estudio(plan_estudio_id),
    CONSTRAINT UQ_estudiante_usuario_id UNIQUE (usuario_id),
    CONSTRAINT UQ_estudiante_codigo UNIQUE (codigo)
);

CREATE TABLE asignacion_tutor (
    asignacion_tutor_id INT NOT NULL,
    docente_id INT NOT NULL,
    estudiante_id INT NOT NULL,
    ciclo_academico_id INT NOT NULL,
    fecha_asignacion DATE NOT NULL,
    estado VARCHAR(20) NOT NULL,
    CONSTRAINT PK_asignacion_tutor PRIMARY KEY (asignacion_tutor_id),
    CONSTRAINT FK_asignacion_tutor_docente FOREIGN KEY (docente_id) REFERENCES docente(docente_id),
    CONSTRAINT FK_asignacion_tutor_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiante(estudiante_id),
    CONSTRAINT FK_asignacion_tutor_ciclo FOREIGN KEY (ciclo_academico_id) REFERENCES ciclo_academico(ciclo_academico_id),
    CONSTRAINT UQ_asignacion_tutor_est_ciclo UNIQUE (estudiante_id, ciclo_academico_id)
);

