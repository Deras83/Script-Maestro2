-- Table Propiedad
CREATE TABLE Propiedad (
    IdPropiedad NUMBER(10) PRIMARY KEY,
    AreaConstruida VARCHAR2(45),
    AreaTerreno VARCHAR2(45),
    Descripcion CLOB,
    Observaciones CLOB,
    FechaConstruccion DATE,
    FechaRegistro DATE,
    TipoPropiedadId NUMBER(10) NOT NULL,
    DireccionExacta VARCHAR2(400),
    DireccionGPS VARCHAR2(100),
    CONSTRAINT FK_Propiedad_TipoPropiedad FOREIGN KEY (TipoPropiedadId)
        REFERENCES TipoPropiedad(IdTipoPropiedad)
);