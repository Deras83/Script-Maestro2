-- Table Avales
CREATE TABLE Avales (
    IdAvales NUMBER(10) PRIMARY KEY,
    PorcentajeResponsabilidad NUMBER(5,2),
    Observaciones CLOB,
    ContratoId NUMBER(10) NOT NULL,
    PersonaId NUMBER(10) NOT NULL,
    CONSTRAINT FK_Avales_Contrato FOREIGN KEY (ContratoId)
        REFERENCES Contrato(IdContrato),
    CONSTRAINT FK_Avales_Persona FOREIGN KEY (PersonaId)
        REFERENCES Persona(IdPersona)
);