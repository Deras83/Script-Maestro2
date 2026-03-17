CREATE TABLE CuotasRenta (
    IdCuotasRenta NUMBER(10) PRIMARY KEY,
    NumeroCuota VARCHAR2(45),
    FechaVencimiento DATE,
    Monto NUMBER(15,2),
    MontoPagado NUMBER(15,2),
    FechaPago DATE,
    Estado VARCHAR2(1),
    DiasRetraso NUMBER(10),
    Recargos NUMBER(15,2),
    ContratoId NUMBER(10) NOT NULL,
    CONSTRAINT FK_CuotasRenta_Contrato FOREIGN KEY (ContratoId)
        REFERENCES Contrato(IdContrato)
);