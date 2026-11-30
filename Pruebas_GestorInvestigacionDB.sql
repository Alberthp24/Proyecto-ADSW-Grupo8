
USE GestorInvestigacionDB;
GO

SET NOCOUNT ON;

DECLARE
    @DocenteID INT,
    @Estudiante1ID INT,
    @Estudiante2ID INT,
    @CursoID INT,
    @Inscripcion1ID INT,
    @Inscripcion2ID INT,
    @EquipoAID INT,
    @EquipoBID INT,
    @MembresiaAID INT,
    @MembresiaBID INT,
    @ProyectoAID INT,
    @ProyectoBID INT,
    @EtapaAID INT,
    @Tarea1ID INT,
    @Tarea2ID INT,
    @EntregaID INT,
    @EvaluacionID INT;

IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE correo = N'docente.demo@universidad.edu.pe')
    INSERT dbo.Usuario(nombres, apellidos, correo, password_hash, rol)
    VALUES (N'Ana', N'Torres', N'docente.demo@universidad.edu.pe', N'HASH_DEMO_NO_USAR_EN_PRODUCCION', N'Docente');

IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE correo = N'luis.demo@universidad.edu.pe')
    INSERT dbo.Usuario(nombres, apellidos, correo, password_hash, rol)
    VALUES (N'Luis', N'Perez', N'luis.demo@universidad.edu.pe', N'HASH_DEMO_NO_USAR_EN_PRODUCCION', N'Estudiante');

IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE correo = N'ana.estudiante.demo@universidad.edu.pe')
    INSERT dbo.Usuario(nombres, apellidos, correo, password_hash, rol)
    VALUES (N'Ana', N'Ramirez', N'ana.estudiante.demo@universidad.edu.pe', N'HASH_DEMO_NO_USAR_EN_PRODUCCION', N'Estudiante');

SELECT @DocenteID = docente_id
FROM dbo.Docente d JOIN dbo.Usuario u ON u.usuario_id = d.docente_id
WHERE u.correo = N'docente.demo@universidad.edu.pe';

IF @DocenteID IS NULL
BEGIN
    SELECT @DocenteID = usuario_id FROM dbo.Usuario WHERE correo = N'docente.demo@universidad.edu.pe';
    INSERT dbo.Docente(docente_id) VALUES (@DocenteID);
END;

SELECT @Estudiante1ID = estudiante_id
FROM dbo.Estudiante e JOIN dbo.Usuario u ON u.usuario_id = e.estudiante_id
WHERE u.correo = N'luis.demo@universidad.edu.pe';

IF @Estudiante1ID IS NULL
BEGIN
    SELECT @Estudiante1ID = usuario_id FROM dbo.Usuario WHERE correo = N'luis.demo@universidad.edu.pe';
    INSERT dbo.Estudiante(estudiante_id) VALUES (@Estudiante1ID);
END;

SELECT @Estudiante2ID = estudiante_id
FROM dbo.Estudiante e JOIN dbo.Usuario u ON u.usuario_id = e.estudiante_id
WHERE u.correo = N'ana.estudiante.demo@universidad.edu.pe';

IF @Estudiante2ID IS NULL
BEGIN
    SELECT @Estudiante2ID = usuario_id FROM dbo.Usuario WHERE correo = N'ana.estudiante.demo@universidad.edu.pe';
    INSERT dbo.Estudiante(estudiante_id) VALUES (@Estudiante2ID);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Curso WHERE codigo_acceso = 'DEMO-INV-2026')
    INSERT dbo.Curso(docente_id, nombre, seccion, descripcion, periodo_academico, codigo_acceso, fecha_inicio, fecha_fin)
    VALUES (@DocenteID, N'Metodologia de la Investigacion', N'A', N'Curso demostrativo', N'2026-II', 'DEMO-INV-2026', '2026-08-01', '2026-12-20');

SELECT @CursoID = curso_id FROM dbo.Curso WHERE codigo_acceso = 'DEMO-INV-2026';

