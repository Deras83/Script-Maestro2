CREATE TABLE Persona (
    IdPersona NUMBER(10) PRIMARY KEY,
    PrimerNombre VARCHAR2(45),
    SegundoNombre VARCHAR2(45),
    PrimerApellido VARCHAR2(45),
    SegundoApellido VARCHAR2(45),
    CorreoElectronico VARCHAR2(45),
    Direccion VARCHAR2(45),
    Estado VARCHAR2(1),
    FechaCreacion DATE,
    FechaModificacion DATE,
    Pais VARCHAR2(45),
    Departamento VARCHAR2(45),
    Ciudad VARCHAR2(45)
);