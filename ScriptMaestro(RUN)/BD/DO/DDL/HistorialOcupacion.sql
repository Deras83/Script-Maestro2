CREATE TABLE HistorialOcupacion (
    IdHistorialOcupacion NUMBER(10) PRIMARY KEY,
    FechaInicio DATE,
    FechaFin DATE,
    RentaMensual NUMBER(15,2),
    Estado VARCHAR2(1),
    MotivoCambio CLOB,
    FechaRegistro DATE,
    UsuarioRegistro NUMBER(10) NOT NULL,
    ContratoId NUMBER(10) NOT NULL,
    InquilinoId NUMBER(10) NOT NULL,
    PropiedadId NUMBER(10) NOT NULL,
    CONSTRAINT FK_HistOcup_Usuario FOREIGN KEY (UsuarioRegistro)
        REFERENCES UsuarioSistema(IdUsuarioSistema),
    CONSTRAINT FK_HistOcup_Contrato FOREIGN KEY (ContratoId)
        REFERENCES Contrato(IdContrato),
    CONSTRAINT FK_HistOcup_Inquilino FOREIGN KEY (InquilinoId)
        REFERENCES Inquilino(IdInquilino),
    CONSTRAINT FK_HistOcup_Propiedad FOREIGN KEY (PropiedadId)
        REFERENCES Propiedad(IdPropiedad)
);