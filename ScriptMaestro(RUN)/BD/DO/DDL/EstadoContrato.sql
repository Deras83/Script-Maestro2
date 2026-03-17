-- Table EstadoContrato
CREATE TABLE EstadoContrato (
    IdEstadoContrato NUMBER(10) PRIMARY KEY,
    Nombre VARCHAR2(45),
    PermitePagos NUMBER(1), -- 0=false, 1=true (reemplaza BIT)
    Estado VARCHAR2(1),
    Descripcion CLOB
);