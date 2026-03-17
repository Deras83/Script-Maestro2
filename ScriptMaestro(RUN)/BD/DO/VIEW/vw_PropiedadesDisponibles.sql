-- Vista de Propiedades Disponibles
CREATE OR REPLACE VIEW vw_PropiedadesDisponibles AS
SELECT 
    p.IdPropiedad,
    p.DireccionExacta,
    p.DireccionGPS,
    tp.Nombre AS TipoPropiedad,
    p.AreaConstruida,
    p.AreaTerreno,
    hp.Precio AS PrecioAlquiler,
    hp.Moneda,
    (SELECT COUNT(*) FROM ImagenPropiedad ip WHERE ip.PropiedadId = p.IdPropiedad) AS NumeroImagenes
FROM Propiedad p
INNER JOIN TipoPropiedad tp ON p.TipoPropiedadId = tp.IdTipoPropiedad
LEFT JOIN HistorialPrecios hp ON p.IdPropiedad = hp.PropiedadId 
    AND hp.TipoPrecio = 'A' 
    AND (hp.FechaFin IS NULL OR hp.FechaFin >= SYSDATE)
WHERE p.IdPropiedad NOT IN (
    SELECT DISTINCT pp.PropiedadId 
    FROM PropietarioPropiedad pp 
    INNER JOIN Contrato c ON pp.PropietarioId = c.PropietarioId
    INNER JOIN EstadoContrato ec ON c.EstadoContratoId = ec.IdEstadoContrato
    WHERE ec.PermitePagos = 1
    AND SYSDATE BETWEEN c.FechaInicio AND c.FechaFin
);