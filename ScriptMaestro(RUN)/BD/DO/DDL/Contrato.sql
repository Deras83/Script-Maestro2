    
    -- Table Contrato
CREATE TABLE Contrato (
    IdContrato NUMBER(10) PRIMARY KEY,
    CodigoContrato VARCHAR2(45),
    FechaInicio DATE,
    FechaFin DATE,
    FrecuenciaPago VARCHAR2(1),
    DiaPago NUMBER(10),
    DepositoGarantia NUMBER(15,2),
    ComisionAdministracion NUMBER(15,2),
    ClausulasEspeciales CLOB,
    FechaFirma DATE,
    FechaRegistro DATE,
    InquilinoId NUMBER(10) NOT NULL,
    PropietarioId NUMBER(10) NOT NULL,
    TipoContratoId NUMBER(10) NOT NULL,
    EstadoContratoId NUMBER(10) NOT NULL,
    CONSTRAINT FK_Contrato_Inquilino FOREIGN KEY (InquilinoId)
        REFERENCES Inquilino(IdInquilino),
    CONSTRAINT FK_Contrato_Propietario FOREIGN KEY (PropietarioId)
        REFERENCES Propietario(IdPropietario),
    CONSTRAINT FK_Contrato_TipoContrato FOREIGN KEY (TipoContratoId)
        REFERENCES TipoContrato(IdTipoContrato),
    CONSTRAINT FK_Contrato_EstadoContrato FOREIGN KEY (EstadoContratoId)
        REFERENCES EstadoContrato(IdEstadoContrato)
);
