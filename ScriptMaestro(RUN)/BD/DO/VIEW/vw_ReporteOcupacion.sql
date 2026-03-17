--  Vista de Reporte de Ocupación
CREATE OR REPLACE VIEW vw_ReporteOcupacion AS
SELECT 
    p.IdPropiedad,
    p.DireccionExacta,
    tp.Nombre AS TipoPropiedad,
    CASE 
        WHEN EXISTS (
            SELECT 1 FROM Contrato c 
            INNER JOIN EstadoContrato ec ON c.EstadoContratoId = ec.IdEstadoContrato
            WHERE c.PropietarioId IN (
                SELECT pp.PropietarioId FROM PropietarioPropiedad pp WHERE pp.PropiedadId = p.IdPropiedad
            )
            AND ec.PermitePagos = 1
            AND SYSDATE BETWEEN c.FechaInicio AND c.FechaFin
        ) THEN 'Ocupada'
        ELSE 'Disponible'
    END AS EstadoOcupacion,
    (SELECT Precio FROM (
        SELECT hp.Precio FROM HistorialPrecios hp 
        WHERE hp.PropiedadId = p.IdPropiedad AND hp.TipoPrecio = 'A' 
        AND (hp.FechaFin IS NULL OR hp.FechaFin >= SYSDATE)
        ORDER BY hp.FechaInicio DESC) WHERE ROWNUM = 1) AS PrecioAlquilerActual,
    (SELECT COUNT(*) FROM SolicitudMantenimiento sm WHERE sm.PropiedadId = p.IdPropiedad) AS TotalMantenimientos
FROM Propiedad p
INNER JOIN TipoPropiedad tp ON p.TipoPropiedadId = tp.IdTipoPropiedad;