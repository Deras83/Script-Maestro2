-- Table Referencia
CREATE TABLE Referencia (
    IdReferencia NUMBER(10) PRIMARY KEY,
    TipoRelacion VARCHAR2(45),
    Observaciones VARCHAR2(45),
    PersonaId NUMBER(10) NOT NULL,
    CONSTRAINT FK_Referencia_Persona FOREIGN KEY (PersonaId)
        REFERENCES Persona(IdPersona) ON DELETE CASCADE
);