IF DB_ID(N'GestorInvestigacionDB') IS NULL
BEGIN
    CREATE DATABASE GestorInvestigacionDB;
END;
GO

USE GestorInvestigacionDB;
GO

CREATE TABLE dbo.Usuario
(
    usuario_id       INT IDENTITY(1,1) NOT NULL,
    nombres          NVARCHAR(80) NOT NULL,
    apellidos        NVARCHAR(80) NOT NULL,
    correo           NVARCHAR(150) NOT NULL,
    password_hash    NVARCHAR(255) NOT NULL,
    rol              NVARCHAR(15) NOT NULL,
    estado           BIT NOT NULL CONSTRAINT DF_Usuario_estado DEFAULT (1),
    fecha_registro   DATETIME2(0) NOT NULL CONSTRAINT DF_Usuario_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Usuario PRIMARY KEY CLUSTERED (usuario_id),
    CONSTRAINT UQ_Usuario_correo UNIQUE NONCLUSTERED (correo),
    CONSTRAINT UQ_Usuario_id_rol UNIQUE NONCLUSTERED (usuario_id, rol),
    CONSTRAINT CK_Usuario_rol CHECK (rol IN (N'Estudiante', N'Docente'))
);
GO

/* Las tablas de especializacion comparten el ID de Usuario.
   rol_ref y su CHECK permiten que la FK compuesta asegure que el subtipo
   corresponda con el rol declarado en Usuario. */
CREATE TABLE dbo.Estudiante
(
    estudiante_id INT NOT NULL,
    rol_ref       NVARCHAR(15) NOT NULL CONSTRAINT DF_Estudiante_rol DEFAULT (N'Estudiante'),
    CONSTRAINT PK_Estudiante PRIMARY KEY CLUSTERED (estudiante_id),
    CONSTRAINT CK_Estudiante_rol CHECK (rol_ref = N'Estudiante'),
    CONSTRAINT FK_Estudiante_Usuario FOREIGN KEY (estudiante_id, rol_ref)
        REFERENCES dbo.Usuario (usuario_id, rol)
);
GO

CREATE TABLE dbo.Docente
(
    docente_id INT NOT NULL,
    rol_ref    NVARCHAR(15) NOT NULL CONSTRAINT DF_Docente_rol DEFAULT (N'Docente'),
    CONSTRAINT PK_Docente PRIMARY KEY CLUSTERED (docente_id),
    CONSTRAINT CK_Docente_rol CHECK (rol_ref = N'Docente'),
    CONSTRAINT FK_Docente_Usuario FOREIGN KEY (docente_id, rol_ref)
        REFERENCES dbo.Usuario (usuario_id, rol)
);
GO

CREATE TABLE dbo.RecuperacionCredencial
(
    recuperacion_id INT IDENTITY(1,1) NOT NULL,
    usuario_id      INT NOT NULL,
    token_hash      NVARCHAR(255) NOT NULL,
    fecha_expiracion DATETIME2(0) NOT NULL,
    utilizado       BIT NOT NULL CONSTRAINT DF_Recuperacion_utilizado DEFAULT (0),
    CONSTRAINT PK_RecuperacionCredencial PRIMARY KEY CLUSTERED (recuperacion_id),
    CONSTRAINT UQ_Recuperacion_token UNIQUE NONCLUSTERED (token_hash),
    CONSTRAINT FK_Recuperacion_Usuario FOREIGN KEY (usuario_id)
        REFERENCES dbo.Usuario (usuario_id)
);
GO

CREATE TABLE dbo.Curso
(
    curso_id          INT IDENTITY(1,1) NOT NULL,
    docente_id        INT NOT NULL,
    nombre            NVARCHAR(120) NOT NULL,
    seccion           NVARCHAR(30) NOT NULL,
    descripcion       NVARCHAR(500) NULL,
    periodo_academico NVARCHAR(30) NULL,
    codigo_acceso     VARCHAR(30) NOT NULL,
    fecha_inicio      DATE NULL,
    fecha_fin         DATE NULL,
    activo            BIT NOT NULL CONSTRAINT DF_Curso_activo DEFAULT (1),
    row_version       ROWVERSION NOT NULL,
    CONSTRAINT PK_Curso PRIMARY KEY CLUSTERED (curso_id),
    CONSTRAINT UQ_Curso_codigo UNIQUE NONCLUSTERED (codigo_acceso),
    CONSTRAINT UQ_Curso_id_docente UNIQUE NONCLUSTERED (curso_id, docente_id),
    CONSTRAINT FK_Curso_Docente FOREIGN KEY (docente_id)
        REFERENCES dbo.Docente (docente_id),
    CONSTRAINT CK_Curso_fechas CHECK (fecha_fin IS NULL OR fecha_inicio IS NULL OR fecha_fin >= fecha_inicio)
);
GO

