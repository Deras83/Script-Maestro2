--  Vista de Propiedades con información completa
CREATE OR REPLACE VIEW vw_PropiedadesCompletas AS
SELECT 
    p.IdPropiedad,
    p.DireccionExacta,
    p.DireccionGPS,
    p.AreaConstruida,
    p.AreaTerreno,
    tp.Nombre AS TipoPropiedad,
    p.Descripcion,
    p.Observaciones,
    p.FechaConstruccion,
    p.FechaRegistro,
    (SELECT Precio FROM (
        SELECT hp.Precio 
        FROM HistorialPrecios hp 
        WHERE hp.PropiedadId = p.IdPropiedad 
        AND hp.TipoPrecio = 'A' 
        AND (hp.FechaFin IS NULL OR hp.FechaFin >= SYSDATE)
        ORDER BY hp.FechaInicio DESC
     ) WHERE ROWNUM = 1) AS PrecioAlquilerActual,
    (SELECT Precio FROM (
        SELECT hp.Precio 
        FROM HistorialPrecios hp 
        WHERE hp.PropiedadId = p.IdPropiedad 
        AND hp.TipoPrecio = 'V' 
        AND (hp.FechaFin IS NULL OR hp.FechaFin >= SYSDATE)
        ORDER BY hp.FechaInicio DESC
     ) WHERE ROWNUM = 1) AS PrecioVentaActual
FROM Propiedad p
INNER JOIN TipoPropiedad tp ON p.TipoPropiedadId = tp.IdTipoPropiedad;

