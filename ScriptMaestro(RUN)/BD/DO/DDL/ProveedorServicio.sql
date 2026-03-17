-- Table ProveedorServicio
CREATE TABLE ProveedorServicio (
    IdProveedor NUMBER(10) PRIMARY KEY,
    Nombre VARCHAR2(45),
    TipoServicio VARCHAR2(45),
    Telefono VARCHAR2(45),
    CorreoElectronico VARCHAR2(45),
    Especialidades CLOB,
    Calificacion NUMBER(10),
    Estado VARCHAR2(1)
);