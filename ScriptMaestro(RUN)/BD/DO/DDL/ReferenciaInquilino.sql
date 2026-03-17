-- Table ReferenciaInquilino
CREATE TABLE ReferenciaInquilino (
    ReferenciaId NUMBER(10) NOT NULL,
    InquilinoId NUMBER(10) NOT NULL,
    PRIMARY KEY (ReferenciaId, InquilinoId),
    CONSTRAINT FK_RefInq_Referencia FOREIGN KEY (ReferenciaId)
        REFERENCES Referencia(IdReferencia),
    CONSTRAINT FK_RefInq_Inquilino FOREIGN KEY (InquilinoId)
        REFERENCES Inquilino(IdInquilino)
);