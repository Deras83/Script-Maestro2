CREATE TABLE SesionUsuario (
    IdSesionUsuario NUMBER(10) PRIMARY KEY,
    TokenSesion VARCHAR2(45),
    FechaUltimaActividad TIMESTAMP NOT NULL,
    DireccionIP VARCHAR2(45),
    UsuarioSistemaId NUMBER(10) NOT NULL,
    CONSTRAINT FK_Sesion_Usuario FOREIGN KEY (UsuarioSistemaId)
        REFERENCES UsuarioSistema(IdUsuarioSistema) ON DELETE CASCADE
);