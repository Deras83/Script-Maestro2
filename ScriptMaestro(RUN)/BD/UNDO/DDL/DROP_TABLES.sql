


-- Desactivar restricciones de foreign keys temporalmente
BEGIN
   FOR c IN (SELECT constraint_name, table_name 
             FROM user_constraints 
             WHERE constraint_type = 'R') LOOP
      EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name || 
                        ' DISABLE CONSTRAINT ' || c.constraint_name;
   END LOOP;
END;
/

-- Eliminar tablas en orden inverso (hijas primero, padres después)
BEGIN
   -- Tablas de reportes y detalles (las más dependientes)
   FOR t IN (
      SELECT table_name FROM user_tables WHERE table_name IN (
         'HISTORIALOCUPACION',
         'DETALLEOCUPACIONPROPIEDAD',
         'REPORTEOCUPACION',
         'DETALLEREPORTEFINANCIERO',
         'REPORTEFINANCIERO',
         'CONFIGURACIONREPORTES',
         'SESIONUSUARIO',
         'ROLESSISTEMAPERMISOS',
         'USUARIOSISTEMA',
         'TRANSACCIONESMETODOSPAGO',
         'TRANSACCIONES',
         'CUOTASRENTA',
         'SOLICITUDMANTENIMIENTO',
         'RENOVACIONCONTRATO',
         'AVALES',
         'REFERENCIAINQUILINO',
         'CLAUSULAS',
         'CONTRATO',
         'DOCUMENTOS',
         'IMAGENPROPIEDAD',
         'PROPIETARIOPROPIEDAD',
         'PROPIEDADCARACTERISTICAS',
         'HISTORIALPRECIOS',
         'REFERENCIA',
         'INQUILINO',
         'PROPIETARIO',
         'TELEFONO',
         'PROPIEDAD',
         'PERMISOSISTEMA',
         'ROLESSISTEMA',
         'METODOSPAGO',
         'PROVEEDORSERVICIO',
         'PRIORIDADMANTENIMIENTO',
         'TIPOMANTENIMIENTO',
         'ESTADOCONTRATO',
         'TIPOCONTRATO',
         'CARACTERISTICASPROPIEDAD',
         'TIPOPROPIEDAD',
         'PERSONA'
      )
      ORDER BY CASE table_name  -- Orden manual para asegurar dependencias
         WHEN 'HISTORIALOCUPACION' THEN 1
         WHEN 'DETALLEOCUPACIONPROPIEDAD' THEN 2
         WHEN 'REPORTEOCUPACION' THEN 3
         WHEN 'DETALLEREPORTEFINANCIERO' THEN 4
         WHEN 'REPORTEFINANCIERO' THEN 5
         WHEN 'CONFIGURACIONREPORTES' THEN 6
         WHEN 'SESIONUSUARIO' THEN 7
         WHEN 'ROLESSISTEMAPERMISOS' THEN 8
         WHEN 'USUARIOSISTEMA' THEN 9
         WHEN 'TRANSACCIONESMETODOSPAGO' THEN 10
         WHEN 'TRANSACCIONES' THEN 11
         WHEN 'CUOTASRENTA' THEN 12
         WHEN 'SOLICITUDMANTENIMIENTO' THEN 13
         WHEN 'RENOVACIONCONTRATO' THEN 14
         WHEN 'AVALES' THEN 15
         WHEN 'REFERENCIAINQUILINO' THEN 16
         WHEN 'CLAUSULAS' THEN 17
         WHEN 'CONTRATO' THEN 18
         WHEN 'DOCUMENTOS' THEN 19
         WHEN 'IMAGENPROPIEDAD' THEN 20
         WHEN 'PROPIETARIOPROPIEDAD' THEN 21
         WHEN 'PROPIEDADCARACTERISTICAS' THEN 22
         WHEN 'HISTORIALPRECIOS' THEN 23
         WHEN 'REFERENCIA' THEN 24
         WHEN 'INQUILINO' THEN 25
         WHEN 'PROPIETARIO' THEN 26
         WHEN 'TELEFONO' THEN 27
         WHEN 'PROPIEDAD' THEN 28
         WHEN 'PERMISOSISTEMA' THEN 29
         WHEN 'ROLESSISTEMA' THEN 30
         WHEN 'METODOSPAGO' THEN 31
         WHEN 'PROVEEDORSERVICIO' THEN 32
         WHEN 'PRIORIDADMANTENIMIENTO' THEN 33
         WHEN 'TIPOMANTENIMIENTO' THEN 34
         WHEN 'ESTADOCONTRATO' THEN 35
         WHEN 'TIPOCONTRATO' THEN 36
         WHEN 'CARACTERISTICASPROPIEDAD' THEN 37
         WHEN 'TIPOPROPIEDAD' THEN 38
         WHEN 'PERSONA' THEN 39
         ELSE 99
      END
   ) LOOP
      BEGIN
         EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || 
                           ' CASCADE CONSTRAINTS PURGE';
         DBMS_OUTPUT.PUT_LINE('✓ Tabla ' || t.table_name || ' eliminada');
      EXCEPTION
         WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('  → ' || t.table_name || ': ' || SQLERRM);
      END;
   END LOOP;
END;
/

-- Eliminar secuencias
BEGIN
   FOR s IN (SELECT sequence_name FROM user_sequences) LOOP
      EXECUTE IMMEDIATE 'DROP SEQUENCE ' || s.sequence_name;
      DBMS_OUTPUT.PUT_LINE('✓ Secuencia ' || s.sequence_name || ' eliminada');
   END LOOP;
END;
/

