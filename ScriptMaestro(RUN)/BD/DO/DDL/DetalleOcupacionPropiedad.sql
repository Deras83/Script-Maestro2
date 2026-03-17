CREATE TABLE DetalleOcupacionPropiedad (
    IdDetalleOcupacionPropiedad NUMBER(10) PRIMARY KEY,
    EstadoOcupacion VARCHAR2(1),
    TipoUso VARCHAR2(1),
    FechaInicioOcupacion DATE,
    FechaFinOcupacion DATE,
    RentaActual NUMBER(15,2),
    IngresosGeneradosMes NUMBER(15,2),
    Comentarios CLOB,
    ReporteOcupacionId NUMBER(10) NOT NULL,
    ContratoId NUMBER(10) NOT NULL,
    InquilinoId NUMBER(10) NOT NULL,
    PropietarioId NUMBER(10) NOT NULL,
    CONSTRAINT FK_DetalleOcup_Reporte FOREIGN KEY (ReporteOcupacionId)
        REFERENCES ReporteOcupacion(IdReporteOcupacion) ON DELETE CASCADE,
    CONSTRAINT FK_DetalleOcup_Contrato FOREIGN KEY (ContratoId)
        REFERENCES Contrato(IdContrato),
    CONSTRAINT FK_DetalleOcup_Inquilino FOREIGN KEY (InquilinoId)
        REFERENCES Inquilino(IdInquilino),
    CONSTRAINT FK_DetalleOcup_Propietario FOREIGN KEY (PropietarioId)
        REFERENCES Propietario(IdPropietario)
);