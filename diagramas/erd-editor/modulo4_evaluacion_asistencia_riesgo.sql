-- RutaAcademica — Módulo 4 (Paucar): Evaluación, asistencia y riesgo
-- DDL simplificado para ERD Editor (Import SQL DDL). Generado por generar_diagramas.js.
-- Las FK hacia tablas de otros módulos se omiten en las vistas por módulo.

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
    CONSTRAINT UQ_docente_usuario_id UNIQUE (usuario_id),
    CONSTRAINT UQ_docente_codigo UNIQUE (codigo)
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
    CONSTRAINT FK_seccion_ciclo_academico FOREIGN KEY (ciclo_academico_id) REFERENCES ciclo_academico(ciclo_academico_id),
    CONSTRAINT FK_seccion_docente FOREIGN KEY (docente_id) REFERENCES docente(docente_id),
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
    CONSTRAINT UQ_estudiante_usuario_id UNIQUE (usuario_id),
    CONSTRAINT UQ_estudiante_codigo UNIQUE (codigo)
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
    CONSTRAINT UQ_matricula_estudiante_seccion UNIQUE (estudiante_id, seccion_id),
    CONSTRAINT UQ_matricula_id_seccion UNIQUE (matricula_id, seccion_id)
);

CREATE TABLE evaluacion (
    evaluacion_id INT NOT NULL,
    seccion_id INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    fecha DATE NOT NULL,
    peso_porcentual DECIMAL(5,2) NOT NULL,
    CONSTRAINT PK_evaluacion PRIMARY KEY (evaluacion_id),
    CONSTRAINT FK_evaluacion_seccion FOREIGN KEY (seccion_id) REFERENCES seccion(seccion_id),
    CONSTRAINT UQ_evaluacion_id_seccion UNIQUE (evaluacion_id, seccion_id)
);

CREATE TABLE calificacion (
    calificacion_id INT NOT NULL,
    evaluacion_id INT NOT NULL,
    matricula_id INT NOT NULL,
    seccion_id INT NOT NULL,
    nota DECIMAL(4,2) NOT NULL,
    fecha_registro DATETIME NOT NULL,
    CONSTRAINT PK_calificacion PRIMARY KEY (calificacion_id),
    CONSTRAINT FK_calificacion_evaluacion FOREIGN KEY (evaluacion_id, seccion_id) REFERENCES evaluacion(evaluacion_id, seccion_id),
    CONSTRAINT FK_calificacion_matricula FOREIGN KEY (matricula_id, seccion_id) REFERENCES matricula(matricula_id, seccion_id),
    CONSTRAINT UQ_calificacion_eval_matricula UNIQUE (evaluacion_id, matricula_id)
);

CREATE TABLE sesion_clase (
    sesion_clase_id INT NOT NULL,
    seccion_id INT NOT NULL,
    fecha DATE NOT NULL,
    tema VARCHAR(255) NULL,
    CONSTRAINT PK_sesion_clase PRIMARY KEY (sesion_clase_id),
    CONSTRAINT FK_sesion_clase_seccion FOREIGN KEY (seccion_id) REFERENCES seccion(seccion_id),
    CONSTRAINT UQ_sesion_clase_id_seccion UNIQUE (sesion_clase_id, seccion_id)
);

CREATE TABLE asistencia (
    asistencia_id INT NOT NULL,
    sesion_clase_id INT NOT NULL,
    matricula_id INT NOT NULL,
    seccion_id INT NOT NULL,
    estado VARCHAR(20) NOT NULL,
    CONSTRAINT PK_asistencia PRIMARY KEY (asistencia_id),
    CONSTRAINT FK_asistencia_sesion_clase FOREIGN KEY (sesion_clase_id, seccion_id) REFERENCES sesion_clase(sesion_clase_id, seccion_id),
    CONSTRAINT FK_asistencia_matricula FOREIGN KEY (matricula_id, seccion_id) REFERENCES matricula(matricula_id, seccion_id),
    CONSTRAINT UQ_asistencia_sesion_matricula UNIQUE (sesion_clase_id, matricula_id)
);

CREATE TABLE indicador_riesgo (
    indicador_riesgo_id INT NOT NULL,
    matricula_id INT NOT NULL,
    nota_promedio_parcial DECIMAL(4,2) NULL,
    porcentaje_asistencia DECIMAL(5,2) NULL,
    nivel_riesgo VARCHAR(20) NOT NULL,
    fecha_calculo DATETIME NOT NULL,
    CONSTRAINT PK_indicador_riesgo PRIMARY KEY (indicador_riesgo_id),
    CONSTRAINT FK_indicador_riesgo_matricula FOREIGN KEY (matricula_id) REFERENCES matricula(matricula_id),
    CONSTRAINT UQ_indicador_riesgo_matricula UNIQUE (matricula_id)
);

CREATE TABLE alerta_riesgo (
    alerta_riesgo_id INT NOT NULL,
    matricula_id INT NOT NULL,
    docente_id INT NULL,
    fecha_generacion DATETIME NOT NULL,
    motivo VARCHAR(30) NOT NULL,
    estado VARCHAR(20) NOT NULL,
    CONSTRAINT PK_alerta_riesgo PRIMARY KEY (alerta_riesgo_id),
    CONSTRAINT FK_alerta_riesgo_matricula FOREIGN KEY (matricula_id) REFERENCES matricula(matricula_id),
    CONSTRAINT FK_alerta_riesgo_docente FOREIGN KEY (docente_id) REFERENCES docente(docente_id)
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

CREATE TABLE sesion_tutoria (
    sesion_tutoria_id INT NOT NULL,
    asignacion_tutor_id INT NOT NULL,
    fecha DATETIME NOT NULL,
    duracion_minutos INT NOT NULL,
    temas_tratados VARCHAR(500) NOT NULL,
    compromisos VARCHAR(500) NULL,
    CONSTRAINT PK_sesion_tutoria PRIMARY KEY (sesion_tutoria_id),
    CONSTRAINT FK_sesion_tutoria_asignacion FOREIGN KEY (asignacion_tutor_id) REFERENCES asignacion_tutor(asignacion_tutor_id)
);

