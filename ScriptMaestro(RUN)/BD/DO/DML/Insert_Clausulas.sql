INSERT INTO Clausulas VALUES (seq_clausulas.NEXTVAL, 'Pago Puntual', 'El pago debe realizarse antes del día acordado', 'A', 1, 1);
INSERT INTO Clausulas VALUES (seq_clausulas.NEXTVAL, 'Depósito de Garantía', 'Se requiere depósito equivalente a un mes de renta', 'A', 1, 1);
INSERT INTO Clausulas VALUES (seq_clausulas.NEXTVAL, 'Prohibición de Mascotas', 'No se permiten animales domésticos en la propiedad', 'A', 0, 1);
INSERT INTO Clausulas VALUES (seq_clausulas.NEXTVAL, 'Mantenimiento Menor', 'El inquilino cubre reparaciones menores hasta L.500', 'A', 1, 1);
INSERT INTO Clausulas VALUES (seq_clausulas.NEXTVAL, 'Uso Exclusivo Comercial', 'El local solo puede usarse para actividades comerciales', 'A', 1, 2);
INSERT INTO Clausulas VALUES (seq_clausulas.NEXTVAL, 'Horario de Operación', 'Operaciones permitidas de 6am a 10pm', 'A', 1, 2);
COMMIT;