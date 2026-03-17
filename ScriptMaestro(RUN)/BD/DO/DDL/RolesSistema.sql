-- Table RolesSistema
CREATE TABLE RolesSistema (
    IdRolesSistema NUMBER(10) PRIMARY KEY,
    Nombre VARCHAR2(45),
    Descripcion CLOB,
    NivelAcceso NUMBER(10),
    Estado VARCHAR2(1)
);