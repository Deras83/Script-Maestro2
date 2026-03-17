-- Table Clausulas
CREATE TABLE Clausulas (
    IdClausulas NUMBER(10) PRIMARY KEY,
    Titulo VARCHAR2(45),
    Contenido VARCHAR2(45),
    Estado VARCHAR2(1),
    EsObligatoria NUMBER(1),
    TipoContratoId NUMBER(10) NOT NULL,
    CONSTRAINT FK_Clausulas_TipoContrato FOREIGN KEY (TipoContratoId)
        REFERENCES TipoContrato(IdTipoContrato)
);