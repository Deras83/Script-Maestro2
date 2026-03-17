--  Vista de Contratos por Vencer (próximos 30 días)
CREATE OR REPLACE VIEW vw_ContratosPorVencer AS
SELECT 
    c.IdContrato,
    c.CodigoContrato,
    c.FechaInicio,
    c.FechaFin,
    TRUNC(c.FechaFin - SYSDATE) AS DiasParaVencimiento,
    i.IdInquilino,
    pi.PrimerNombre || ' ' || pi.PrimerApellido AS NombreInquilino,
    pr.IdPropietario,
    pp.PrimerNombre || ' ' || pp.PrimerApellido AS NombrePropietario,
    prop.DireccionExacta,
    ec.Nombre AS EstadoContrato,
    CASE 
        WHEN c.FechaFin < SYSDATE THEN 'Vencido'
        WHEN c.FechaFin <= SYSDATE + 30 THEN 'Por vencer (30 días)'
        ELSE 'Vigente'
    END AS AlertaVencimiento
FROM Contrato c
INNER JOIN EstadoContrato ec ON c.EstadoContratoId = ec.IdEstadoContrato
INNER JOIN Inquilino i ON i.IdInquilino = c.InquilinoId
INNER JOIN Persona pi ON i.PersonaId = pi.IdPersona
INNER JOIN Propietario pr ON pr.IdPropietario = c.PropietarioId
INNER JOIN Persona pp ON pr.PersonaId = pp.IdPersona
INNER JOIN Propiedad prop ON prop.IdPropiedad = (
    SELECT MIN(ph.PropiedadId) FROM PropietarioPropiedad ph WHERE ph.PropietarioId = pr.IdPropietario
)
WHERE ec.PermitePagos = 1
AND c.FechaFin BETWEEN SYSDATE AND SYSDATE + 30;