IF NOT EXISTS (SELECT 1 FROM dbo.InscripcionCurso WHERE curso_id = @CursoID AND estudiante_id = @Estudiante1ID)
    INSERT dbo.InscripcionCurso(curso_id, estudiante_id) VALUES (@CursoID, @Estudiante1ID);
IF NOT EXISTS (SELECT 1 FROM dbo.InscripcionCurso WHERE curso_id = @CursoID AND estudiante_id = @Estudiante2ID)
    INSERT dbo.InscripcionCurso(curso_id, estudiante_id) VALUES (@CursoID, @Estudiante2ID);

SELECT @Inscripcion1ID = inscripcion_id FROM dbo.InscripcionCurso WHERE curso_id = @CursoID AND estudiante_id = @Estudiante1ID;
SELECT @Inscripcion2ID = inscripcion_id FROM dbo.InscripcionCurso WHERE curso_id = @CursoID AND estudiante_id = @Estudiante2ID;

IF NOT EXISTS (SELECT 1 FROM dbo.Equipo WHERE curso_id = @CursoID AND nombre = N'Equipo Alfa')
    INSERT dbo.Equipo(curso_id, nombre) VALUES (@CursoID, N'Equipo Alfa');
IF NOT EXISTS (SELECT 1 FROM dbo.Equipo WHERE curso_id = @CursoID AND nombre = N'Equipo Beta')
    INSERT dbo.Equipo(curso_id, nombre) VALUES (@CursoID, N'Equipo Beta');

SELECT @EquipoAID = equipo_id FROM dbo.Equipo WHERE curso_id = @CursoID AND nombre = N'Equipo Alfa';
SELECT @EquipoBID = equipo_id FROM dbo.Equipo WHERE curso_id = @CursoID AND nombre = N'Equipo Beta';

IF NOT EXISTS (SELECT 1 FROM dbo.MembresiaEquipo WHERE curso_id = @CursoID AND estudiante_id = @Estudiante1ID AND activo = 1)
    INSERT dbo.MembresiaEquipo(equipo_id, curso_id, estudiante_id, rol_equipo)
    VALUES (@EquipoAID, @CursoID, @Estudiante1ID, N'Lider');
IF NOT EXISTS (SELECT 1 FROM dbo.MembresiaEquipo WHERE curso_id = @CursoID AND estudiante_id = @Estudiante2ID AND activo = 1)
    INSERT dbo.MembresiaEquipo(equipo_id, curso_id, estudiante_id, rol_equipo)
    VALUES (@EquipoBID, @CursoID, @Estudiante2ID, N'Integrante');

SELECT @MembresiaAID = membresia_id FROM dbo.MembresiaEquipo WHERE equipo_id = @EquipoAID AND estudiante_id = @Estudiante1ID AND activo = 1;
SELECT @MembresiaBID = membresia_id FROM dbo.MembresiaEquipo WHERE equipo_id = @EquipoBID AND estudiante_id = @Estudiante2ID AND activo = 1;

PRINT 'PRUEBA RD01: se espera un error de duplicidad para la segunda membresia activa.';
BEGIN TRY
    INSERT dbo.MembresiaEquipo(equipo_id, curso_id, estudiante_id, rol_equipo)
    VALUES (@EquipoBID, @CursoID, @Estudiante1ID, N'Integrante');
    PRINT 'ADVERTENCIA: la prueba RD01 no produjo el rechazo esperado.';
END TRY
BEGIN CATCH
    PRINT 'RD01 CORRECTO: SQL Server impidio que el estudiante pertenezca a dos equipos activos del mismo curso.';
    PRINT ERROR_MESSAGE();
END CATCH;

IF NOT EXISTS (SELECT 1 FROM dbo.Proyecto WHERE equipo_id = @EquipoAID)
    INSERT dbo.Proyecto(equipo_id, nombre, descripcion, objetivo_general, fecha_inicio, fecha_fin)
    VALUES (@EquipoAID, N'Plataforma de seguimiento de investigacion', N'Proyecto demostrativo', N'Organizar el trabajo de investigacion', '2026-08-10', '2026-12-10');
