-- Table ImagenPropiedad
CREATE TABLE ImagenPropiedad (
    IdImagenPropiedad NUMBER(10) PRIMARY KEY,
    NombreArchivo VARCHAR2(45),
    Ruta VARCHAR2(400),
    FechaSubida DATE,
    PropiedadId NUMBER(10) NOT NULL,
    CONSTRAINT FK_ImagenPropiedad_Propiedad FOREIGN KEY (PropiedadId)
        REFERENCES Propiedad(IdPropiedad) ON DELETE CASCADE
);