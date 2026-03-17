-- Table Propietario
CREATE TABLE Propietario (
    IdPropietario NUMBER(10) PRIMARY KEY,
    PersonaId NUMBER(10) NOT NULL,
    PorcentajeComision NUMBER(10,2),
    CuentaBancaria VARCHAR2(45),
    Banco VARCHAR2(45),
    TipoCuenta VARCHAR2(1),
    Observacion VARCHAR2(45),
    CONSTRAINT FK_Propietario_Persona FOREIGN KEY (PersonaId)
        REFERENCES Persona(IdPersona) ON DELETE CASCADE
);