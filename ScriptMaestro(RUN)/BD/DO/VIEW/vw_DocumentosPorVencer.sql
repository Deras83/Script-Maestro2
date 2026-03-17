--  Vista de Documentos por Vencer
CREATE OR REPLACE VIEW vw_DocumentosPorVencer AS
SELECT 
    d.IdDocumentosPropiedad,
    d.TipoDocumento,
    d.NombreDocumento,
    d.FechaDocumento,
    d.FechaVencimiento,
    d.Observaciones,
    p.DireccionExacta,
    TRUNC(d.FechaVencimiento - SYSDATE) AS DiasParaVencimiento,
    CASE 
        WHEN d.FechaVencimiento < SYSDATE THEN 'Vencido'
        WHEN d.FechaVencimiento <= SYSDATE + 30 THEN 'Por vencer (30 días)'
        WHEN d.FechaVencimiento <= SYSDATE + 60 THEN 'Por vencer (60 días)'
        ELSE 'Vigente'
    END AS EstadoVencimiento
FROM Documentos d
INNER JOIN Propiedad p ON d.PropiedadId = p.IdPropiedad
WHERE d.FechaVencimiento IS NOT NULL;





