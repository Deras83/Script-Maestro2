--  Vista de Resumen Financiero por Propietario 
CREATE OR REPLACE VIEW vw_ResumenFinancieroPropietarios AS
SELECT 
    pr.IdPropietario,
    per.PrimerNombre || ' ' || per.PrimerApellido AS NombrePropietario,
    COUNT(DISTINCT c.IdContrato) AS TotalContratos,
    SUM(CASE WHEN ec.PermitePagos = 1 THEN 1 ELSE 0 END) AS ContratosActivos,
    SUM(NVL(cr.Monto, 0)) AS TotalRentaEsperada,
    SUM(NVL(cr.MontoPagado, 0)) AS TotalRentaCobrada,
    SUM(NVL(cr.Monto, 0) - NVL(cr.MontoPagado, 0)) AS TotalRentaPendiente,
    AVG(NVL(pr.PorcentajeComision, 0)) AS PorcentajeComisionPromedio,
    SUM(NVL(tmp.Monto, 0)) AS TotalTransacciones
FROM Propietario pr
INNER JOIN Persona per ON pr.PersonaId = per.IdPersona
LEFT JOIN Contrato c ON pr.IdPropietario = c.PropietarioId
LEFT JOIN EstadoContrato ec ON c.EstadoContratoId = ec.IdEstadoContrato
LEFT JOIN CuotasRenta cr ON c.IdContrato = cr.ContratoId
LEFT JOIN Transacciones t ON pr.IdPropietario = t.PropietarioId
LEFT JOIN TransaccionesMetodosPago tmp ON t.IdTransacciones = tmp.TransaccionesId
GROUP BY pr.IdPropietario, per.PrimerNombre, per.PrimerApellido;