CREATE TABLE dbo.InscripcionCurso
(
    inscripcion_id    INT IDENTITY(1,1) NOT NULL,
    curso_id          INT NOT NULL,
    estudiante_id     INT NOT NULL,
    fecha_inscripcion DATETIME2(0) NOT NULL CONSTRAINT DF_Inscripcion_fecha DEFAULT (SYSDATETIME()),
    estado            NVARCHAR(20) NOT NULL CONSTRAINT DF_Inscripcion_estado DEFAULT (N'Activo'),
    CONSTRAINT PK_InscripcionCurso PRIMARY KEY CLUSTERED (inscripcion_id),
    CONSTRAINT UQ_Inscripcion_curso_estudiante UNIQUE NONCLUSTERED (curso_id, estudiante_id),
    CONSTRAINT FK_Inscripcion_Curso FOREIGN KEY (curso_id)
        REFERENCES dbo.Curso (curso_id),
    CONSTRAINT FK_Inscripcion_Estudiante FOREIGN KEY (estudiante_id)
        REFERENCES dbo.Estudiante (estudiante_id)
);
GO

CREATE TABLE dbo.Equipo
(
    equipo_id      INT IDENTITY(1,1) NOT NULL,
    curso_id       INT NOT NULL,
    nombre         NVARCHAR(100) NOT NULL,
    fecha_creacion DATETIME2(0) NOT NULL CONSTRAINT DF_Equipo_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Equipo PRIMARY KEY CLUSTERED (equipo_id),
    CONSTRAINT UQ_Equipo_id_curso UNIQUE NONCLUSTERED (equipo_id, curso_id),
    CONSTRAINT FK_Equipo_Curso FOREIGN KEY (curso_id)
        REFERENCES dbo.Curso (curso_id)
);
GO

CREATE TABLE dbo.MembresiaEquipo
(
    membresia_id INT IDENTITY(1,1) NOT NULL,
    equipo_id    INT NOT NULL,
    curso_id     INT NOT NULL,
    estudiante_id INT NOT NULL,
    rol_equipo   NVARCHAR(20) NOT NULL CONSTRAINT DF_Membresia_rol DEFAULT (N'Integrante'),
    fecha_ingreso DATETIME2(0) NOT NULL CONSTRAINT DF_Membresia_fecha DEFAULT (SYSDATETIME()),
    activo       BIT NOT NULL CONSTRAINT DF_Membresia_activo DEFAULT (1),
    CONSTRAINT PK_MembresiaEquipo PRIMARY KEY CLUSTERED (membresia_id),
    CONSTRAINT UQ_Membresia_id_equipo UNIQUE NONCLUSTERED (membresia_id, equipo_id),
    CONSTRAINT FK_Membresia_EquipoCurso FOREIGN KEY (equipo_id, curso_id)
        REFERENCES dbo.Equipo (equipo_id, curso_id),
    CONSTRAINT FK_Membresia_Inscripcion FOREIGN KEY (curso_id, estudiante_id)
        REFERENCES dbo.InscripcionCurso (curso_id, estudiante_id),
    CONSTRAINT CK_Membresia_rol CHECK (rol_equipo IN (N'Lider', N'Integrante'))
);
GO


CREATE TABLE dbo.Proyecto
(
    proyecto_id     INT IDENTITY(1,1) NOT NULL,
    equipo_id       INT NOT NULL,
    nombre          NVARCHAR(180) NOT NULL,
    descripcion     NVARCHAR(MAX) NULL,
    objetivo_general NVARCHAR(MAX) NULL,
    fecha_inicio    DATE NULL,
    fecha_fin       DATE NULL,
    estado          NVARCHAR(30) NOT NULL CONSTRAINT DF_Proyecto_estado DEFAULT (N'En desarrollo'),
    row_version     ROWVERSION NOT NULL,
    CONSTRAINT PK_Proyecto PRIMARY KEY CLUSTERED (proyecto_id),
    CONSTRAINT UQ_Proyecto_equipo UNIQUE NONCLUSTERED (equipo_id),
    CONSTRAINT UQ_Proyecto_id_equipo UNIQUE NONCLUSTERED (proyecto_id, equipo_id),
    CONSTRAINT FK_Proyecto_Equipo FOREIGN KEY (equipo_id)
        REFERENCES dbo.Equipo (equipo_id),
    CONSTRAINT CK_Proyecto_fechas CHECK (fecha_fin IS NULL OR fecha_inicio IS NULL OR fecha_fin >= fecha_inicio)
);
GO

