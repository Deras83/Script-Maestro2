--  Vista de Inquilinos Activos 
CREATE OR REPLACE VIEW vw_InquilinosActivos AS
SELECT 
    i.IdInquilino,
    p.PrimerNombre || ' ' || p.PrimerApellido AS NombreCompleto,
    p.CorreoElectronico,
    (SELECT Telefono FROM (SELECT Telefono FROM Telefono t WHERE t.PersonaId = p.IdPersona ORDER BY t.IdTelefono) WHERE ROWNUM = 1) AS Telefono,
    p.Direccion AS DireccionResidencia,
    i.TipoCliente,
    i.Estado AS EstadoInquilino,
    c.IdContrato,
    c.CodigoContrato,
    c.FechaInicio,
    c.FechaFin,
    prop.DireccionExacta AS PropiedadAlquilada,
    MONTHS_BETWEEN(SYSDATE, c.FechaInicio) AS MesesEnPropiedad
FROM Inquilino i
INNER JOIN Persona p ON i.PersonaId = p.IdPersona
INNER JOIN Contrato c ON i.IdInquilino = c.InquilinoId
INNER JOIN EstadoContrato ec ON c.EstadoContratoId = ec.IdEstadoContrato
INNER JOIN Propiedad prop ON prop.IdPropiedad = (
    SELECT MIN(ph.PropiedadId) FROM PropietarioPropiedad ph WHERE ph.PropietarioId = c.PropietarioId
)
WHERE ec.PermitePagos = 1
AND SYSDATE BETWEEN c.FechaInicio AND c.FechaFin;

