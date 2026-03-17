CREATE TABLE SolicitudMantenimiento (
    IdSolicitudMantenimiento NUMBER(10) PRIMARY KEY,
    Titulo VARCHAR2(45),
    Descripcion CLOB,
    FechaSolicitud DATE,
    FechaProgramada DATE,
    FechaInicio DATE,
    FechaFinalizacion DATE,
    CostoEstimado NUMBER(15,2),
    CostoReal NUMBER(15,2),
    ReporteFinal CLOB,
    Calificacion NUMBER(10),
    PropiedadId NUMBER(10) NOT NULL,
    TipoMantenimientoId NUMBER(10) NOT NULL,
    PrioridadMantenimientoId NUMBER(10) NOT NULL,
    ProveedorServicioId NUMBER(10) NOT NULL,
    CONSTRAINT FK_Solicitud_Propiedad FOREIGN KEY (PropiedadId)
        REFERENCES Propiedad(IdPropiedad),
    CONSTRAINT FK_Solicitud_TipoMantenimiento FOREIGN KEY (TipoMantenimientoId)
        REFERENCES TipoMantenimiento(IdTipoMantenimiento),
    CONSTRAINT FK_Solicitud_Prioridad FOREIGN KEY (PrioridadMantenimientoId)
        REFERENCES PrioridadMantenimiento(IdPrioridadMantenimiento),
    CONSTRAINT FK_Solicitud_Proveedor FOREIGN KEY (ProveedorServicioId)
        REFERENCES ProveedorServicio(IdProveedor)
);