CREATE TABLE dbo.Etapa
(
    etapa_id      INT IDENTITY(1,1) NOT NULL,
    proyecto_id   INT NOT NULL,
    nombre        NVARCHAR(120) NOT NULL,
    descripcion   NVARCHAR(MAX) NULL,
    numero_orden  INT NOT NULL,
    fecha_inicio  DATE NULL,
    fecha_limite  DATE NULL,
    estado        NVARCHAR(20) NOT NULL CONSTRAINT DF_Etapa_estado DEFAULT (N'Planificada'),
    CONSTRAINT PK_Etapa PRIMARY KEY CLUSTERED (etapa_id),
    CONSTRAINT UQ_Etapa_id_proyecto UNIQUE NONCLUSTERED (etapa_id, proyecto_id),
    CONSTRAINT UQ_Etapa_orden UNIQUE NONCLUSTERED (proyecto_id, numero_orden),
    CONSTRAINT FK_Etapa_Proyecto FOREIGN KEY (proyecto_id)
        REFERENCES dbo.Proyecto (proyecto_id),
    CONSTRAINT CK_Etapa_orden CHECK (numero_orden > 0),
    CONSTRAINT CK_Etapa_fechas CHECK (fecha_limite IS NULL OR fecha_inicio IS NULL OR fecha_limite >= fecha_inicio)
);
GO

CREATE TABLE dbo.Hito
(
    hito_id       INT IDENTITY(1,1) NOT NULL,
    etapa_id      INT NOT NULL,
    nombre        NVARCHAR(120) NOT NULL,
    descripcion   NVARCHAR(MAX) NULL,
    fecha_limite  DATE NOT NULL,
    estado        NVARCHAR(20) NOT NULL CONSTRAINT DF_Hito_estado DEFAULT (N'Pendiente'),
    CONSTRAINT PK_Hito PRIMARY KEY CLUSTERED (hito_id),
    CONSTRAINT FK_Hito_Etapa FOREIGN KEY (etapa_id)
        REFERENCES dbo.Etapa (etapa_id)
);
GO

CREATE TABLE dbo.Tarea
(
    tarea_id       INT IDENTITY(1,1) NOT NULL,
    etapa_id       INT NOT NULL,
    proyecto_id    INT NOT NULL,
    creada_por     INT NOT NULL,
    titulo         NVARCHAR(150) NOT NULL,
    descripcion    NVARCHAR(MAX) NULL,
    estado         NVARCHAR(20) NOT NULL CONSTRAINT DF_Tarea_estado DEFAULT (N'Por hacer'),
    prioridad      NVARCHAR(15) NOT NULL CONSTRAINT DF_Tarea_prioridad DEFAULT (N'Media'),
    fecha_limite   DATETIME2(0) NULL,
    fecha_creacion DATETIME2(0) NOT NULL CONSTRAINT DF_Tarea_fecha DEFAULT (SYSDATETIME()),
    row_version    ROWVERSION NOT NULL,
    CONSTRAINT PK_Tarea PRIMARY KEY CLUSTERED (tarea_id),
    CONSTRAINT UQ_Tarea_id_proyecto UNIQUE NONCLUSTERED (tarea_id, proyecto_id),
    CONSTRAINT FK_Tarea_EtapaProyecto FOREIGN KEY (etapa_id, proyecto_id)
        REFERENCES dbo.Etapa (etapa_id, proyecto_id),
    CONSTRAINT FK_Tarea_Creador FOREIGN KEY (creada_por)
        REFERENCES dbo.Usuario (usuario_id),
    CONSTRAINT CK_Tarea_estado CHECK (estado IN (N'Por hacer', N'En proceso', N'Finalizado')),
    CONSTRAINT CK_Tarea_prioridad CHECK (prioridad IN (N'Baja', N'Media', N'Alta'))
);
GO

CREATE TABLE dbo.ResponsableTarea
(
    responsable_id INT IDENTITY(1,1) NOT NULL,
    tarea_id       INT NOT NULL,
    proyecto_id    INT NOT NULL,
    equipo_id      INT NOT NULL,
    membresia_id   INT NOT NULL,
    porcentaje_responsabilidad DECIMAL(5,2) NOT NULL,
    CONSTRAINT PK_ResponsableTarea PRIMARY KEY CLUSTERED (responsable_id),
    CONSTRAINT UQ_Responsable_Tarea_Membresia UNIQUE NONCLUSTERED (tarea_id, membresia_id),
    CONSTRAINT FK_Responsable_TareaProyecto FOREIGN KEY (tarea_id, proyecto_id)
        REFERENCES dbo.Tarea (tarea_id, proyecto_id),
    CONSTRAINT FK_Responsable_ProyectoEquipo FOREIGN KEY (proyecto_id, equipo_id)
        REFERENCES dbo.Proyecto (proyecto_id, equipo_id),
    CONSTRAINT FK_Responsable_MembresiaEquipo FOREIGN KEY (membresia_id, equipo_id)
        REFERENCES dbo.MembresiaEquipo (membresia_id, equipo_id),
    CONSTRAINT CK_Responsable_porcentaje CHECK (porcentaje_responsabilidad > 0 AND porcentaje_responsabilidad <= 100)
);
GO

