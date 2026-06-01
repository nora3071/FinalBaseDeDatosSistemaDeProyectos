USE master
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'SistemaGestionProyectos')
BEGIN
    
    
    DROP DATABASE SistemaGestionProyectos;
END

CREATE DATABASE SistemaGestionProyectos;
GO

USE SistemaGestionProyectos;
GO


CREATE SCHEMA Catalogos;
GO
CREATE SCHEMA Proyectos;
GO
CREATE SCHEMA Financiero;
GO
CREATE SCHEMA Seguridad;
GO
CREATE SCHEMA Auditoria;
GO



CREATE TABLE Catalogos.COLABORADOR (
    id_colaborador INT IDENTITY(1,1) CONSTRAINT PK_colaborador_id PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    role VARCHAR(80) NOT NULL,
    perfil_profesional NVARCHAR(MAX),
    horas_max_semana INT NOT NULL DEFAULT 40,
    
    created_at DATETIME CONSTRAINT df_colaborador_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT CK_HORAS_MAX CHECK (horas_max_semana > 0)
);
GO

CREATE TABLE Catalogos.PROVEEDOR (
    id_proveedor INT IDENTITY(1,1) CONSTRAINT PK_proveedor_id PRIMARY KEY,
    nombre_empresa VARCHAR(150) NOT NULL UNIQUE,
    contacto VARCHAR(100),
    telefono VARCHAR(20),
    rubro VARCHAR(80),
    
    created_at DATETIME CONSTRAINT df_proveedor_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL
);
GO

CREATE TABLE Catalogos.TIPO_INCIDENCIA (
    id_tipo_incidencia INT IDENTITY(1,1) CONSTRAINT PK_tipo_incidencia_id PRIMARY KEY,
    nombre_tipo VARCHAR(100) NOT NULL UNIQUE,
    prioridad VARCHAR(20) NOT NULL DEFAULT 'Media',
    tiempo_respuesta INT NOT NULL DEFAULT 24,
    
    created_at DATETIME CONSTRAINT df_tipo_incidencia_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT CK_PRIORIDAD CHECK (prioridad IN ('Baja', 'Media', 'Alta', 'Critica'))
);
GO

CREATE TABLE Catalogos.HABILIDAD (
    id_habilidad INT IDENTITY(1,1) CONSTRAINT PK_habilidad_id PRIMARY KEY,
    nombre_habilidad VARCHAR(100) NOT NULL UNIQUE,
    categoria VARCHAR(60) NOT NULL,
    
    created_at DATETIME CONSTRAINT df_habilidad_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL
);
GO

CREATE TABLE Catalogos.IDIOMA (
    id_idioma INT IDENTITY(1,1) CONSTRAINT PK_idioma_id PRIMARY KEY,
    nombre_idioma VARCHAR(60) NOT NULL UNIQUE,
    codigo_iso CHAR(2) NOT NULL UNIQUE,
    
    created_at DATETIME CONSTRAINT df_idioma_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL
);
GO



CREATE TABLE Seguridad.USUARIO_SISTEMA (
    id_usuario INT IDENTITY(1,1) CONSTRAINT PK_usuariosistema_id PRIMARY KEY,
    id_colaborador INT UNIQUE NOT NULL,
    nombre_usuario VARCHAR(80) NOT NULL UNIQUE,
    rol_sistema VARCHAR(30) NOT NULL DEFAULT 'Colaborador',
    activo BIT NOT NULL DEFAULT 1,
    
    created_at DATETIME CONSTRAINT df_usuariosistema_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_usuariosistema_colaborador FOREIGN KEY (id_colaborador) REFERENCES Catalogos.COLABORADOR(id_colaborador),
    CONSTRAINT CK_ROL_USUARIO CHECK (rol_sistema IN ('Administrador', 'Coordinador', 'RRHH', 'Colaborador'))
);
GO


CREATE TABLE Proyectos.PROYECTO (
    id_proyecto INT IDENTITY(1,1) CONSTRAINT PK_proyecto_id PRIMARY KEY,
    nombre NVARCHAR(200) NOT NULL UNIQUE,
    objetivo NVARCHAR(MAX) NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    presupuesto_inicial DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    estado VARCHAR(30) NOT NULL DEFAULT 'Creado',
    
    created_at DATETIME CONSTRAINT df_proyecto_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT CK_PROYECTO_ESTADO CHECK (estado IN ('Creado', 'En ejecución', 'En evaluación', 'Cerrado')),
    CONSTRAINT CK_PROYECTO_FECHAS CHECK (fecha_inicio < fecha_fin)
);
GO

