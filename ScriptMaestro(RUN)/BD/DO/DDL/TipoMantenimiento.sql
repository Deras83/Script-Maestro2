-- Table TipoMantenimiento
CREATE TABLE TipoMantenimiento (
    IdTipoMantenimiento NUMBER(10) PRIMARY KEY,
    Nombre VARCHAR2(45),
    Categoria VARCHAR2(45),
    Descripcion VARCHAR2(45),
    Estado VARCHAR2(45)
);