CREATE TABLE dbo.EntregaFinal
(
    entrega_id     INT IDENTITY(1,1) NOT NULL,
    proyecto_id    INT NOT NULL,
    equipo_id      INT NOT NULL,
    membresia_id   INT NOT NULL,
    nombre_archivo NVARCHAR(255) NOT NULL,
    ruta_archivo   VARCHAR(500) NOT NULL,
    tipo_archivo   VARCHAR(10) NOT NULL,
    tamanio_bytes  BIGINT NULL,
    fecha_entrega  DATETIME2(0) NOT NULL CONSTRAINT DF_Entrega_fecha DEFAULT (SYSDATETIME()),
    fecha_limite   DATETIME2(0) NOT NULL,
    estado         NVARCHAR(25) NOT NULL CONSTRAINT DF_Entrega_estado DEFAULT (N'Presentado'),
    bloqueada      BIT NOT NULL CONSTRAINT DF_Entrega_bloqueada DEFAULT (0),
    row_version    ROWVERSION NOT NULL,
    CONSTRAINT PK_EntregaFinal PRIMARY KEY CLUSTERED (entrega_id),
    CONSTRAINT UQ_Entrega_id_proyecto_equipo UNIQUE NONCLUSTERED (entrega_id, proyecto_id, equipo_id),
    CONSTRAINT FK_Entrega_ProyectoEquipo FOREIGN KEY (proyecto_id, equipo_id)
        REFERENCES dbo.Proyecto (proyecto_id, equipo_id),
    CONSTRAINT FK_Entrega_MembresiaEquipo FOREIGN KEY (membresia_id, equipo_id)
        REFERENCES dbo.MembresiaEquipo (membresia_id, equipo_id),
    CONSTRAINT CK_Entrega_tipo CHECK (tipo_archivo IN ('PDF', 'DOCX')),
    CONSTRAINT CK_Entrega_estado CHECK (estado IN (N'Pendiente', N'Presentado', N'Fuera de plazo', N'En revision', N'Evaluado')),
    CONSTRAINT CK_Entrega_tamanio CHECK (tamanio_bytes IS NULL OR tamanio_bytes >= 0)
);
GO

CREATE TABLE dbo.Evaluacion
(
    evaluacion_id      INT IDENTITY(1,1) NOT NULL,
    entrega_id         INT NOT NULL,
    proyecto_id        INT NOT NULL,
    equipo_id          INT NOT NULL,
    curso_id           INT NOT NULL,
    docente_id         INT NOT NULL,
    nota_grupal        DECIMAL(5,2) NOT NULL,
    observacion_general NVARCHAR(MAX) NULL,
    fecha_evaluacion   DATETIME2(0) NOT NULL CONSTRAINT DF_Evaluacion_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Evaluacion PRIMARY KEY CLUSTERED (evaluacion_id),
    CONSTRAINT UQ_Evaluacion_entrega UNIQUE NONCLUSTERED (entrega_id),
    CONSTRAINT UQ_Evaluacion_id_proyecto_equipo UNIQUE NONCLUSTERED (evaluacion_id, proyecto_id, equipo_id),
    CONSTRAINT FK_Evaluacion_Entrega FOREIGN KEY (entrega_id, proyecto_id, equipo_id)
        REFERENCES dbo.EntregaFinal (entrega_id, proyecto_id, equipo_id),
    CONSTRAINT FK_Evaluacion_ProyectoEquipo FOREIGN KEY (proyecto_id, equipo_id)
        REFERENCES dbo.Proyecto (proyecto_id, equipo_id),
    CONSTRAINT FK_Evaluacion_EquipoCurso FOREIGN KEY (equipo_id, curso_id)
        REFERENCES dbo.Equipo (equipo_id, curso_id),
    CONSTRAINT FK_Evaluacion_DocenteCurso FOREIGN KEY (curso_id, docente_id)
        REFERENCES dbo.Curso (curso_id, docente_id),
    CONSTRAINT CK_Evaluacion_nota CHECK (nota_grupal >= 0)
);
GO

