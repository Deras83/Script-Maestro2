CREATE TABLE ReporteOcupacion (
    IdReporteOcupacion NUMBER(10) PRIMARY KEY,
    FechaGeneracion DATE,
    FechaCorte DATE,
    TotalPropiedades NUMBER(10),
    PropiedadesOcupadas NUMBER(10),
    PropiedadesDisponibles NUMBER(10),
    PropiedadesMantenimiento NUMBER(10),
    TasaOcupacion NUMBER(5,2),
    PropiedadesVenta NUMBER(10),
    PropiedadesAlquiler NUMBER(10),
    IngresosPotencialesMes NUMBER(18,2),
    IngresosRealesMes VARCHAR2(45),
    ContratosPorVencer30Dias NUMBER(10),
    MetricasAdicionales CLOB,
    RutaArchivo VARCHAR2(450),
    Estado VARCHAR2(1),
    UsuarioGeneracion NUMBER(10) NOT NULL,
    CONSTRAINT FK_ReporteOcup_Usuario FOREIGN KEY (UsuarioGeneracion)
        REFERENCES UsuarioSistema(IdUsuarioSistema)
);
