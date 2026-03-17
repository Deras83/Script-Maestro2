-- Table PrioridadMantenimiento
CREATE TABLE PrioridadMantenimiento (
    IdPrioridadMantenimiento NUMBER(10) PRIMARY KEY,
    Nombre VARCHAR2(45),
    NivelPrioridad VARCHAR2(45),
    TiempoRespuesta VARCHAR2(45),
    Estado VARCHAR2(1)
);