IF NOT EXISTS (SELECT 1 FROM dbo.Proyecto WHERE equipo_id = @EquipoBID)
    INSERT dbo.Proyecto(equipo_id, nombre, descripcion, fecha_inicio, fecha_fin)
    VALUES (@EquipoBID, N'Proyecto del Equipo Beta', N'Proyecto demostrativo secundario', '2026-08-10', '2026-12-10');

SELECT @ProyectoAID = proyecto_id FROM dbo.Proyecto WHERE equipo_id = @EquipoAID;
SELECT @ProyectoBID = proyecto_id FROM dbo.Proyecto WHERE equipo_id = @EquipoBID;

IF NOT EXISTS (SELECT 1 FROM dbo.Etapa WHERE proyecto_id = @ProyectoAID AND numero_orden = 1)
    INSERT dbo.Etapa(proyecto_id, nombre, descripcion, numero_orden, fecha_inicio, fecha_limite)
    VALUES (@ProyectoAID, N'Planificacion', N'Etapa inicial', 1, '2026-08-10', '2026-09-10');
SELECT @EtapaAID = etapa_id FROM dbo.Etapa WHERE proyecto_id = @ProyectoAID AND numero_orden = 1;

IF NOT EXISTS (SELECT 1 FROM dbo.Tarea WHERE etapa_id = @EtapaAID AND titulo = N'Definir objetivos')
    INSERT dbo.Tarea(etapa_id, proyecto_id, creada_por, titulo, descripcion, estado, prioridad, fecha_limite)
    VALUES (@EtapaAID, @ProyectoAID, @Estudiante1ID, N'Definir objetivos', N'Registrar objetivos del proyecto', N'Finalizado', N'Alta', DATEADD(DAY, 3, SYSDATETIME()));

IF NOT EXISTS (SELECT 1 FROM dbo.Tarea WHERE etapa_id = @EtapaAID AND titulo = N'Revisar antecedentes')
    INSERT dbo.Tarea(etapa_id, proyecto_id, creada_por, titulo, descripcion, estado, prioridad, fecha_limite)
    VALUES (@EtapaAID, @ProyectoAID, @Estudiante1ID, N'Revisar antecedentes', N'Revisar bibliografia', N'En proceso', N'Media', DATEADD(DAY, 7, SYSDATETIME()));

SELECT @Tarea1ID = tarea_id FROM dbo.Tarea WHERE etapa_id = @EtapaAID AND titulo = N'Definir objetivos';
SELECT @Tarea2ID = tarea_id FROM dbo.Tarea WHERE etapa_id = @EtapaAID AND titulo = N'Revisar antecedentes';

IF NOT EXISTS (SELECT 1 FROM dbo.ResponsableTarea WHERE tarea_id = @Tarea1ID AND membresia_id = @MembresiaAID)
    INSERT dbo.ResponsableTarea(tarea_id, proyecto_id, equipo_id, membresia_id, porcentaje_responsabilidad)
    VALUES (@Tarea1ID, @ProyectoAID, @EquipoAID, @MembresiaAID, 100.00);

PRINT 'PRUEBA DE RESPONSABLE: se espera rechazo para una membresia de otro equipo.';
BEGIN TRY
    INSERT dbo.ResponsableTarea(tarea_id, proyecto_id, equipo_id, membresia_id, porcentaje_responsabilidad)
    VALUES (@Tarea2ID, @ProyectoAID, @EquipoAID, @MembresiaBID, 50.00);
    PRINT 'ADVERTENCIA: la prueba de equipo no produjo el rechazo esperado.';
END TRY
BEGIN CATCH
    PRINT 'INTEGRIDAD CORRECTA: SQL Server impidio asignar un integrante de otro equipo.';
    PRINT ERROR_MESSAGE();
END CATCH;

IF NOT EXISTS (SELECT 1 FROM dbo.ResponsableTarea WHERE tarea_id = @Tarea2ID AND membresia_id = @MembresiaAID)
    INSERT dbo.ResponsableTarea(tarea_id, proyecto_id, equipo_id, membresia_id, porcentaje_responsabilidad)
    VALUES (@Tarea2ID, @ProyectoAID, @EquipoAID, @MembresiaAID, 100.00);

