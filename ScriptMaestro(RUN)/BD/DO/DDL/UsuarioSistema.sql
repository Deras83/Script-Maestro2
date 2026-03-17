CREATE TABLE UsuarioSistema (
    IdUsuarioSistema NUMBER(10) PRIMARY KEY,
    NombreUsuario VARCHAR2(45) NOT NULL UNIQUE,
    CorreoElectronico VARCHAR2(45) NOT NULL UNIQUE,
    Contrasena VARCHAR2(45) NOT NULL,
    PrimerNombre VARCHAR2(45),
    SegundoNombre VARCHAR2(45),
    PrimerApellido VARCHAR2(45),
    SegundoApellido VARCHAR2(45),
    FechaRegistro DATE,
    Estado VARCHAR2(1),
    FechaUltimoLogin DATE,
    RolesSistemaId NUMBER(10) NOT NULL,
    CONSTRAINT FK_UsuarioSistema_Roles FOREIGN KEY (RolesSistemaId)
        REFERENCES RolesSistema(IdRolesSistema)
);