CREATE TABLE dbo.EvaluacionIntegrante
(
    evaluacion_id        INT NOT NULL,
    proyecto_id          INT NOT NULL,
    equipo_id            INT NOT NULL,
    membresia_id         INT NOT NULL,
    porcentaje_contribucion DECIMAL(5,2) NULL,
    nota_individual      DECIMAL(5,2) NULL,
    observacion          NVARCHAR(MAX) NULL,
    CONSTRAINT PK_EvaluacionIntegrante PRIMARY KEY CLUSTERED (evaluacion_id, membresia_id),
    CONSTRAINT FK_EvalIntegrante_Evaluacion FOREIGN KEY (evaluacion_id, proyecto_id, equipo_id)
        REFERENCES dbo.Evaluacion (evaluacion_id, proyecto_id, equipo_id),
    CONSTRAINT FK_EvalIntegrante_Membresia FOREIGN KEY (membresia_id, equipo_id)
        REFERENCES dbo.MembresiaEquipo (membresia_id, equipo_id),
    CONSTRAINT CK_EvalIntegrante_porcentaje CHECK (porcentaje_contribucion IS NULL OR (porcentaje_contribucion >= 0 AND porcentaje_contribucion <= 100)),
    CONSTRAINT CK_EvalIntegrante_nota CHECK (nota_individual IS NULL OR nota_individual >= 0)
);
GO


CREATE TABLE dbo.Comentario
(
    comentario_id INT IDENTITY(1,1) NOT NULL,
    tarea_id      INT NOT NULL,
    usuario_id    INT NOT NULL,
    contenido     NVARCHAR(MAX) NOT NULL,
    fecha_creacion DATETIME2(0) NOT NULL CONSTRAINT DF_Comentario_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Comentario PRIMARY KEY CLUSTERED (comentario_id),
    CONSTRAINT FK_Comentario_Tarea FOREIGN KEY (tarea_id)
        REFERENCES dbo.Tarea (tarea_id),
    CONSTRAINT FK_Comentario_Usuario FOREIGN KEY (usuario_id)
        REFERENCES dbo.Usuario (usuario_id)
);
GO

CREATE TABLE dbo.Mencion
(
    mencion_id INT IDENTITY(1,1) NOT NULL,
    comentario_id INT NOT NULL,
    usuario_mencionado INT NOT NULL,
    CONSTRAINT PK_Mencion PRIMARY KEY CLUSTERED (mencion_id),
    CONSTRAINT UQ_Mencion_Comentario_Usuario UNIQUE NONCLUSTERED (comentario_id, usuario_mencionado),
    CONSTRAINT FK_Mencion_Comentario FOREIGN KEY (comentario_id)
        REFERENCES dbo.Comentario (comentario_id),
    CONSTRAINT FK_Mencion_Usuario FOREIGN KEY (usuario_mencionado)
        REFERENCES dbo.Usuario (usuario_id)
);
GO

CREATE TABLE dbo.Adjunto
(
    adjunto_id    INT IDENTITY(1,1) NOT NULL,
    tarea_id      INT NULL,
    comentario_id INT NULL,
    usuario_id    INT NOT NULL,
    nombre_archivo NVARCHAR(255) NOT NULL,
    ruta_archivo   VARCHAR(500) NOT NULL,
    tamanio_bytes  BIGINT NULL,
    fecha_subida   DATETIME2(0) NOT NULL CONSTRAINT DF_Adjunto_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Adjunto PRIMARY KEY CLUSTERED (adjunto_id),
    CONSTRAINT FK_Adjunto_Tarea FOREIGN KEY (tarea_id)
        REFERENCES dbo.Tarea (tarea_id),
    CONSTRAINT FK_Adjunto_Comentario FOREIGN KEY (comentario_id)
        REFERENCES dbo.Comentario (comentario_id),
    CONSTRAINT FK_Adjunto_Usuario FOREIGN KEY (usuario_id)
        REFERENCES dbo.Usuario (usuario_id),
    CONSTRAINT CK_Adjunto_Origen CHECK
        ((tarea_id IS NOT NULL AND comentario_id IS NULL)
         OR (tarea_id IS NULL AND comentario_id IS NOT NULL)),
    CONSTRAINT CK_Adjunto_tamanio CHECK (tamanio_bytes IS NULL OR tamanio_bytes >= 0)
);
GO

CREATE TABLE dbo.Notificacion
(
    notificacion_id INT IDENTITY(1,1) NOT NULL,
    usuario_id      INT NOT NULL,
    titulo          NVARCHAR(150) NOT NULL,
    mensaje         NVARCHAR(500) NOT NULL,
    tipo            NVARCHAR(40) NULL,
    leida           BIT NOT NULL CONSTRAINT DF_Notificacion_leida DEFAULT (0),
    fecha_creacion  DATETIME2(0) NOT NULL CONSTRAINT DF_Notificacion_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Notificacion PRIMARY KEY CLUSTERED (notificacion_id),
    CONSTRAINT FK_Notificacion_Usuario FOREIGN KEY (usuario_id)
        REFERENCES dbo.Usuario (usuario_id)
);
GO

