CREATE TABLE TransaccionesMetodosPago (
    TransaccionesId NUMBER(10) NOT NULL,
    MetodosPagoId NUMBER(10) NOT NULL,
    Monto NUMBER(15,2),
    Moneda VARCHAR2(45),
    PRIMARY KEY (TransaccionesId, MetodosPagoId),
    CONSTRAINT FK_TransMP_Transacciones FOREIGN KEY (TransaccionesId)
        REFERENCES Transacciones(IdTransacciones) ON DELETE CASCADE,
    CONSTRAINT FK_TransMP_MetodosPago FOREIGN KEY (MetodosPagoId)
        REFERENCES MetodosPago(IdMetodosPago)
);