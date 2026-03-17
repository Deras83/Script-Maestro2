-- Table PermisoSistema
CREATE TABLE PermisoSistema (
    IdPermisoSistema NUMBER(10) PRIMARY KEY,
    Accion VARCHAR2(45),
    Descripcion CLOB,
    Estado VARCHAR2(1),
    Modulo VARCHAR2(45)
);