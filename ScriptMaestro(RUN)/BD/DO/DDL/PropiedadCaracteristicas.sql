-- Table PropiedadCaracteristicas
CREATE TABLE PropiedadCaracteristicas (
    PropiedadId NUMBER(10) NOT NULL,
    CaracteristicasPropiedadId NUMBER(10) NOT NULL,
    PRIMARY KEY (PropiedadId, CaracteristicasPropiedadId),
    CONSTRAINT FK_PropCaract_Propiedad FOREIGN KEY (PropiedadId)
        REFERENCES Propiedad(IdPropiedad) ON DELETE CASCADE,
    CONSTRAINT FK_PropCaract_Caracteristicas FOREIGN KEY (CaracteristicasPropiedadId)
        REFERENCES CaracteristicasPropiedad(IdCaracteristicasPropiedad) ON DELETE CASCADE
);