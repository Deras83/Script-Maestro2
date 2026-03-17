CREATE TABLE ReporteFinanciero (
    IdReporteFinanciero NUMBER(10) PRIMARY KEY,
    FechaGeneracion DATE NOT NULL,
    PeriodoInicio DATE NOT NULL,
    PeriodoFin DATE NOT NULL,
    TipoReporte VARCHAR2(2) NOT NULL,
    TotalIngresos NUMBER(18,2),
    TotalEgresos NUMBER(18,2),
    RentasCobradas NUMBER(18,2),
    RentasPendientes NUMBER(18,2),
    ComisionesGeneradas NUMBER(18,2),
    GastosMantenimiento NUMBER(18,2),
    DepositosGarantia NUMBER(18,2),
    MetricaEficienciaCobranza NUMBER(5,2),
    PropiedadesActivas NUMBER(10),
    ContratosActivos NUMBER(10),
    DatosDetallados CLOB,
    RutaArchivo VARCHAR2(500),
    Estado VARCHAR2(1),
    UsuarioGeneracion NUMBER(10) NOT NULL,
    CONSTRAINT FK_ReporteFin_Usuario FOREIGN KEY (UsuarioGeneracion)
        REFERENCES UsuarioSistema(IdUsuarioSistema)
);