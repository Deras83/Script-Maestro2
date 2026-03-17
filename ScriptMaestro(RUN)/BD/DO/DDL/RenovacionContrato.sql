CREATE TABLE RenovacionContrato (
    IdRenovacionContrato NUMBER(10) PRIMARY KEY,
    MotivoRenovacion CLOB,
    CambiosImportantes CLOB,
    FechaRenovacion DATE,
    ContratoOriginalId NUMBER(10) NOT NULL,
    ContratoNuevoId NUMBER(10) NOT NULL,
    CONSTRAINT FK_Renov_ContratoOriginal FOREIGN KEY (ContratoOriginalId)
        REFERENCES Contrato(IdContrato),
    CONSTRAINT FK_Renov_ContratoNuevo FOREIGN KEY (ContratoNuevoId)
        REFERENCES Contrato(IdContrato)
);