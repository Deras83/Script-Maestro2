-- Table Documentos
CREATE TABLE Documentos (
    IdDocumentosPropiedad NUMBER(10) PRIMARY KEY,
    TipoDocumento VARCHAR2(1),
    NombreDocumento CLOB,
    RutaArchivo VARCHAR2(445),
    FechaDocumento DATE,
    FechaVencimiento DATE,
    Observaciones CLOB,
    FechaSubida DATE,
    PropiedadId NUMBER(10) NOT NULL,
    CONSTRAINT FK_Documentos_Propiedad FOREIGN KEY (PropiedadId)
        REFERENCES Propiedad(IdPropiedad) ON DELETE CASCADE
);