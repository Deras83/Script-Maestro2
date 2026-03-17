-- Table PropietarioPropiedad
CREATE TABLE PropietarioPropiedad (
    PropietarioId NUMBER(10) NOT NULL,
    PropiedadId NUMBER(10) NOT NULL,
    FechaInicio DATE,
    FechaFin DATE,
    PorcentajePropiedad NUMBER(5,2),
    PRIMARY KEY (PropietarioId, PropiedadId),
    CONSTRAINT FK_PropProp_Propietario FOREIGN KEY (PropietarioId)
        REFERENCES Propietario(IdPropietario),
    CONSTRAINT FK_PropProp_Propiedad FOREIGN KEY (PropiedadId)
        REFERENCES Propiedad(IdPropiedad) ON DELETE CASCADE
);