PRINT 'PRUEBA DEL PROCEDIMIENTO DE PROGRESO: se espera 50.00 por ciento.';
EXEC dbo.sp_ObtenerProgresoProyecto @ProyectoID = @ProyectoAID;

PRINT 'PRUEBA DE ENTREGA TARDIA: se espera Fuera de plazo y bloqueada=1.';
EXEC dbo.sp_RegistrarEntrega
    @ProyectoID = @ProyectoAID,
    @UsuarioID = @Estudiante1ID,
    @MembresiaID = @MembresiaAID,
    @NombreArchivo = N'informe_demo.pdf',
    @RutaArchivo = 'C:\ArchivosDemo\informe_demo.pdf',
    @TipoArchivo = 'PDF',
    @FechaLimite = DATEADD(DAY, -1, SYSDATETIME()),
    @TamanioBytes = 120000;

SELECT TOP (1) @EntregaID = entrega_id
FROM dbo.EntregaFinal
WHERE proyecto_id = @ProyectoAID AND nombre_archivo = N'informe_demo.pdf'
ORDER BY entrega_id DESC;

SELECT entrega_id, estado, bloqueada, fecha_entrega, fecha_limite
FROM dbo.EntregaFinal
WHERE entrega_id = @EntregaID;

PRINT 'PRUEBA DE BLOQUEO: se espera que no permita cambiar el archivo vencido.';
BEGIN TRY
    UPDATE dbo.EntregaFinal
    SET nombre_archivo = N'informe_modificado.pdf',
        ruta_archivo = 'C:\ArchivosDemo\informe_modificado.pdf'
    WHERE entrega_id = @EntregaID;
    PRINT 'ADVERTENCIA: el trigger no produjo el rechazo esperado.';
END TRY
BEGIN CATCH
    PRINT 'BLOQUEO CORRECTO: SQL Server impidio modificar el archivo vencido.';
    PRINT ERROR_MESSAGE();
END CATCH;

IF NOT EXISTS (SELECT 1 FROM dbo.Evaluacion WHERE entrega_id = @EntregaID)
BEGIN
    INSERT dbo.Evaluacion
    (entrega_id, proyecto_id, equipo_id, curso_id, docente_id, nota_grupal, observacion_general)
    VALUES
    (@EntregaID, @ProyectoAID, @EquipoAID, @CursoID, @DocenteID, 17.00, N'Observacion general de demostracion.');
END;

SELECT @EvaluacionID = evaluacion_id FROM dbo.Evaluacion WHERE entrega_id = @EntregaID;

IF NOT EXISTS (SELECT 1 FROM dbo.EvaluacionIntegrante WHERE evaluacion_id = @EvaluacionID AND membresia_id = @MembresiaAID)
    INSERT dbo.EvaluacionIntegrante
    (evaluacion_id, proyecto_id, equipo_id, membresia_id, porcentaje_contribucion, nota_individual, observacion)
    VALUES
    (@EvaluacionID, @ProyectoAID, @EquipoAID, @MembresiaAID, 100.00, 17.00, N'Participacion registrada para demostracion.');

SELECT ev.evaluacion_id, ev.nota_grupal, ei.membresia_id,
       ei.porcentaje_contribucion, ei.nota_individual, ei.observacion
FROM dbo.Evaluacion ev
INNER JOIN dbo.EvaluacionIntegrante ei ON ei.evaluacion_id = ev.evaluacion_id
WHERE ev.evaluacion_id = @EvaluacionID;

PRINT 'VISTA DE PROGRESO:';
SELECT * FROM dbo.vw_ProgresoProyecto WHERE proyecto_id = @ProyectoAID;

PRINT 'VISTA DE ENTREGAS PENDIENTES DEL DOCENTE:';
SELECT * FROM dbo.vw_EntregasPendientesDocente WHERE docente_id = @DocenteID;

SELECT tarea_id, titulo, row_version
FROM dbo.Tarea
WHERE tarea_id IN (@Tarea1ID, @Tarea2ID);

PRINT 'Pruebas de demostracion finalizadas. Revise los mensajes y resultados anteriores.';
GO