CREATE TABLE Proyectos.HITO (
    id_hito INT IDENTITY(1,1) CONSTRAINT PK_hito_id PRIMARY KEY,
    id_proyecto INT NOT NULL,
    nombre_hito VARCHAR(150) NOT NULL,
    fecha_clave DATE NOT NULL,
    entregable NVARCHAR(MAX),
    es_critico BIT NOT NULL DEFAULT 0,
    
    created_at DATETIME CONSTRAINT df_hito_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_hito_proyecto FOREIGN KEY (id_proyecto) REFERENCES Proyectos.PROYECTO(id_proyecto)
);
GO

CREATE TABLE Proyectos.TAREA (
    id_tarea INT IDENTITY(1,1) CONSTRAINT PK_tarea_id PRIMARY KEY,
    id_proyecto INT NOT NULL,
    id_hito INT NULL,
    descripcion NVARCHAR(MAX) NOT NULL,
    estado VARCHAR(30) NOT NULL DEFAULT 'Pendiente',
    
    created_at DATETIME CONSTRAINT df_tarea_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_tarea_proyecto FOREIGN KEY (id_proyecto) REFERENCES Proyectos.PROYECTO(id_proyecto),
    CONSTRAINT FK_tarea_hito FOREIGN KEY (id_hito) REFERENCES Proyectos.HITO(id_hito),
    CONSTRAINT CK_TAREA_ESTADO CHECK (estado IN ('Pendiente', 'En progreso', 'Completada', 'Bloqueada'))
);
GO

CREATE TABLE Proyectos.INCIDENCIA (
    id_incidencia INT IDENTITY(1,1) CONSTRAINT PK_incidencia_id PRIMARY KEY,
    id_tarea INT NOT NULL,
    id_colaborador INT NOT NULL,
    id_tipo_incidencia INT NOT NULL,
    descripcion NVARCHAR(MAX) NOT NULL,
    plan_mitigacion NVARCHAR(MAX) NOT NULL,
    fecha_reporte DATETIME NOT NULL DEFAULT GETDATE(),
    
    created_at DATETIME CONSTRAINT df_incidencia_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_incidencia_tarea FOREIGN KEY (id_tarea) REFERENCES Proyectos.TAREA(id_tarea),
    CONSTRAINT FK_incidencia_colaborador FOREIGN KEY (id_colaborador) REFERENCES Catalogos.COLABORADOR(id_colaborador),
    CONSTRAINT FK_incidencia_tipo_incidencia FOREIGN KEY (id_tipo_incidencia) REFERENCES Catalogos.TIPO_INCIDENCIA(id_tipo_incidencia)
);
GO

CREATE TABLE Proyectos.ENTREGABLE (
    id_entregable INT IDENTITY(1,1) CONSTRAINT PK_entregable_id PRIMARY KEY,
    id_proyecto INT NOT NULL,
    nombre VARCHAR(200) NOT NULL,
    criterio_aceptacion NVARCHAR(MAX) NOT NULL,
    estado_validacion VARCHAR(30) NOT NULL DEFAULT 'Pendiente',
    fecha_validacion DATE NULL,
    
    created_at DATETIME CONSTRAINT df_entregable_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_entregable_proyecto FOREIGN KEY (id_proyecto) REFERENCES Proyectos.PROYECTO(id_proyecto),
    CONSTRAINT CK_ESTADO_VALIDACION CHECK (estado_validacion IN ('Pendiente', 'Aceptado', 'Rechazado'))
);
GO

CREATE TABLE Proyectos.BITACORA (
    id_registro INT IDENTITY(1,1) CONSTRAINT PK_bitacora_id PRIMARY KEY,
    id_tarea INT NOT NULL,
    id_colaborador INT NOT NULL,
    fecha_registro DATE NOT NULL DEFAULT GETDATE(),
    horas_trabajadas DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    descripcion_actividad NVARCHAR(MAX) NOT NULL,
    percentage_avance DECIMAL(5,2) NOT NULL DEFAULT 0.00, -- Mantenido estructuralmente
    porcentaje_avance DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    
    created_at DATETIME CONSTRAINT df_bitacora_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_bitacora_tarea FOREIGN KEY (id_tarea) REFERENCES Proyectos.TAREA(id_tarea),
    CONSTRAINT FK_bitacora_colaborador FOREIGN KEY (id_colaborador) REFERENCES Catalogos.COLABORADOR(id_colaborador)
);
GO