CREATE NONCLUSTERED INDEX IX_Curso_Docente
ON dbo.Curso (docente_id)
INCLUDE (nombre, seccion, activo);
GO

CREATE NONCLUSTERED INDEX IX_Tarea_Etapa_Estado_Fecha
ON dbo.Tarea (etapa_id, estado, fecha_limite)
INCLUDE (proyecto_id, titulo, prioridad);
GO

CREATE NONCLUSTERED INDEX IX_Tarea_Proyecto_Estado
ON dbo.Tarea (proyecto_id, estado)
INCLUDE (etapa_id, fecha_limite, titulo);
GO

CREATE NONCLUSTERED INDEX IX_ResponsableTarea_Membresia
ON dbo.ResponsableTarea (membresia_id)
INCLUDE (tarea_id, proyecto_id, porcentaje_responsabilidad);
GO

CREATE NONCLUSTERED INDEX IX_Entrega_Proyecto_Fecha
ON dbo.EntregaFinal (proyecto_id, fecha_entrega DESC)
INCLUDE (estado, nombre_archivo, fecha_limite, bloqueada);
GO

CREATE NONCLUSTERED INDEX IX_Notificacion_Usuario_Lectura_Fecha
ON dbo.Notificacion (usuario_id, leida, fecha_creacion DESC)
INCLUDE (titulo, tipo);
GO

CREATE NONCLUSTERED INDEX IX_Comentario_Tarea_Fecha
ON dbo.Comentario (tarea_id, fecha_creacion)
INCLUDE (usuario_id);
GO


CREATE OR ALTER VIEW dbo.vw_ProgresoProyecto
AS
SELECT
    p.proyecto_id,
    p.nombre AS nombre_proyecto,
    COUNT(t.tarea_id) AS tareas_totales,
    SUM(CASE WHEN t.estado = N'Finalizado' THEN 1 ELSE 0 END) AS tareas_finalizadas,
    CAST(
        CASE WHEN COUNT(t.tarea_id) = 0 THEN 0
             ELSE 100.0 * SUM(CASE WHEN t.estado = N'Finalizado' THEN 1 ELSE 0 END)
                  / COUNT(t.tarea_id)
        END AS DECIMAL(5,2)
    ) AS porcentaje_avance
FROM dbo.Proyecto AS p
LEFT JOIN dbo.Etapa AS e ON e.proyecto_id = p.proyecto_id
LEFT JOIN dbo.Tarea AS t ON t.etapa_id = e.etapa_id AND t.proyecto_id = p.proyecto_id
GROUP BY p.proyecto_id, p.nombre;
GO

CREATE OR ALTER VIEW dbo.vw_EntregasPendientesDocente
AS
SELECT
    c.docente_id,
    c.curso_id,
    c.nombre AS nombre_curso,
    p.proyecto_id,
    p.nombre AS nombre_proyecto,
    eq.equipo_id,
    eq.nombre AS nombre_equipo,
    ef.entrega_id,
    ef.nombre_archivo,
    ef.fecha_entrega,
    ef.fecha_limite,
    ef.estado
FROM dbo.EntregaFinal AS ef
INNER JOIN dbo.Proyecto AS p ON p.proyecto_id = ef.proyecto_id AND p.equipo_id = ef.equipo_id
INNER JOIN dbo.Equipo AS eq ON eq.equipo_id = p.equipo_id
INNER JOIN dbo.Curso AS c ON c.curso_id = eq.curso_id
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Evaluacion AS ev
    WHERE ev.entrega_id = ef.entrega_id
);
GO

