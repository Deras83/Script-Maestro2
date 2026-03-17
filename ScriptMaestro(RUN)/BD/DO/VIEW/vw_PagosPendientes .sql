
--  Vista de Pagos Pendientes
CREATE OR REPLACE VIEW vw_PagosPendientes AS
SELECT 
    cr.IdCuotasRenta,
    cr.NumeroCuota,
    cr.FechaVencimiento,
    cr.Monto,
    cr.Monto - NVL(cr.MontoPagado, 0) AS SaldoPendiente,
    cr.DiasRetraso,
    cr.Recargos,
    c.IdContrato,
    c.CodigoContrato,
    p.PrimerNombre || ' ' || p.PrimerApellido AS NombreInquilino,
    prop.DireccionExacta,
    TRUNC(SYSDATE - cr.FechaVencimiento) AS DiasVencidos
FROM CuotasRenta cr
INNER JOIN Contrato c ON cr.ContratoId = c.IdContrato
INNER JOIN Inquilino i ON c.InquilinoId = i.IdInquilino
INNER JOIN Persona p ON i.PersonaId = p.IdPersona
INNER JOIN Propiedad prop ON prop.IdPropiedad = (
    SELECT MIN(ph.PropiedadId) 
    FROM PropietarioPropiedad ph 
    WHERE ph.PropietarioId = c.PropietarioId
)
WHERE cr.Estado = 'P'
AND cr.FechaVencimiento < SYSDATE;