CREATE TABLE Proyectos.DOCUMENTO_PROYECTO (
    id_documento INT IDENTITY(1,1) CONSTRAINT PK_documento_id PRIMARY KEY,
    id_proyecto INT NOT NULL,
    nombre_documento VARCHAR(200) NOT NULL,
    tipo_documento VARCHAR(100) NOT NULL,
    ruta_archivo VARCHAR(300) NOT NULL,
    fecha_subida DATETIME NOT NULL DEFAULT GETDATE(),
    
    created_at DATETIME CONSTRAINT df_documentoproyecto_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_documentoproyecto_proyecto FOREIGN KEY (id_proyecto) REFERENCES Proyectos.PROYECTO(id_proyecto)
);
GO

CREATE TABLE Proyectos.RETROALIMENTACION (
    id_retroalimentacion INT IDENTITY(1,1) CONSTRAINT PK_retroalimentacion_id PRIMARY KEY,
    id_proyecto INT NOT NULL,
    descripcion NVARCHAR(MAX) NOT NULL,
    categoria VARCHAR(100) NOT NULL,
    fecha_registro DATE NOT NULL DEFAULT GETDATE(),
    
    created_at DATETIME CONSTRAINT df_retroalimentacion_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_retroalimentacion_proyecto FOREIGN KEY (id_proyecto) REFERENCES Proyectos.PROYECTO(id_proyecto)
);
GO



CREATE TABLE Financiero.PRESUPUESTO (
    id_presupuesto INT IDENTITY(1,1) CONSTRAINT PK_presupuesto_id PRIMARY KEY,
    id_proyecto INT NOT NULL,
    monto_aprobado DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    monto_ejecutado DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    saldo_disponible DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    estado_presupuesto VARCHAR(30) NOT NULL DEFAULT 'Aprobado',
    
    created_at DATETIME CONSTRAINT df_presupuesto_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_presupuesto_proyecto FOREIGN KEY (id_proyecto) REFERENCES Proyectos.PROYECTO(id_proyecto)
);
GO

CREATE TABLE Financiero.ADQUISICION (
    id_adquisicion INT IDENTITY(1,1) CONSTRAINT PK_adquisicion_id PRIMARY KEY,
    id_proyecto INT NOT NULL,
    id_proveedor INT NOT NULL,
    insumo VARCHAR(200) NOT NULL,
    cantidad INT NOT NULL DEFAULT 1,
    costo_unitario DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    estado_compra VARCHAR(30) NOT NULL DEFAULT 'Solicitada',
    
    created_at DATETIME CONSTRAINT df_adquisicion_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_adquisicion_proyecto FOREIGN KEY (id_proyecto) REFERENCES Proyectos.PROYECTO(id_proyecto),
    CONSTRAINT FK_adquisicion_proveedor FOREIGN KEY (id_proveedor) REFERENCES Catalogos.PROVEEDOR(id_proveedor),
    CONSTRAINT CK_ESTADO_COMPRA CHECK (estado_compra IN ('Solicitada', 'Aprobada', 'Rechazada', 'Entregada'))
);
GO

CREATE TABLE Financiero.GASTO_PRESUPUESTARIO (
    id_gasto INT IDENTITY(1,1) CONSTRAINT PK_gasto_id PRIMARY KEY,
    id_proyecto INT NOT NULL,
    id_adquisicion INT NULL,
    id_presupuesto INT NOT NULL,
    rubro VARCHAR(100) NOT NULL,
    monto DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    fecha_gasto DATE NOT NULL DEFAULT GETDATE(),
    numero_factura VARCHAR(50),
    
    created_at DATETIME CONSTRAINT df_gastopresupuestario_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_gastopresupuestario_proyecto FOREIGN KEY (id_proyecto) REFERENCES Proyectos.PROYECTO(id_proyecto),
    CONSTRAINT FK_gastopresupuestario_adquisicion FOREIGN KEY (id_adquisicion) REFERENCES Financiero.ADQUISICION(id_adquisicion),
    CONSTRAINT FK_gastopresupuestario_presupuesto FOREIGN KEY (id_presupuesto) REFERENCES Financiero.PRESUPUESTO(id_presupuesto)
);
GO



CREATE TABLE Auditoria.AUDITORIA (
    id_auditoria INT IDENTITY(1,1) CONSTRAINT PK_auditoria_id PRIMARY KEY,
    tabla_modificada VARCHAR(100) NOT NULL,
    id_registro INT NOT NULL,
    accion VARCHAR(20) NOT NULL,
    usuario_responsable INT NOT NULL,
    fecha_cambio DATETIME NOT NULL DEFAULT GETDATE(),
    detalle_cambio NVARCHAR(MAX) NOT NULL,
    
    created_at DATETIME CONSTRAINT df_auditoria_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_auditoria_usuariosistema FOREIGN KEY (usuario_responsable) REFERENCES Seguridad.USUARIO_SISTEMA(id_usuario),
    CONSTRAINT CK_ACCION_AUDITORIA CHECK (accion IN ('INSERT', 'UPDATE', 'DELETE'))
);
GO


