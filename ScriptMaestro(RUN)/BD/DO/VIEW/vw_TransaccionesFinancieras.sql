

--  Vista de Transacciones Financieras
CREATE OR REPLACE VIEW vw_TransaccionesFinancieras AS
SELECT 
    t.IdTransacciones,
    t.FechaTransaccion,
    t.FechaRegistro,
    t.Referencia,
    t.Descripcion,
    t.Estado AS EstadoTransaccion,
    t.RutaComprobante,
    c.CodigoContrato,
    p.PrimerNombre || ' ' || p.PrimerApellido AS NombrePropietario,
    prop.DireccionExacta,
    tmp.Monto,
    tmp.Moneda,
    mp.Nombre AS MetodoPago,
    CASE 
        WHEN LOWER(t.Descripcion) LIKE '%alquiler%' OR LOWER(t.Descripcion) LIKE '%renta%' THEN 'Ingreso por Alquiler'
        WHEN LOWER(t.Descripcion) LIKE '%mantenimiento%' OR LOWER(t.Descripcion) LIKE '%reparación%' THEN 'Egreso por Mantenimiento'
        WHEN LOWER(t.Descripcion) LIKE '%comisión%' THEN 'Ingreso por Comisión'
        ELSE 'Otro'
    END AS CategoriaTransaccion
FROM Transacciones t
INNER JOIN Contrato c ON t.ContratoId = c.IdContrato
INNER JOIN Propietario pr ON t.PropietarioId = pr.IdPropietario
INNER JOIN Persona p ON pr.PersonaId = p.IdPersona
INNER JOIN Propiedad prop ON prop.IdPropiedad = (
    SELECT MIN(ph.PropiedadId) 
    FROM PropietarioPropiedad ph 
    WHERE ph.PropietarioId = pr.IdPropietario
)
LEFT JOIN TransaccionesMetodosPago tmp ON t.IdTransacciones = tmp.TransaccionesId
LEFT JOIN MetodosPago mp ON tmp.MetodosPagoId = mp.IdMetodosPago;
