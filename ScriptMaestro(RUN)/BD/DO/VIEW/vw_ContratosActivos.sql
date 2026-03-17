-- Vista de Contratos Activos
CREATE OR REPLACE VIEW vw_ContratosActivos AS
SELECT 
    c.IdContrato,
    c.CodigoContrato,
    c.FechaInicio,
    c.FechaFin,
    MONTHS_BETWEEN(c.FechaFin, c.FechaInicio) AS DuracionMeses,
    c.FrecuenciaPago,
    c.DiaPago,
    c.DepositoGarantia,
    c.ComisionAdministracion,
    tc.Nombre AS TipoContrato,
    ec.Nombre AS EstadoContrato,
    i.IdInquilino,
    pi.PrimerNombre || ' ' || pi.PrimerApellido AS NombreInquilino,
    pi.CorreoElectronico AS CorreoInquilino,
    pr.IdPropietario,
    pp.PrimerNombre || ' ' || pp.PrimerApellido AS NombrePropietario,
    pp.CorreoElectronico AS CorreoPropietario,
    prop.IdPropiedad,
    prop.DireccionExacta
FROM Contrato c
INNER JOIN TipoContrato tc ON c.TipoContratoId = tc.IdTipoContrato
INNER JOIN EstadoContrato ec ON c.EstadoContratoId = ec.IdEstadoContrato
INNER JOIN Inquilino i ON c.InquilinoId = i.IdInquilino
INNER JOIN Persona pi ON i.PersonaId = pi.IdPersona
INNER JOIN Propietario pr ON c.PropietarioId = pr.IdPropietario
INNER JOIN Persona pp ON pr.PersonaId = pp.IdPersona
INNER JOIN Propiedad prop ON prop.IdPropiedad = (
    SELECT MIN(ph.PropiedadId) 
    FROM PropietarioPropiedad ph 
    WHERE ph.PropietarioId = pr.IdPropietario
)
WHERE ec.PermitePagos = 1;