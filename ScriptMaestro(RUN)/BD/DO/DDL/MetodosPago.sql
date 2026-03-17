-- Table MetodosPago
CREATE TABLE MetodosPago (
    IdMetodosPago NUMBER(10) PRIMARY KEY,
    Nombre VARCHAR2(45),
    Descripcion CLOB,
    Estado VARCHAR2(1)
);