CREATE OR ALTER PROCEDURE dbo.sp_ObtenerProgresoProyecto
    @ProyectoID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Proyecto WHERE proyecto_id = @ProyectoID)
    BEGIN
        THROW 51010, 'El proyecto indicado no existe.', 1;
    END;

    SELECT
        proyecto_id,
        nombre_proyecto,
        tareas_totales,
        tareas_finalizadas,
        porcentaje_avance
    FROM dbo.vw_ProgresoProyecto
    WHERE proyecto_id = @ProyectoID;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_RegistrarEntrega
    @ProyectoID INT,
    @UsuarioID INT,
    @MembresiaID INT,
    @NombreArchivo NVARCHAR(255),
    @RutaArchivo VARCHAR(500),
    @TipoArchivo VARCHAR(10),
    @FechaLimite DATETIME2(0),
    @TamanioBytes BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @EquipoID INT;
    DECLARE @FechaEntrega DATETIME2(0) = SYSDATETIME();
    DECLARE @EntregaID INT;

    IF UPPER(@TipoArchivo) NOT IN ('PDF', 'DOCX')
    BEGIN
        THROW 51011, 'El archivo debe ser PDF o DOCX.', 1;
    END;

    IF @TamanioBytes IS NOT NULL AND @TamanioBytes < 0
    BEGIN
        THROW 51012, 'El tamanio del archivo no puede ser negativo.', 1;
    END;

    SELECT @EquipoID = p.equipo_id
    FROM dbo.Proyecto AS p
    WHERE p.proyecto_id = @ProyectoID;

    IF @EquipoID IS NULL
    BEGIN
        THROW 51013, 'El proyecto indicado no existe.', 1;
    END;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.MembresiaEquipo AS m
        WHERE m.membresia_id = @MembresiaID
          AND m.equipo_id = @EquipoID
          AND m.estudiante_id = @UsuarioID
          AND m.activo = 1
    )
    BEGIN
        THROW 51014, 'El usuario no corresponde a una membresia activa del equipo del proyecto.', 1;
    END;

    INSERT INTO dbo.EntregaFinal
    (
        proyecto_id, equipo_id, membresia_id, nombre_archivo,
        ruta_archivo, tipo_archivo, tamanio_bytes,
        fecha_entrega, fecha_limite, estado, bloqueada
    )
    VALUES
    (
        @ProyectoID, @EquipoID, @MembresiaID, @NombreArchivo,
        @RutaArchivo, UPPER(@TipoArchivo), @TamanioBytes,
        @FechaEntrega, @FechaLimite, N'Presentado', 0
    );

    SET @EntregaID = CONVERT(INT, SCOPE_IDENTITY());

    SELECT entrega_id, proyecto_id, equipo_id, fecha_entrega,
           fecha_limite, estado, bloqueada
    FROM dbo.EntregaFinal
    WHERE entrega_id = @EntregaID;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_Entrega_MarcarFueraDePlazo
ON dbo.EntregaFinal
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE ef
       SET ef.estado = N'Fuera de plazo',
           ef.bloqueada = 1
    FROM dbo.EntregaFinal AS ef
    INNER JOIN inserted AS i ON i.entrega_id = ef.entrega_id
    WHERE i.fecha_entrega > i.fecha_limite
      AND (ef.estado <> N'Fuera de plazo' OR ef.bloqueada = 0);
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_Entrega_BloquearArchivoVencido
ON dbo.EntregaFinal
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        INNER JOIN deleted AS d ON d.entrega_id = i.entrega_id
        WHERE
            (d.bloqueada = 1 OR SYSDATETIME() > d.fecha_limite)
            AND
            (
                ISNULL(i.nombre_archivo, N'') <> ISNULL(d.nombre_archivo, N'')
                OR ISNULL(i.ruta_archivo, '') <> ISNULL(d.ruta_archivo, '')
                OR ISNULL(i.tipo_archivo, '') <> ISNULL(d.tipo_archivo, '')
                OR ISNULL(i.tamanio_bytes, -1) <> ISNULL(d.tamanio_bytes, -1)
                OR i.fecha_entrega <> d.fecha_entrega
                OR i.fecha_limite <> d.fecha_limite
                OR i.bloqueada < d.bloqueada
            )
    )
    BEGIN
        THROW 51020, 'No se puede modificar el archivo ni reabrir una entrega vencida.', 1;
    END;
END;
GO


IF DATABASE_PRINCIPAL_ID(N'rol_estudiante_app') IS NULL
    EXEC (N'CREATE ROLE rol_estudiante_app');
GO

IF DATABASE_PRINCIPAL_ID(N'rol_docente_app') IS NULL
    EXEC (N'CREATE ROLE rol_docente_app');
GO

/* Permisos minimos sobre vistas y procedimientos definidos en este script.
   Los permisos DML de las demas operaciones se otorgaran cuando se definan
   los procedimientos de escritura correspondientes para la aplicacion. */
GRANT SELECT ON OBJECT::dbo.vw_ProgresoProyecto TO rol_estudiante_app;
GRANT EXECUTE ON OBJECT::dbo.sp_ObtenerProgresoProyecto TO rol_estudiante_app;
GRANT EXECUTE ON OBJECT::dbo.sp_RegistrarEntrega TO rol_estudiante_app;
GO

GRANT SELECT ON OBJECT::dbo.vw_ProgresoProyecto TO rol_docente_app;
GRANT SELECT ON OBJECT::dbo.vw_EntregasPendientesDocente TO rol_docente_app;
GRANT EXECUTE ON OBJECT::dbo.sp_ObtenerProgresoProyecto TO rol_docente_app;
GO

