CREATE TABLE Transacciones (
    IdTransacciones NUMBER(10) PRIMARY KEY,
    FechaTransaccion DATE,
    FechaRegistro DATE,
    Referencia CLOB,
    Descripcion CLOB,
    Estado VARCHAR2(1),
    RutaComprobante VARCHAR2(500),
    ContratoId NUMBER(10) NOT NULL,
    PropietarioId NUMBER(10) NOT NULL,
    CONSTRAINT FK_Transacciones_Contrato FOREIGN KEY (ContratoId)
        REFERENCES Contrato(IdContrato),
    CONSTRAINT FK_Transacciones_Propietario FOREIGN KEY (PropietarioId)
        REFERENCES Propietario(IdPropietario)
);
