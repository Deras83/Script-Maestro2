CREATE TABLE ConfiguracionReportes (
    IdConfiguracionReportes NUMBER(10) PRIMARY KEY,
    TipoReporte VARCHAR2(2),
    NombreReporte VARCHAR2(45),
    Descripcion CLOB,
    Parametros CLOB,
    FrecuenciaEjecucion VARCHAR2(1),
    Estado VARCHAR2(1),
    FechaCreacion DATE,
    UsuarioCreacion NUMBER(10) NOT NULL,
    CONSTRAINT FK_ConfigReportes_Usuario FOREIGN KEY (UsuarioCreacion)
        REFERENCES SesionUsuario(IdSesionUsuario)
);