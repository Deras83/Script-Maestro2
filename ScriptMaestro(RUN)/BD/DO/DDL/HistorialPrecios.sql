-- Table HistorialPrecios
CREATE TABLE HistorialPrecios (
    IdPrecioPropiedad NUMBER(10) PRIMARY KEY,
    TipoPrecio VARCHAR2(1),
    Precio NUMBER(15,2),
    FechaInicio DATE,
    FechaFin DATE,
    PropiedadId NUMBER(10) NOT NULL,
    Motivo CLOB,
    Moneda VARCHAR2(45),
    CONSTRAINT FK_HistorialPrecios_Propiedad FOREIGN KEY (PropiedadId)
        REFERENCES Propiedad(IdPropiedad) ON DELETE CASCADE
);