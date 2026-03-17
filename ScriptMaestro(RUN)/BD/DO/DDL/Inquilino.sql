-- Table Inquilino
CREATE TABLE Inquilino (
    IdInquilino NUMBER(10) PRIMARY KEY,
    Estado VARCHAR2(1),
    PersonaId NUMBER(10) NOT NULL,
    TipoCliente VARCHAR2(45),
    CONSTRAINT FK_Inquilino_Persona FOREIGN KEY (PersonaId)
        REFERENCES Persona(IdPersona) ON DELETE CASCADE
);