CREATE TABLE Proyectos.ASIGNACION (
    id_colaborador INT NOT NULL,
    id_proyecto INT NOT NULL,
    horas_asignadas INT NOT NULL DEFAULT 0,
    rol_en_proyecto VARCHAR(80) NOT NULL,
    fecha_asignacion DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    
    created_at DATETIME CONSTRAINT df_asignacion_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_asignacion_colaborador FOREIGN KEY (id_colaborador) REFERENCES Catalogos.COLABORADOR(id_colaborador),
    CONSTRAINT FK_asignacion_proyecto FOREIGN KEY (id_proyecto) REFERENCES Proyectos.PROYECTO(id_proyecto),
    CONSTRAINT PK_asignacion PRIMARY KEY (id_colaborador, id_proyecto)
);
GO

CREATE TABLE Proyectos.TAREA_RESPONSABLE (
    id_tarea INT NOT NULL,
    id_colaborador INT NOT NULL,
    es_responsable_principal BIT NOT NULL DEFAULT 0,
    
    created_at DATETIME CONSTRAINT df_tarearesponsable_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_tarearesponsable_tarea FOREIGN KEY (id_tarea) REFERENCES Proyectos.TAREA(id_tarea),
    CONSTRAINT FK_tarearesponsable_colaborador FOREIGN KEY (id_colaborador) REFERENCES Catalogos.COLABORADOR(id_colaborador),
    CONSTRAINT PK_tarea_responsable PRIMARY KEY (id_tarea, id_colaborador)
);
GO

CREATE TABLE Proyectos.DEPENDENCIA_TAREA (
    id_tarea INT NOT NULL,
    id_predecesora INT NOT NULL,
    tipo_dependencia VARCHAR(30) DEFAULT 'FS',
    
    created_at DATETIME CONSTRAINT df_dependenciatarea_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_dependenciatarea_tarea FOREIGN KEY (id_tarea) REFERENCES Proyectos.TAREA(id_tarea),
    CONSTRAINT FK_dependenciatarea_predecesora FOREIGN KEY (id_predecesora) REFERENCES Proyectos.TAREA(id_tarea),
    CONSTRAINT PK_dependencia_tarea PRIMARY KEY (id_tarea, id_predecesora)
);
GO

CREATE TABLE Proyectos.COLABORADOR_HABILIDAD (
    id_colaborador INT NOT NULL,
    id_habilidad INT NOT NULL,
    nivel VARCHAR(20) NOT NULL DEFAULT 'Básico',
    fecha_certificacion DATE NULL,
    
    created_at DATETIME CONSTRAINT df_colaboradorhabilidad_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_colaboradorhabilidad_colaborador FOREIGN KEY (id_colaborador) REFERENCES Catalogos.COLABORADOR(id_colaborador),
    CONSTRAINT FK_colaboradorhabilidad_habilidad FOREIGN KEY (id_habilidad) REFERENCES Catalogos.HABILIDAD(id_habilidad),
    CONSTRAINT PK_colaborador_habilidad PRIMARY KEY (id_colaborador, id_habilidad),
    CONSTRAINT CK_NIVEL_HABILIDAD CHECK (nivel IN ('Básico', 'Intermedio', 'Avanzado', 'Experto'))
);
GO

CREATE TABLE Proyectos.COLABORADOR_IDIOMA (
    id_colaborador INT NOT NULL,
    id_idioma INT NOT NULL,
    nivel_idioma VARCHAR(20) NOT NULL DEFAULT 'B1',
    
    created_at DATETIME CONSTRAINT df_colaboradoridioma_created_at DEFAULT GETDATE(),
    updated_at DATETIME NULL,
    deleted_at DATETIME NULL,

    CONSTRAINT FK_colaboradoridioma_colaborador FOREIGN KEY (id_colaborador) REFERENCES Catalogos.COLABORADOR(id_colaborador),
    CONSTRAINT FK_colaboradoridioma_idioma FOREIGN KEY (id_idioma) REFERENCES Catalogos.IDIOMA(id_idioma),
    CONSTRAINT PK_colaborador_idioma PRIMARY KEY (id_colaborador, id_idioma),
    CONSTRAINT CK_NIVEL_IDIOMA CHECK (nivel_idioma IN ('A1', 'A2', 'B1', 'B2', 'C1', 'C2', 'Nativo'))
);
GO