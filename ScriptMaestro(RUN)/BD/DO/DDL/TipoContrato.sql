-- Table TipoContrato
CREATE TABLE TipoContrato (
    IdTipoContrato NUMBER(10) PRIMARY KEY,
    Nombre VARCHAR2(45),
    Descripcion CLOB,
    DuracionMinima NUMBER(10),
    DuracionMaxima NUMBER(10),
    Estado VARCHAR2(1)
);