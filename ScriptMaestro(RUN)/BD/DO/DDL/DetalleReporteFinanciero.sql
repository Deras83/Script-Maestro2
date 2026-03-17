CREATE TABLE DetalleReporteFinanciero (
    IdDetalleReporteFinanciero NUMBER(10) PRIMARY KEY,
    Categoria VARCHAR2(45),
    Monto NUMBER(18,2),
    Cantidad NUMBER(10),
    PorcentajeMovimiento NUMBER(5,2),
    TipoMovimiento VARCHAR2(1),
    FechaMovimiento DATE,
    ReporteFinancieroId NUMBER(10) NOT NULL,
    ContratoId NUMBER(10) NOT NULL,
    PropiedadId NUMBER(10) NOT NULL,
    CONSTRAINT FK_DetalleFin_Reporte FOREIGN KEY (ReporteFinancieroId)
        REFERENCES ReporteFinanciero(IdReporteFinanciero) ON DELETE CASCADE,
    CONSTRAINT FK_DetalleFin_Contrato FOREIGN KEY (ContratoId)
        REFERENCES Contrato(IdContrato),
    CONSTRAINT FK_DetalleFin_Propiedad FOREIGN KEY (PropiedadId)
        REFERENCES Propiedad(IdPropiedad)
);