/* PLANTILLA (NO EJECUTAR SIN DEFINIR LOGINS Y CONTRASENAS SEGURAS):

CREATE LOGIN login_estudiante_app WITH PASSWORD = 'REEMPLAZAR_POR_SECRETO_SEGURO';
CREATE USER usuario_estudiante_app FOR LOGIN login_estudiante_app;
ALTER ROLE rol_estudiante_app ADD MEMBER usuario_estudiante_app;

CREATE LOGIN login_docente_app WITH PASSWORD = 'REEMPLAZAR_POR_SECRETO_SEGURO';
CREATE USER usuario_docente_app FOR LOGIN login_docente_app;
ALTER ROLE rol_docente_app ADD MEMBER usuario_docente_app;

*/


-- Verificar tablas creadas:
SELECT s.name AS esquema, t.name AS tabla
FROM sys.tables AS t
INNER JOIN sys.schemas AS s ON s.schema_id = t.schema_id
ORDER BY t.name;
GO

-- Verificar indices:
SELECT
    OBJECT_SCHEMA_NAME(i.object_id) AS esquema,
    OBJECT_NAME(i.object_id) AS tabla,
    i.name AS indice,
    i.type_desc AS tipo_indice,
    i.is_unique AS es_unico
FROM sys.indexes AS i
WHERE i.object_id > 0
  AND i.name IS NOT NULL
ORDER BY tabla, indice;
GO

-- Consultar objetos programables:
SELECT name, type_desc
FROM sys.objects
WHERE type IN ('P', 'V', 'TR')
ORDER BY type_desc, name;
GO

/* PRUEBA DE CONSULTA KANBAN (reemplazar @EtapaID con un valor existente):

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
DECLARE @EtapaID INT = 1;
SELECT tarea_id, titulo, estado, prioridad, fecha_limite
FROM dbo.Tarea
WHERE etapa_id = @EtapaID
  AND estado = N'En proceso'
ORDER BY fecha_limite;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

Para una comparacion antes/despues:
1. Cargar un volumen representativo de datos de prueba.
2. Medir la consulta antes de crear IX_Tarea_Etapa_Estado_Fecha.
3. Crear el indice.
4. Ejecutar exactamente la misma consulta y comparar STATISTICS IO/TIME
   y el plan de ejecucion real (Ctrl+M en SSMS).
No reportar mejoras sin haber realizado y guardado las mediciones.
*/

/* PRUEBA DE OBJETOS (requiere registros previamente insertados):

EXEC dbo.sp_ObtenerProgresoProyecto @ProyectoID = 1;
SELECT * FROM dbo.vw_ProgresoProyecto;
SELECT * FROM dbo.vw_EntregasPendientesDocente WHERE docente_id = 1;

*/


/* RESPALDO COMPLETO (por ejemplo, semanal):
BACKUP DATABASE GestorInvestigacionDB
TO DISK = 'C:\SQLBackups\GestorInvestigacionDB_Full.bak'
WITH INIT, CHECKSUM, COMPRESSION, STATS = 10;
GO
*/

/* RESPALDO DIFERENCIAL (por ejemplo, diario):
BACKUP DATABASE GestorInvestigacionDB
TO DISK = 'C:\SQLBackups\GestorInvestigacionDB_Diff.bak'
WITH DIFFERENTIAL, INIT, CHECKSUM, COMPRESSION, STATS = 10;
GO
*/

/* RESPALDO DEL LOG (por ejemplo, cada 15 minutos; requiere recovery FULL
   y una cadena de respaldos de log correctamente administrada):
ALTER DATABASE GestorInvestigacionDB SET RECOVERY FULL;
BACKUP LOG GestorInvestigacionDB
TO DISK = 'C:\SQLBackups\GestorInvestigacionDB_Log.trn'
WITH INIT, CHECKSUM, COMPRESSION, STATS = 10;
GO
*/

/* RESTAURACION DE RESPALDO COMPLETO (ejemplo; verificar antes la ruta):
USE master;
ALTER DATABASE GestorInvestigacionDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
RESTORE DATABASE GestorInvestigacionDB
FROM DISK = 'C:\SQLBackups\GestorInvestigacionDB_Full.bak'
WITH REPLACE, CHECKSUM, RECOVERY, STATS = 10;
ALTER DATABASE GestorInvestigacionDB SET MULTI_USER;
GO
*/

/* FIN DEL SCRIPT */
PRINT 'Estructura de GestorInvestigacionDB creada. Revise las consultas de verificacion.';
GO
