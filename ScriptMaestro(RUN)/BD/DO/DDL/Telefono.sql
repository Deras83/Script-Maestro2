CREATE TABLE Telefono (
    IdTelefono NUMBER(10) PRIMARY KEY,
    Telefono VARCHAR2(20),
    PersonaId NUMBER(10) NOT NULL,
    CONSTRAINT FK_Telefono_Persona FOREIGN KEY (PersonaId)
        REFERENCES Persona(IdPersona) ON DELETE CASCADE
);