-- RutaAcademica — Módulo transversal: Seguridad, configuración y auditoría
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
    CONSTRAINT UQ_docente_usuario_id UNIQUE (usuario_id),
    CONSTRAINT UQ_docente_codigo UNIQUE (codigo)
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
    CONSTRAINT FK_matricula_usuario_registra FOREIGN KEY (usuario_registra_id) REFERENCES usuario(usuario_id),
    CONSTRAINT UQ_matricula_estudiante_seccion UNIQUE (estudiante_id, seccion_id),
    CONSTRAINT UQ_matricula_id_seccion UNIQUE (matricula_id, seccion_id)
);

CREATE TABLE parametro_sistema (
    parametro_sistema_id INT NOT NULL,
    clave VARCHAR(100) NOT NULL,
    valor VARCHAR(255) NOT NULL,
    descripcion VARCHAR(500) NOT NULL,
    usuario_modifica_id INT NOT NULL,
    fecha_modificacion DATETIME NOT NULL,
    CONSTRAINT PK_parametro_sistema PRIMARY KEY (parametro_sistema_id),
    CONSTRAINT FK_parametro_sistema_usuario FOREIGN KEY (usuario_modifica_id) REFERENCES usuario(usuario_id),
    CONSTRAINT UQ_parametro_sistema_clave UNIQUE (clave)
);

CREATE TABLE auditoria (
    auditoria_id INT NOT NULL,
    usuario_id INT NOT NULL,
    tabla_afectada VARCHAR(100) NOT NULL,
    registro_afectado VARCHAR(100) NOT NULL,
    operacion VARCHAR(20) NOT NULL,
    fecha_hora DATETIME NOT NULL,
    detalle VARCHAR(MAX) NULL,
    CONSTRAINT PK_auditoria PRIMARY KEY (auditoria_id),
    CONSTRAINT FK_auditoria_usuario FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id)
);

