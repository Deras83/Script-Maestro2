-- =============================================
-- 1. sp_Catalog_EstadosContrato_GetAll
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Catalog_EstadosContrato_GetAll(
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT
        IdEstadoContrato AS Id,
        NVL(Nombre, '') AS Nombre,
        Descripcion AS Descripcion,
        NULL AS Codigo,
        NULL AS Simbolo
    FROM EstadoContrato
    ORDER BY Nombre;
END sp_Catalog_EstadosContrato_GetAll;
/

-- =============================================
-- 2. sp_Catalog_MetodosPago_GetAll
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Catalog_MetodosPago_GetAll(
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT
        IdMetodosPago AS Id,
        NVL(Nombre, '') AS Nombre,
        Descripcion AS Descripcion,
        NULL AS Codigo,
        NULL AS Simbolo
    FROM MetodosPago
    WHERE (Estado IS NULL OR Estado = 'A')
    ORDER BY Nombre;
END sp_Catalog_MetodosPago_GetAll;
/

-- =============================================
-- 3. sp_Catalog_Monedas_GetAll
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Catalog_Monedas_GetAll(
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT IdMoneda AS Id, Codigo, Nombre, Simbolo
    FROM Moneda
    WHERE Activo = 1
    ORDER BY Codigo;
END sp_Catalog_Monedas_GetAll;
/

-- =============================================
-- 4. sp_Catalog_TipoContrato_GetAll
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Catalog_TipoContrato_GetAll(
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT
        IdTipoContrato AS Id,
        NVL(Nombre, '') AS Nombre,
        Descripcion AS Descripcion,
        NULL AS Codigo,
        NULL AS Simbolo
    FROM TipoContrato
    WHERE (Estado IS NULL OR Estado = 'A')
    ORDER BY Nombre;
END sp_Catalog_TipoContrato_GetAll;
/

-- =============================================
-- 5. sp_Catalog_TipoPropiedad_GetAll
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Catalog_TipoPropiedad_GetAll(
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT
        IdTipoPropiedad AS Id,
        NVL(Nombre, '') AS Nombre,
        Descripcion AS Descripcion,
        NULL AS Codigo,
        NULL AS Simbolo
    FROM TipoPropiedad
    WHERE (Estado IS NULL OR Estado = 'A')
    ORDER BY Nombre;
END sp_Catalog_TipoPropiedad_GetAll;
/

-- =============================================
-- 6. sp_Contrato_CheckAvailability
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Contrato_CheckAvailability(
    p_PropiedadId INT,
    p_FechaInicio DATE,
    p_FechaFin DATE,
    p_ExcludeContratoId INT DEFAULT NULL,
    p_IsAvailable OUT INT
) IS
    v_count INT;
BEGIN
    IF p_FechaFin <= p_FechaInicio THEN
        RAISE_APPLICATION_ERROR(-20001, 'FechaFin debe ser mayor que FechaInicio');
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM Contrato c
    WHERE c.PropiedadId = p_PropiedadId
      AND NVL(c.IsDeleted,0) = 0
      AND c.EstadoContratoId IN (1,2)
      AND (p_ExcludeContratoId IS NULL OR c.IdContrato <> p_ExcludeContratoId)
      AND NOT (c.FechaFin < p_FechaInicio OR c.FechaInicio > p_FechaFin);

    IF v_count = 0 THEN
        p_IsAvailable := 1;
    ELSE
        p_IsAvailable := 0;
    END IF;
END sp_Contrato_CheckAvailability;
/

-- =============================================
-- 7. sp_Contrato_Create
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Contrato_Create(
    p_CodigoContrato VARCHAR2 DEFAULT NULL,
    p_FechaInicio DATE,
    p_FechaFin DATE,
    p_FrecuenciaPago VARCHAR2 DEFAULT NULL,
    p_DiaPago INT DEFAULT NULL,
    p_DepositoGarantia NUMBER DEFAULT 0,
    p_ComisionAdministracion NUMBER DEFAULT 0,
    p_ClausulasEspeciales CLOB DEFAULT NULL,
    p_FechaFirma DATE DEFAULT NULL,
    p_FechaRegistro DATE DEFAULT NULL,
    p_InquilinoId INT,
    p_PropietarioId INT,
    p_PropiedadId INT DEFAULT NULL,
    p_TipoContratoId INT,
    p_EstadoContratoId INT,
    p_CreatedBy NVARCHAR2 DEFAULT NULL,
    p_IdContrato OUT INT
) IS
    v_count INT;
BEGIN
    -- Validación básica de fechas
    IF p_FechaFin IS NOT NULL AND p_FechaFin <= p_FechaInicio THEN
        RAISE_APPLICATION_ERROR(-20001, 'FechaFin debe ser mayor que FechaInicio');
    END IF;

    -- Validar existencia Inquilino y Propietario
    SELECT COUNT(*) INTO v_count FROM Inquilino WHERE IdInquilino = p_InquilinoId;
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Inquilino no encontrado');
    END IF;

    SELECT COUNT(*) INTO v_count FROM Propietario WHERE IdPropietario = p_PropietarioId;
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Propietario no encontrado');
    END IF;

    -- Si se pasó PropiedadId, validar existencia y disponibilidad
    IF p_PropiedadId IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count FROM Propiedad WHERE IdPropiedad = p_PropiedadId;
        IF v_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20004, 'Propiedad no encontrada');
        END IF;

        SELECT COUNT(*) INTO v_count
        FROM Contrato c
        WHERE c.PropiedadId = p_PropiedadId
          AND NVL(c.IsDeleted,0) = 0
          AND c.EstadoContratoId IN (1,2)
          AND NOT (c.FechaFin < p_FechaInicio OR c.FechaInicio > p_FechaFin);

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(-20005, 'La propiedad ya tiene un contrato activo en esas fechas');
        END IF;
    END IF;

    INSERT INTO Contrato
      (CodigoContrato, FechaInicio, FechaFin, FrecuenciaPago, DiaPago, DepositoGarantia,
       ComisionAdministracion, ClausulasEspeciales, FechaFirma, FechaRegistro,
       InquilinoId, PropietarioId, PropiedadId, TipoContratoId, EstadoContratoId,
       FechaCreacion, UsuarioCreacion, IsDeleted)
    VALUES
      (p_CodigoContrato, p_FechaInicio, p_FechaFin, p_FrecuenciaPago, p_DiaPago, p_DepositoGarantia,
       p_ComisionAdministracion, p_ClausulasEspeciales, p_FechaFirma, NVL(p_FechaRegistro, SYSDATE),
       p_InquilinoId, p_PropietarioId, p_PropiedadId, p_TipoContratoId, p_EstadoContratoId,
       SYSTIMESTAMP, p_CreatedBy, 0)
    RETURNING IdContrato INTO p_IdContrato;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END sp_Contrato_Create;
/

-- =============================================
-- 8. sp_Contrato_GetById
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Contrato_GetById(
    p_IdContrato INT,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT
        c.*,
        -- Nombre completo del inquilino desde Persona
        NVL(ip.PrimerNombre,'') || 
          CASE WHEN NVL(ip.SegundoNombre,'') = '' THEN '' ELSE ' ' || ip.SegundoNombre END ||
          CASE WHEN NVL(ip.PrimerApellido,'') = '' THEN '' ELSE ' ' || ip.PrimerApellido END ||
          CASE WHEN NVL(ip.SegundoApellido,'') = '' THEN '' ELSE ' ' || ip.SegundoApellido END
          AS InquilinoNombre,
        -- Nombre completo del propietario desde Persona
        NVL(pp.PrimerNombre,'') || 
          CASE WHEN NVL(pp.SegundoNombre,'') = '' THEN '' ELSE ' ' || pp.SegundoNombre END ||
          CASE WHEN NVL(pp.PrimerApellido,'') = '' THEN '' ELSE ' ' || pp.PrimerApellido END ||
          CASE WHEN NVL(pp.SegundoApellido,'') = '' THEN '' ELSE ' ' || pp.SegundoApellido END
          AS PropietarioNombre,
        pr.DireccionExacta AS PropiedadDireccion,
        tc.Nombre AS TipoContratoNombre,
        ec.Nombre AS EstadoContratoNombre
    FROM Contrato c
    LEFT JOIN Inquilino i ON i.IdInquilino = c.InquilinoId
    LEFT JOIN Persona ip ON ip.IdPersona = i.PersonaId
    LEFT JOIN Propietario p ON p.IdPropietario = c.PropietarioId
    LEFT JOIN Persona pp ON pp.IdPersona = p.PersonaId
    LEFT JOIN Propiedad pr ON pr.IdPropiedad = c.PropiedadId
    LEFT JOIN TipoContrato tc ON tc.IdTipoContrato = c.TipoContratoId
    LEFT JOIN EstadoContrato ec ON ec.IdEstadoContrato = c.EstadoContratoId
    WHERE c.IdContrato = p_IdContrato
      AND NVL(c.IsDeleted,0) = 0;
END sp_Contrato_GetById;
/

-- =============================================
-- 9. sp_Contrato_GetCuotasPendientes
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Contrato_GetCuotasPendientes(
    p_ContratoId INT,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT
        CR.IdCuotasRenta AS IdCuota,
        CR.ContratoId,
        CR.NumeroCuota,
        CR.NumeroCuotaInt,
        CR.FechaVencimiento,
        CR.Monto,
        CR.MontoPagado,
        (CR.Monto - NVL(CR.MontoPagado, 0)) AS SaldoPendiente,
        CR.Estado,
        CR.DiasRetraso,
        CR.Recargos,
        CR.IsDeleted
    FROM CuotasRenta CR
    WHERE 
        CR.ContratoId = p_ContratoId
        AND CR.IsDeleted = 0
        AND (CR.Monto - NVL(CR.MontoPagado, 0)) > 0
        AND CR.Estado IN ('P', 'V')
    ORDER BY CR.NumeroCuotaInt ASC;
END sp_Contrato_GetCuotasPendientes;
/

-- =============================================
-- 10. sp_Contrato_GetPaged
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Contrato_GetPaged(
    p_Page INT DEFAULT 1,
    p_PageSize INT DEFAULT 20,
    p_Search NVARCHAR2 DEFAULT NULL,
    p_EstadoContratoId INT DEFAULT NULL,
    p_PropiedadId INT DEFAULT NULL,
    p_cursor OUT SYS_REFCURSOR,
    p_TotalRows OUT INT
) IS
    v_Offset INT;
BEGIN
    v_Offset := (p_Page - 1) * p_PageSize;

    OPEN p_cursor FOR
    SELECT * FROM (
        SELECT c.*,
               NVL(ip.PrimerNombre,'') || 
                 CASE WHEN NVL(ip.SegundoNombre,'') = '' THEN '' ELSE ' ' || ip.SegundoNombre END ||
                 CASE WHEN NVL(ip.PrimerApellido,'') = '' THEN '' ELSE ' ' || ip.PrimerApellido END ||
                 CASE WHEN NVL(ip.SegundoApellido,'') = '' THEN '' ELSE ' ' || ip.SegundoApellido END
                 AS InquilinoNombre,
               NVL(pp.PrimerNombre,'') || 
                 CASE WHEN NVL(pp.SegundoNombre,'') = '' THEN '' ELSE ' ' || pp.SegundoNombre END ||
                 CASE WHEN NVL(pp.PrimerApellido,'') = '' THEN '' ELSE ' ' || pp.PrimerApellido END ||
                 CASE WHEN NVL(pp.SegundoApellido,'') = '' THEN '' ELSE ' ' || pp.SegundoApellido END
                 AS PropietarioNombre,
               pr.DireccionExacta AS PropiedadDireccion,
               ROW_NUMBER() OVER (ORDER BY c.FechaInicio DESC) AS RN
        FROM Contrato c
        LEFT JOIN Inquilino i ON i.IdInquilino = c.InquilinoId
        LEFT JOIN Persona ip ON ip.IdPersona = i.PersonaId
        LEFT JOIN Propietario p ON p.IdPropietario = c.PropietarioId
        LEFT JOIN Persona pp ON pp.IdPersona = p.PersonaId
        LEFT JOIN Propiedad pr ON pr.IdPropiedad = c.PropiedadId
        WHERE NVL(c.IsDeleted,0) = 0
          AND (p_EstadoContratoId IS NULL OR c.EstadoContratoId = p_EstadoContratoId)
          AND (p_PropiedadId IS NULL OR c.PropiedadId = p_PropiedadId)
          AND (p_Search IS NULL OR
               c.CodigoContrato LIKE '%' || p_Search || '%' OR
               ip.PrimerNombre LIKE '%' || p_Search || '%' OR
               ip.PrimerApellido LIKE '%' || p_Search || '%' OR
               pp.PrimerNombre LIKE '%' || p_Search || '%' OR
               pp.PrimerApellido LIKE '%' || p_Search || '%')
    ) WHERE RN BETWEEN v_Offset + 1 AND v_Offset + p_PageSize;

    SELECT COUNT(1) INTO p_TotalRows
    FROM Contrato c
    LEFT JOIN Inquilino i2 ON i2.IdInquilino = c.InquilinoId
    LEFT JOIN Persona ip2 ON ip2.IdPersona = i2.PersonaId
    LEFT JOIN Propietario p2 ON p2.IdPropietario = c.PropietarioId
    LEFT JOIN Persona pp2 ON pp2.IdPersona = p2.PersonaId
    WHERE NVL(c.IsDeleted,0) = 0
      AND (p_EstadoContratoId IS NULL OR c.EstadoContratoId = p_EstadoContratoId)
      AND (p_PropiedadId IS NULL OR c.PropiedadId = p_PropiedadId)
      AND (p_Search IS NULL OR
           c.CodigoContrato LIKE '%' || p_Search || '%' OR
           ip2.PrimerNombre LIKE '%' || p_Search || '%' OR
           ip2.PrimerApellido LIKE '%' || p_Search || '%' OR
           pp2.PrimerNombre LIKE '%' || p_Search || '%' OR
           pp2.PrimerApellido LIKE '%' || p_Search || '%');
END sp_Contrato_GetPaged;
/

-- =============================================
-- 11. sp_Contrato_Update
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Contrato_Update(
    p_IdContrato INT,
    p_CodigoContrato VARCHAR2 DEFAULT NULL,
    p_FechaInicio DATE,
    p_FechaFin DATE,
    p_FrecuenciaPago VARCHAR2 DEFAULT NULL,
    p_DiaPago INT DEFAULT NULL,
    p_DepositoGarantia NUMBER DEFAULT 0,
    p_ComisionAdministracion NUMBER DEFAULT 0,
    p_ClausulasEspeciales CLOB DEFAULT NULL,
    p_FechaFirma DATE DEFAULT NULL,
    p_FechaRegistro DATE DEFAULT NULL,
    p_InquilinoId INT,
    p_PropietarioId INT,
    p_PropiedadId INT DEFAULT NULL,
    p_TipoContratoId INT,
    p_EstadoContratoId INT,
    p_ModifiedBy NVARCHAR2 DEFAULT NULL
) IS
    v_count INT;
BEGIN
    SELECT COUNT(*) INTO v_count FROM Contrato WHERE IdContrato = p_IdContrato;
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Contrato no encontrado');
    END IF;

    IF p_FechaFin IS NOT NULL AND p_FechaFin <= p_FechaInicio THEN
        RAISE_APPLICATION_ERROR(-20002, 'FechaFin debe ser mayor que FechaInicio');
    END IF;

    -- Si se proporcionó PropiedadId, verificar disponibilidad excluyendo este contrato
    IF p_PropiedadId IS NOT NULL THEN
        SELECT COUNT(*) INTO v_count
        FROM Contrato c
        WHERE c.PropiedadId = p_PropiedadId
          AND NVL(c.IsDeleted,0) = 0
          AND c.EstadoContratoId IN (1,2)
          AND c.IdContrato <> p_IdContrato
          AND NOT (c.FechaFin < p_FechaInicio OR c.FechaInicio > p_FechaFin);

        IF v_count > 0 THEN
            RAISE_APPLICATION_ERROR(-20003, 'La propiedad tiene otro contrato que se solapa');
        END IF;
    END IF;

    UPDATE Contrato
    SET
        CodigoContrato = p_CodigoContrato,
        FechaInicio = p_FechaInicio,
        FechaFin = p_FechaFin,
        FrecuenciaPago = p_FrecuenciaPago,
        DiaPago = p_DiaPago,
        DepositoGarantia = p_DepositoGarantia,
        ComisionAdministracion = p_ComisionAdministracion,
        ClausulasEspeciales = p_ClausulasEspeciales,
        FechaFirma = p_FechaFirma,
        FechaRegistro = p_FechaRegistro,
        InquilinoId = p_InquilinoId,
        PropietarioId = p_PropietarioId,
        PropiedadId = p_PropiedadId,
        TipoContratoId = p_TipoContratoId,
        EstadoContratoId = p_EstadoContratoId,
        FechaModificacion = SYSTIMESTAMP,
        UsuarioModificacion = p_ModifiedBy
    WHERE IdContrato = p_IdContrato;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END sp_Contrato_Update;
/

-- =============================================
-- 12. sp_Contrato_UpdateEstado
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Contrato_UpdateEstado(
    p_IdContrato INT,
    p_EstadoContratoId INT,
    p_Motivo VARCHAR2 DEFAULT NULL,
    p_ModifiedBy NVARCHAR2 DEFAULT NULL,
    p_OutSuccess OUT NUMBER,
    p_OutMessage OUT NVARCHAR2
) IS
    v_count INT;
BEGIN
    -- validar existencia de contrato
    SELECT COUNT(*) INTO v_count FROM Contrato WHERE IdContrato = p_IdContrato;
    IF v_count = 0 THEN
        p_OutSuccess := 0;
        p_OutMessage := 'Contrato no encontrado.';
        RETURN;
    END IF;

    -- validar existencia del estado
    SELECT COUNT(*) INTO v_count FROM EstadoContrato WHERE IdEstadoContrato = p_EstadoContratoId;
    IF v_count = 0 THEN
        p_OutSuccess := 0;
        p_OutMessage := 'Estado de contrato inválido.';
        RETURN;
    END IF;

    -- actualizar estado + auditoría
    UPDATE Contrato
    SET 
        EstadoContratoId = p_EstadoContratoId,
        FechaModificacion = SYSTIMESTAMP,
        UsuarioModificacion = NVL(p_ModifiedBy, 'system')
    WHERE IdContrato = p_IdContrato;

    p_OutSuccess := 1;
    p_OutMessage := 'OK';
EXCEPTION
    WHEN OTHERS THEN
        p_OutSuccess := 0;
        p_OutMessage := SQLERRM;
END sp_Contrato_UpdateEstado;
/

-- =============================================
-- 13. sp_Cuota_GetByContrato
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Cuota_GetByContrato(
    p_IdContrato INT,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT *
    FROM CuotasRenta
    WHERE ContratoId = p_IdContrato
    ORDER BY NumeroCuotaInt ASC, FechaVencimiento ASC;
END sp_Cuota_GetByContrato;
/

-- =============================================
-- 14. sp_Cuota_GetPaged
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Cuota_GetPaged(
    p_PageNumber INT DEFAULT 1,
    p_PageSize INT DEFAULT 20,
    p_ContratoId INT DEFAULT NULL,
    p_Estado CHAR DEFAULT NULL,
    p_cursor OUT SYS_REFCURSOR
) IS
    v_Offset INT;
BEGIN
    v_Offset := (p_PageNumber - 1) * p_PageSize;

    OPEN p_cursor FOR
    SELECT * FROM (
        SELECT *,
               ROW_NUMBER() OVER (ORDER BY FechaVencimiento DESC, NumeroCuotaInt DESC) AS RowNum
        FROM CuotasRenta
        WHERE (p_ContratoId IS NULL OR ContratoId = p_ContratoId)
          AND (p_Estado IS NULL OR Estado = p_Estado)
    )
    WHERE RowNum > v_Offset AND RowNum <= v_Offset + p_PageSize
    ORDER BY FechaVencimiento DESC;
END sp_Cuota_GetPaged;
/

-- =============================================
-- 15. sp_Cuota_MarkAsPaid
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Cuota_MarkAsPaid(
    p_CuotaId INT,
    p_MontoPagado NUMBER,
    p_FechaPago DATE,
    p_Recargos NUMBER DEFAULT 0.00
) IS
    v_MontoCuota NUMBER;
    v_MontoPagadoActual NUMBER;
    v_FechaVenc DATE;
    v_NuevoMontoPagado NUMBER;
BEGIN
    SELECT 
        Monto,
        NVL(MontoPagado,0),
        FechaVencimiento
    INTO v_MontoCuota, v_MontoPagadoActual, v_FechaVenc
    FROM CuotasRenta
    WHERE IdCuotasRenta = p_CuotaId
    FOR UPDATE;

    v_NuevoMontoPagado := v_MontoPagadoActual + p_MontoPagado;

    UPDATE CuotasRenta
    SET 
        MontoPagado = v_NuevoMontoPagado,
        FechaPago = p_FechaPago,
        Recargos = p_Recargos,
        DiasRetraso = CASE WHEN p_FechaPago > v_FechaVenc THEN (p_FechaPago - v_FechaVenc) ELSE 0 END,
        Estado = CASE WHEN v_NuevoMontoPagado >= v_MontoCuota THEN 'G' ELSE Estado END
    WHERE IdCuotasRenta = p_CuotaId;

    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20001, 'La cuota no existe.');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20002, 'Error al marcar cuota como pagada: ' || SQLERRM);
END sp_Cuota_MarkAsPaid;
/

-- =============================================
-- 16. sp_Cuotas_GenerateForContrato_Strict
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Cuotas_GenerateForContrato_Strict(
    p_IdContrato INT,
    p_MontoPorCuota NUMBER,
    p_DiaPago INT DEFAULT NULL
) IS
    v_FechaInicio DATE;
    v_FechaFin DATE;
    v_DiaDefault INT;
    v_N INT;
    v_i INT := 0;
    v_DueDate DATE;
    v_Year INT;
    v_Month INT;
    v_DayInMonth INT;
    v_NumeroCuotaTxt VARCHAR2(45);
    v_Anchor DATE;
BEGIN
    -- Validación del monto
    IF p_MontoPorCuota <= 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'MontoPorCuota debe ser mayor a 0.');
    END IF;

    -- Obtener fechas del contrato
    SELECT FechaInicio, FechaFin
    INTO v_FechaInicio, v_FechaFin
    FROM Contrato
    WHERE IdContrato = p_IdContrato;

    IF v_FechaInicio IS NULL OR v_FechaFin IS NULL THEN
        RAISE_APPLICATION_ERROR(-20002, 'Contrato no existe o no tiene fechas.');
    END IF;

    IF v_FechaFin < v_FechaInicio THEN
        RAISE_APPLICATION_ERROR(-20003, 'FechaFin no puede ser menor que FechaInicio.');
    END IF;

    -- Determinar día de vencimiento
    v_DiaDefault := CASE 
                        WHEN p_DiaPago IS NULL 
                            THEN EXTRACT(DAY FROM v_FechaInicio)
                        ELSE p_DiaPago
                    END;

    -- Calcular cantidad de cuotas
    v_N := TRUNC(MONTHS_BETWEEN(v_FechaFin, v_FechaInicio)) + 1;

    -- Generación mensual de cuotas
    WHILE v_i < v_N LOOP
        -- Mes actual
        v_Anchor := ADD_MONTHS(v_FechaInicio, v_i);

        v_Year := EXTRACT(YEAR FROM v_Anchor);
        v_Month := EXTRACT(MONTH FROM v_Anchor);
        v_DayInMonth := EXTRACT(DAY FROM LAST_DAY(v_Anchor));

        -- Ajuste del día de vencimiento si el mes tiene menos días
        IF v_DiaDefault <= v_DayInMonth THEN
            v_DueDate := TO_DATE(v_Year || '-' || v_Month || '-' || v_DiaDefault, 'YYYY-MM-DD');
        ELSE
            v_DueDate := TO_DATE(v_Year || '-' || v_Month || '-' || v_DayInMonth, 'YYYY-MM-DD');
        END IF;

        -- Convertir número a texto
        v_NumeroCuotaTxt := TO_CHAR(v_i + 1);

        -- Insertar cuota
        INSERT INTO CuotasRenta
        (
            NumeroCuota,
            NumeroCuotaInt,
            FechaVencimiento,
            Monto,
            MontoPagado,
            FechaPago,
            Estado,
            DiasRetraso,
            Recargos,
            ContratoId
        )
        VALUES
        (
            v_NumeroCuotaTxt,
            v_i + 1,
            v_DueDate,
            p_MontoPorCuota,
            0.00,
            NULL,
            'P',
            0,
            0.00,
            p_IdContrato
        );

        v_i := v_i + 1;
    END LOOP;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20004, 'Error al generar cuotas: ' || SQLERRM);
END sp_Cuotas_GenerateForContrato_Strict;
/

-- =============================================
-- 17. sp_Dashboard_GetPropertiesByType
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Dashboard_GetPropertiesByType(
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT 
        tp.IdTipoPropiedad AS TipoPropiedadId,
        tp.Nombre AS TipoPropiedadNombre,
        COUNT(p.IdPropiedad) AS Cantidad
    FROM TipoPropiedad tp
    LEFT JOIN Propiedad p 
        ON p.TipoPropiedadId = tp.IdTipoPropiedad
    GROUP BY tp.IdTipoPropiedad, tp.Nombre
    ORDER BY COUNT(p.IdPropiedad) DESC;
END sp_Dashboard_GetPropertiesByType;
/

-- =============================================
-- 18. sp_Dashboard_GetRecentProperties
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Dashboard_GetRecentProperties(
    p_Top INT DEFAULT 6,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT *
    FROM (
        SELECT
            p.IdPropiedad,
            p.DireccionExacta,
            p.TipoPropiedadId,
            tp.Nombre AS TipoPropiedadNombre,
            p.FechaRegistro,
            (
                SELECT Ruta
                FROM ImagenPropiedad pi
                WHERE pi.PropiedadId = p.IdPropiedad
                  AND (pi.Estado = 'A' OR pi.Estado IS NULL)
                  AND ROWNUM = 1
                ORDER BY pi.FechaSubida DESC
            ) AS ImagenMiniatura
        FROM Propiedad p
        LEFT JOIN TipoPropiedad tp 
            ON tp.IdTipoPropiedad = p.TipoPropiedadId
        ORDER BY p.FechaRegistro DESC
    ) WHERE ROWNUM <= p_Top;
END sp_Dashboard_GetRecentProperties;
/

-- =============================================
-- 19. sp_Inquilino_Create
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Inquilino_Create(
    p_PersonaId INT,
    p_TipoCliente VARCHAR2,
    p_UsuarioRegistro INT DEFAULT NULL,
    p_NewId OUT INT
) IS
BEGIN
    INSERT INTO Inquilino (PersonaId, TipoCliente, Estado)
    VALUES (p_PersonaId, p_TipoCliente, 'A')
    RETURNING IdInquilino INTO p_NewId;
    
    COMMIT;
END sp_Inquilino_Create;
/

-- =============================================
-- 20. sp_Inquilino_Delete
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Inquilino_Delete(
    p_IdInquilino INT
) IS
BEGIN
    UPDATE Inquilino
    SET Estado = 'I'
    WHERE IdInquilino = p_IdInquilino;
    
    COMMIT;
END sp_Inquilino_Delete;
/

-- =============================================
-- 21. sp_Inquilino_GetById
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Inquilino_GetById(
    p_IdInquilino INT,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT i.IdInquilino, i.PersonaId, i.TipoCliente, i.Estado,
           p.PrimerNombre, p.SegundoNombre, p.PrimerApellido, p.SegundoApellido,
           p.CorreoElectronico, p.Direccion, p.Ciudad, p.Departamento, p.Pais
    FROM Inquilino i
    INNER JOIN Persona p ON i.PersonaId = p.IdPersona
    WHERE i.IdInquilino = p_IdInquilino;
END sp_Inquilino_GetById;
/

-- =============================================
-- 22. sp_Inquilino_GetList
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Inquilino_GetList(
    p_q VARCHAR2 DEFAULT NULL,
    p_Page INT DEFAULT 1,
    p_PageSize INT DEFAULT 25,
    p_cursor OUT SYS_REFCURSOR,
    p_TotalRows OUT INT
) IS
    v_Offset INT;
BEGIN
    v_Offset := (p_Page - 1) * p_PageSize;

    OPEN p_cursor FOR
    SELECT * FROM (
        SELECT i.IdInquilino,
               i.PersonaId,
               i.TipoCliente,
               i.Estado,
               p.PrimerNombre,
               p.SegundoNombre,
               p.PrimerApellido,
               p.SegundoApellido,
               p.CorreoElectronico,
               p.Ciudad,
               ROW_NUMBER() OVER (ORDER BY p.PrimerNombre, p.PrimerApellido) AS RN
        FROM Inquilino i
        INNER JOIN Persona p ON i.PersonaId = p.IdPersona
        WHERE (p_q IS NULL OR p_q = '' 
               OR (p.PrimerNombre || ' ' || p.PrimerApellido) LIKE '%' || p_q || '%'
               OR p.CorreoElectronico LIKE '%' || p_q || '%')
    ) WHERE RN BETWEEN ((p_Page-1)*p_PageSize)+1 AND (p_Page*p_PageSize);

    SELECT COUNT(1) INTO p_TotalRows
    FROM Inquilino i
    INNER JOIN Persona p ON i.PersonaId = p.IdPersona
    WHERE (p_q IS NULL OR p_q = '' 
           OR (p.PrimerNombre || ' ' || p.PrimerApellido) LIKE '%' || p_q || '%'
           OR p.CorreoElectronico LIKE '%' || p_q || '%');
END sp_Inquilino_GetList;
/

-- =============================================
-- 23. sp_Inquilino_Restore
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Inquilino_Restore(
    p_IdInquilino INT
) IS
BEGIN
    UPDATE Inquilino
    SET Estado = 'A'
    WHERE IdInquilino = p_IdInquilino;
    
    COMMIT;
END sp_Inquilino_Restore;
/

-- =============================================
-- 24. sp_Inquilino_SearchByName
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Inquilino_SearchByName(
    p_q VARCHAR2,
    p_Top INT DEFAULT 20,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT *
    FROM (
        SELECT i.IdInquilino,
               p.PrimerNombre, p.PrimerApellido, p.CorreoElectronico
        FROM Inquilino i
        INNER JOIN Persona p ON i.PersonaId = p.IdPersona
        WHERE (p.PrimerNombre || ' ' || p.PrimerApellido) LIKE '%' || p_q || '%'
           OR p.CorreoElectronico LIKE '%' || p_q || '%'
        ORDER BY p.PrimerNombre, p.PrimerApellido
    ) WHERE ROWNUM <= p_Top;
END sp_Inquilino_SearchByName;
/

-- =============================================
-- 25. sp_Inquilino_Update
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Inquilino_Update(
    p_IdInquilino INT,
    p_PersonaId INT,
    p_TipoCliente VARCHAR2
) IS
BEGIN
    UPDATE Inquilino
    SET PersonaId = p_PersonaId,
        TipoCliente = p_TipoCliente
    WHERE IdInquilino = p_IdInquilino;
    
    COMMIT;
END sp_Inquilino_Update;
/

-- =============================================
-- 26. sp_Persona_Create
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Persona_Create(
    p_PrimerNombre VARCHAR2,
    p_SegundoNombre VARCHAR2,
    p_PrimerApellido VARCHAR2,
    p_SegundoApellido VARCHAR2,
    p_CorreoElectronico VARCHAR2,
    p_Direccion VARCHAR2,
    p_Pais VARCHAR2,
    p_Departamento VARCHAR2,
    p_Ciudad VARCHAR2,
    p_NewId OUT INT
) IS
BEGIN
    INSERT INTO Persona (PrimerNombre, SegundoNombre, PrimerApellido, SegundoApellido,
                         CorreoElectronico, Direccion, Pais, Departamento, Ciudad)
    VALUES (p_PrimerNombre, p_SegundoNombre, p_PrimerApellido, p_SegundoApellido,
            p_CorreoElectronico, p_Direccion, p_Pais, p_Departamento, p_Ciudad)
    RETURNING IdPersona INTO p_NewId;
    
    COMMIT;
END sp_Persona_Create;
/

-- =============================================
-- 27. sp_Persona_Update
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Persona_Update(
    p_IdPersona INT,
    p_PrimerNombre VARCHAR2,
    p_SegundoNombre VARCHAR2,
    p_PrimerApellido VARCHAR2,
    p_SegundoApellido VARCHAR2,
    p_CorreoElectronico VARCHAR2,
    p_Direccion VARCHAR2,
    p_Pais VARCHAR2,
    p_Departamento VARCHAR2,
    p_Ciudad VARCHAR2
) IS
BEGIN
    UPDATE Persona
    SET PrimerNombre = p_PrimerNombre,
        SegundoNombre = p_SegundoNombre,
        PrimerApellido = p_PrimerApellido,
        SegundoApellido = p_SegundoApellido,
        CorreoElectronico = p_CorreoElectronico,
        Direccion = p_Direccion,
        Pais = p_Pais,
        Departamento = p_Departamento,
        Ciudad = p_Ciudad
    WHERE IdPersona = p_IdPersona;
    
    COMMIT;
END sp_Persona_Update;
/

-- =============================================
-- 28. sp_Propiedad_EstaDisponible
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Propiedad_EstaDisponible(
    p_PropiedadId INT,
    p_FechaInicio DATE,
    p_FechaFin DATE,
    p_ExcludeContratoId INT DEFAULT NULL,
    p_Disponible OUT INT
) IS
    v_count INT;
BEGIN
    IF p_PropiedadId IS NULL THEN
        p_Disponible := 0;
        RETURN;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM Contrato c
    WHERE c.PropiedadId = p_PropiedadId
      AND (p_ExcludeContratoId IS NULL OR c.IdContrato <> p_ExcludeContratoId)
      AND NVL(c.IsDeleted,0) = 0
      AND NOT (c.FechaFin < p_FechaInicio OR c.FechaInicio > p_FechaFin);

    IF v_count = 0 THEN
        p_Disponible := 1;
    ELSE
        p_Disponible := 0;
    END IF;
END sp_Propiedad_EstaDisponible;
/

-- =============================================
-- 29. sp_RefreshToken_GetByToken
-- =============================================
CREATE OR REPLACE PROCEDURE sp_RefreshToken_GetByToken(
    p_Token NVARCHAR2,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT *
    FROM RefreshToken
    WHERE Token = p_Token;
END sp_RefreshToken_GetByToken;
/

-- =============================================
-- 30. sp_RefreshToken_Insert
-- =============================================
CREATE OR REPLACE PROCEDURE sp_RefreshToken_Insert(
    p_UsuarioSistemaId INT DEFAULT NULL,
    p_Token NVARCHAR2,
    p_ExpiresAt TIMESTAMP,
    p_CreatedByIp NVARCHAR2,
    p_NewId OUT INT
) IS
BEGIN
    INSERT INTO RefreshToken (UsuarioSistemaId, Token, ExpiresAt, CreatedByIp)
    VALUES (p_UsuarioSistemaId, p_Token, p_ExpiresAt, p_CreatedByIp)
    RETURNING IdRefreshToken INTO p_NewId;
    
    COMMIT;
END sp_RefreshToken_Insert;
/

-- =============================================
-- 31. sp_RefreshToken_Revoke
-- =============================================
CREATE OR REPLACE PROCEDURE sp_RefreshToken_Revoke(
    p_Token NVARCHAR2,
    p_RevokedByIp NVARCHAR2,
    p_ReplacedByToken NVARCHAR2 DEFAULT NULL
) IS
BEGIN
    UPDATE RefreshToken
    SET 
        RevokedAt = SYSTIMESTAMP,
        RevokedByIp = p_RevokedByIp,
        ReplacedByToken = p_ReplacedByToken
    WHERE Token = p_Token;
    
    COMMIT;
END sp_RefreshToken_Revoke;
/

-- =============================================
-- 32. sp_Report_ContratosPorVencer
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Report_ContratosPorVencer(
    p_DiasAhead INT DEFAULT 30,
    p_cursor OUT SYS_REFCURSOR
) IS
    v_Hoy DATE := TRUNC(SYSDATE);
BEGIN
    OPEN p_cursor FOR
    SELECT 
        c.IdContrato,
        c.CodigoContrato,
        c.PropiedadId,
        c.InquilinoId,
        c.PropietarioId,
        c.FechaInicio,
        c.FechaFin,
        (c.FechaFin - v_Hoy) AS DiasRestantes
    FROM Contrato c
    WHERE c.FechaFin BETWEEN v_Hoy AND v_Hoy + p_DiasAhead
      AND NVL(c.IsDeleted,0) = 0
    ORDER BY c.FechaFin;
END sp_Report_ContratosPorVencer;
/

-- =============================================
-- 33. sp_Report_IngresosUltimos6Meses
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Report_IngresosUltimos6Meses(
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    WITH Months AS (
        SELECT 0 AS Offset FROM DUAL UNION ALL
        SELECT 1 FROM DUAL UNION ALL
        SELECT 2 FROM DUAL UNION ALL
        SELECT 3 FROM DUAL UNION ALL
        SELECT 4 FROM DUAL UNION ALL
        SELECT 5 FROM DUAL
    )
    SELECT
        EXTRACT(MONTH FROM ADD_MONTHS(SYSDATE, -m.Offset)) AS Mes,
        EXTRACT(YEAR FROM ADD_MONTHS(SYSDATE, -m.Offset)) AS Año,
        NVL(SUM(t.MontoTotal),0) AS TotalIngresos
    FROM Months m
    LEFT JOIN Transacciones t
       ON EXTRACT(MONTH FROM t.FechaTransaccion) = EXTRACT(MONTH FROM ADD_MONTHS(SYSDATE, -m.Offset))
       AND EXTRACT(YEAR FROM t.FechaTransaccion) = EXTRACT(YEAR FROM ADD_MONTHS(SYSDATE, -m.Offset))
       AND NVL(t.Estado,'') <> 'A'
    GROUP BY m.Offset
    ORDER BY Año DESC, Mes DESC;
END sp_Report_IngresosUltimos6Meses;
/

-- =============================================
-- 34. sp_Report_KPIsGenerales
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Report_KPIsGenerales(
    p_cursor OUT SYS_REFCURSOR
) IS
    v_Hoy DATE := TRUNC(SYSDATE);
    v_TotalPropiedades INT;
    v_PropiedadesRentadas INT;
    v_PropiedadesDisponibles INT;
    v_IngresosMesActual NUMBER;
    v_PagosPendientes INT;
    v_CuotasAtrasadasCount INT;
BEGIN
    SELECT COUNT(*) INTO v_TotalPropiedades FROM Propiedad;

    SELECT COUNT(DISTINCT c.PropiedadId) INTO v_PropiedadesRentadas
    FROM Contrato c
    WHERE v_Hoy BETWEEN c.FechaInicio AND c.FechaFin
      AND NVL(c.IsDeleted,0) = 0;

    v_PropiedadesDisponibles := v_TotalPropiedades - v_PropiedadesRentadas;

    SELECT NVL(SUM(MontoTotal),0) INTO v_IngresosMesActual
    FROM Transacciones
    WHERE EXTRACT(MONTH FROM FechaTransaccion) = EXTRACT(MONTH FROM SYSDATE)
      AND EXTRACT(YEAR FROM FechaTransaccion) = EXTRACT(YEAR FROM SYSDATE)
      AND NVL(Estado,'') <> 'A';

    SELECT COUNT(*) INTO v_PagosPendientes
    FROM CuotasRenta
    WHERE (Monto - NVL(MontoPagado,0)) > 0
       OR Estado = 'P';

    SELECT COUNT(*) INTO v_CuotasAtrasadasCount
    FROM CuotasRenta
    WHERE (Monto - NVL(MontoPagado,0)) > 0
      AND FechaPago < v_Hoy;

    OPEN p_cursor FOR
    SELECT 
        v_TotalPropiedades AS TotalPropiedades,
        v_PropiedadesRentadas AS PropiedadesRentadas,
        v_PropiedadesDisponibles AS PropiedadesDisponibles,
        NVL(v_IngresosMesActual,0) AS IngresosMesActual,
        v_PagosPendientes AS PagosPendientes,
        v_CuotasAtrasadasCount AS CuotasAtrasadasCount
    FROM DUAL;
END sp_Report_KPIsGenerales;
/

-- =============================================
-- 35. sp_Report_PagosAtrasados
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Report_PagosAtrasados(
    p_cursor OUT SYS_REFCURSOR
) IS
    v_Hoy DATE := TRUNC(SYSDATE);
BEGIN
    OPEN p_cursor FOR
    SELECT 
        cr.IdCuotasRenta AS IdCuota,
        cr.ContratoId,
        cr.NumeroCuota,
        cr.FechaVencimiento AS FechaCuota,
        cr.Monto AS MontoCuota,
        NVL(cr.MontoPagado,0) AS MontoPagado,
        (cr.Monto - NVL(cr.MontoPagado,0)) AS SaldoPendiente,
        (v_Hoy - cr.FechaVencimiento) AS DiasAtraso
    FROM CuotasRenta cr
    WHERE cr.FechaVencimiento < v_Hoy
      AND (cr.Monto - NVL(cr.MontoPagado,0)) > 0
      AND NVL(cr.IsDeleted,0) = 0
    ORDER BY cr.FechaVencimiento;
END sp_Report_PagosAtrasados;
/

-- =============================================
-- 36. sp_Report_PagosPendientes
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Report_PagosPendientes(
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT 
        cr.IdCuotasRenta AS IdCuota,
        cr.ContratoId,
        cr.NumeroCuota,
        cr.FechaVencimiento AS Fecha,
        cr.Monto AS MontoCuota,
        NVL(cr.MontoPagado,0) AS MontoPagado,
        (cr.Monto - NVL(cr.MontoPagado,0)) AS SaldoPendiente
    FROM CuotasRenta cr
    WHERE (cr.Monto - NVL(cr.MontoPagado,0)) > 0
       OR cr.Estado = 'P'
    ORDER BY cr.FechaVencimiento;
END sp_Report_PagosPendientes;
/

-- =============================================
-- 37. sp_Search_Contrato
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Search_Contrato(
    p_SearchText NVARCHAR2,
    p_Top INT DEFAULT 20,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    IF p_SearchText IS NULL OR TRIM(p_SearchText) = '' THEN
        OPEN p_cursor FOR
        SELECT *
        FROM (
            SELECT
                c.IdContrato AS Id,
                NVL(c.CodigoContrato,'') AS Title,
                NVL(c.CodigoContrato,'') AS Snippet,
                'contrato' AS Entity
            FROM Contrato c
            ORDER BY c.IdContrato DESC
        ) WHERE ROWNUM <= p_Top;
        RETURN;
    END IF;

    OPEN p_cursor FOR
    SELECT *
    FROM (
        SELECT
            c.IdContrato AS Id,
            NVL(c.CodigoContrato,'') AS Title,
            NVL(c.CodigoContrato,'') AS Snippet,
            'contrato' AS Entity
        FROM Contrato c
        WHERE NVL(c.CodigoContrato,'') LIKE '%' || p_SearchText || '%'
           OR NVL(c.ClausulasEspeciales,'') LIKE '%' || p_SearchText || '%'
        ORDER BY c.IdContrato DESC
    ) WHERE ROWNUM <= p_Top;
END sp_Search_Contrato;
/

-- =============================================
-- 38. sp_Search_Inquilino
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Search_Inquilino(
    p_SearchText NVARCHAR2,
    p_Top INT DEFAULT 20,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    IF p_SearchText IS NULL OR TRIM(p_SearchText) = '' THEN
        OPEN p_cursor FOR
        SELECT *
        FROM (
            SELECT
                i.IdInquilino AS Id,
                RTRIM(NVL(pe.PrimerNombre,'') || ' ' || NVL(pe.PrimerApellido,'')) AS Title,
                RTRIM(NVL(pe.PrimerNombre,'') || ' ' || NVL(pe.PrimerApellido,'')) AS Snippet,
                'inquilino' AS Entity
            FROM Inquilino i
            LEFT JOIN Persona pe ON i.PersonaId = pe.IdPersona
            ORDER BY i.IdInquilino DESC
        ) WHERE ROWNUM <= p_Top;
        RETURN;
    END IF;

    OPEN p_cursor FOR
    SELECT *
    FROM (
        SELECT
            i.IdInquilino AS Id,
            RTRIM(NVL(pe.PrimerNombre,'') || ' ' || NVL(pe.PrimerApellido,'')) AS Title,
            RTRIM(NVL(pe.PrimerNombre,'') || ' ' || NVL(pe.PrimerApellido,'')) AS Snippet,
            'inquilino' AS Entity
        FROM Inquilino i
        LEFT JOIN Persona pe ON i.PersonaId = pe.IdPersona
        WHERE NVL(pe.PrimerNombre,'') LIKE '%' || p_SearchText || '%'
           OR NVL(pe.SegundoNombre,'') LIKE '%' || p_SearchText || '%'
           OR NVL(pe.PrimerApellido,'') LIKE '%' || p_SearchText || '%'
           OR NVL(pe.SegundoApellido,'') LIKE '%' || p_SearchText || '%'
           OR NVL(pe.CorreoElectronico,'') LIKE '%' || p_SearchText || '%'
        ORDER BY i.IdInquilino DESC
    ) WHERE ROWNUM <= p_Top;
END sp_Search_Inquilino;
/

-- =============================================
-- 39. sp_Search_Propiedad
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Search_Propiedad(
    p_SearchText NVARCHAR2,
    p_Top INT DEFAULT 20,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    IF p_SearchText IS NULL OR TRIM(p_SearchText) = '' THEN
        OPEN p_cursor FOR
        SELECT *
        FROM (
            SELECT
                p.IdPropiedad AS Id,
                NVL(p.DireccionExacta,'') AS Title,
                NVL(p.DireccionExacta,'') AS Snippet,
                'propiedad' AS Entity
            FROM Propiedad p
            ORDER BY p.IdPropiedad DESC
        ) WHERE ROWNUM <= p_Top;
        RETURN;
    END IF;

    OPEN p_cursor FOR
    SELECT *
    FROM (
        SELECT
            p.IdPropiedad AS Id,
            NVL(p.DireccionExacta,'') AS Title,
            NVL(p.DireccionExacta,'') AS Snippet,
            'propiedad' AS Entity
        FROM Propiedad p
        WHERE NVL(p.DireccionExacta,'') LIKE '%' || p_SearchText || '%'
           OR NVL(p.Descripcion,'') LIKE '%' || p_SearchText || '%'
        ORDER BY p.IdPropiedad DESC
    ) WHERE ROWNUM <= p_Top;
END sp_Search_Propiedad;
/

-- =============================================
-- 40. sp_Search_Propietario
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Search_Propietario(
    p_SearchText NVARCHAR2,
    p_Top INT DEFAULT 20,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    IF p_SearchText IS NULL OR TRIM(p_SearchText) = '' THEN
        OPEN p_cursor FOR
        SELECT *
        FROM (
            SELECT
                pr.IdPropietario AS Id,
                RTRIM(NVL(pe.PrimerNombre,'') || ' ' || NVL(pe.PrimerApellido,'')) AS Title,
                RTRIM(NVL(pe.PrimerNombre,'') || ' ' || NVL(pe.PrimerApellido,'')) AS Snippet,
                'propietario' AS Entity
            FROM Propietario pr
            LEFT JOIN Persona pe ON pr.PersonaId = pe.IdPersona
            ORDER BY pr.IdPropietario DESC
        ) WHERE ROWNUM <= p_Top;
        RETURN;
    END IF;

    OPEN p_cursor FOR
    SELECT *
    FROM (
        SELECT
            pr.IdPropietario AS Id,
            RTRIM(NVL(pe.PrimerNombre,'') || ' ' || NVL(pe.PrimerApellido,'')) AS Title,
            RTRIM(NVL(pe.PrimerNombre,'') || ' ' || NVL(pe.PrimerApellido,'')) AS Snippet,
            'propietario' AS Entity
        FROM Propietario pr
        LEFT JOIN Persona pe ON pr.PersonaId = pe.IdPersona
        WHERE NVL(pe.PrimerNombre,'') LIKE '%' || p_SearchText || '%'
           OR NVL(pe.SegundoNombre,'') LIKE '%' || p_SearchText || '%'
           OR NVL(pe.PrimerApellido,'') LIKE '%' || p_SearchText || '%'
           OR NVL(pe.SegundoApellido,'') LIKE '%' || p_SearchText || '%'
           OR NVL(pe.CorreoElectronico,'') LIKE '%' || p_SearchText || '%'
        ORDER BY pr.IdPropietario DESC
    ) WHERE ROWNUM <= p_Top;
END sp_Search_Propietario;
/

-- =============================================
-- 41. sp_Transaccion_Create
-- =============================================
-- Primero crear los tipos necesarios
CREATE OR REPLACE TYPE TransaccionDetalleTvp AS OBJECT (
    IdCuota INT,
    MontoAplicado NUMBER,
    Recargo NUMBER
);
/

CREATE OR REPLACE TYPE TransaccionDetalleTvpTable AS TABLE OF TransaccionDetalleTvp;
/

CREATE OR REPLACE TYPE TransaccionMetodoPagoTvp AS OBJECT (
    MetodoPagoId INT,
    Monto NUMBER,
    Moneda VARCHAR2(10)
);
/

CREATE OR REPLACE TYPE TransaccionMetodoPagoTvpTable AS TABLE OF TransaccionMetodoPagoTvp;
/

CREATE OR REPLACE PROCEDURE sp_Transaccion_Create(
    p_FechaTransaccion DATE DEFAULT NULL,
    p_FechaRegistro DATE DEFAULT NULL,
    p_Referencia VARCHAR2 DEFAULT NULL,
    p_Descripcion VARCHAR2 DEFAULT NULL,
    p_Estado VARCHAR2 DEFAULT 'A',
    p_RutaComprobante VARCHAR2 DEFAULT NULL,
    p_ContratoId INT,
    p_MontoTotal NUMBER,
    p_Detalles IN TransaccionDetalleTvpTable,
    p_MetodosPago IN TransaccionMetodoPagoTvpTable,
    p_IdTransacciones OUT INT
) IS
    v_PropietarioIdDerived INT;
    v_SumMetodos NUMBER;
    v_SumDetalles NUMBER;
    v_NewId INT;
    v_SaldoPendiente NUMBER;
    
    CURSOR cur_detalles IS
        SELECT IdCuota, MontoAplicado, NVL(Recargo,0) as Recargo
        FROM TABLE(p_Detalles);
        
    CURSOR cur_metodos IS
        SELECT MetodoPagoId, Monto, Moneda
        FROM TABLE(p_MetodosPago);
BEGIN
    -- Verifico contrato y propietario
    SELECT PropietarioId INTO v_PropietarioIdDerived
    FROM Contrato
    WHERE IdContrato = p_ContratoId;

    -- Validar MetodosPago enviados existen
    FOR rec IN cur_metodos LOOP
        DECLARE
            v_count INT;
        BEGIN
            SELECT COUNT(*) INTO v_count FROM MetodosPago WHERE IdMetodosPago = rec.MetodoPagoId;
            IF v_count = 0 THEN
                RAISE_APPLICATION_ERROR(-20001, 'Uno o más MetodoPagoId no existen en MetodosPago.');
            END IF;
        END;
    END LOOP;

    -- Calcular sumas
    SELECT SUM(Monto) INTO v_SumMetodos FROM TABLE(p_MetodosPago);
    SELECT SUM(MontoAplicado + NVL(Recargo,0)) INTO v_SumDetalles FROM TABLE(p_Detalles);

    IF ROUND(v_SumMetodos,2) <> ROUND(p_MontoTotal,2) THEN
        RAISE_APPLICATION_ERROR(-20002, 'La suma de MetodosPago no coincide con @MontoTotal.');
    END IF;

    IF ROUND(v_SumDetalles,2) <> ROUND(p_MontoTotal,2) THEN
        RAISE_APPLICATION_ERROR(-20003, 'La suma de Detalles no coincide con @MontoTotal.');
    END IF;

    -- Insert header
    INSERT INTO Transacciones
    (
        FechaTransaccion, FechaRegistro, Referencia, Descripcion,
        Estado, RutaComprobante, ContratoId, PropietarioId, MontoTotal
    )
    VALUES
    (
        NVL(p_FechaTransaccion, TRUNC(SYSTIMESTAMP)),
        NVL(p_FechaRegistro, TRUNC(SYSTIMESTAMP)),
        p_Referencia, p_Descripcion,
        p_Estado, p_RutaComprobante, p_ContratoId, v_PropietarioIdDerived, p_MontoTotal
    )
    RETURNING IdTransacciones INTO v_NewId;

    -- Insertar detalles
    FOR rec IN cur_detalles LOOP
        INSERT INTO TransaccionesDetalle (IdTransacciones, IdCuota, MontoAplicado, Recargo, FechaAplicado)
        VALUES (v_NewId, rec.IdCuota, rec.MontoAplicado, rec.Recargo, SYSTIMESTAMP);
        
        -- Validar cuota
        SELECT NVL(Monto,0) - NVL(MontoPagado,0) INTO v_SaldoPendiente
        FROM CuotasRenta WHERE IdCuotasRenta = rec.IdCuota;
        
        IF v_SaldoPendiente <= 0 THEN
            RAISE_APPLICATION_ERROR(-20004, 'La cuota ya está pagada.');
        END IF;
        
        IF rec.MontoAplicado > v_SaldoPendiente THEN
            RAISE_APPLICATION_ERROR(-20005, 'El monto aplicado excede el saldo pendiente.');
        END IF;
        
        -- Actualizar cuota
        UPDATE CuotasRenta
        SET MontoPagado = NVL(MontoPagado,0) + rec.MontoAplicado,
            Recargos = NVL(Recargos,0) + rec.Recargo,
            FechaPago = CASE WHEN (NVL(MontoPagado,0) + rec.MontoAplicado) >= Monto THEN TRUNC(SYSTIMESTAMP) ELSE FechaPago END,
            Estado = CASE 
                        WHEN (NVL(MontoPagado,0) + rec.MontoAplicado) >= Monto THEN 'A'
                        ELSE NVL(Estado, 'P')
                     END
        WHERE IdCuotasRenta = rec.IdCuota;
    END LOOP;

    -- Insertar métodos de pago
    FOR rec IN cur_metodos LOOP
        INSERT INTO TransaccionesMetodosPago (TransaccionesId, MetodosPagoId, Monto, Moneda)
        VALUES (v_NewId, rec.MetodoPagoId, rec.Monto, rec.Moneda);
    END LOOP;

    COMMIT;
    p_IdTransacciones := v_NewId;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20006, 'Contrato no encontrado o sin propietario asociado.');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END sp_Transaccion_Create;
/

-- =============================================
-- 42. sp_Transaccion_GetById
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Transaccion_GetById(
    p_IdTransacciones INT,
    p_cursor1 OUT SYS_REFCURSOR,
    p_cursor2 OUT SYS_REFCURSOR,
    p_cursor3 OUT SYS_REFCURSOR
) IS
BEGIN
    -- Header
    OPEN p_cursor1 FOR
    SELECT
        t.IdTransacciones,
        t.FechaTransaccion,
        t.FechaRegistro,
        t.Referencia,
        t.Descripcion,
        t.Estado,
        t.RutaComprobante,
        t.ContratoId,
        t.PropietarioId,
        t.MontoTotal
    FROM Transacciones t
    WHERE t.IdTransacciones = p_IdTransacciones;

    -- Detalles
    OPEN p_cursor2 FOR
    SELECT
        td.IdCuota,
        td.MontoAplicado,
        td.Recargo,
        td.FechaAplicado
    FROM TransaccionesDetalle td
    WHERE td.IdTransacciones = p_IdTransacciones
    ORDER BY td.FechaAplicado, td.IdTransaccionDetalle;

    -- Métodos de pago
    OPEN p_cursor3 FOR
    SELECT
        tmp.MetodosPagoId,
        tmp.Monto,
        tmp.Moneda
    FROM TransaccionesMetodosPago tmp
    WHERE tmp.TransaccionesId = p_IdTransacciones;
END sp_Transaccion_GetById;
/

-- =============================================
-- 43. sp_Transaccion_GetPaged
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Transaccion_GetPaged(
    p_PropietarioId INT DEFAULT NULL,
    p_ContratoId INT DEFAULT NULL,
    p_DateFrom DATE DEFAULT NULL,
    p_DateTo DATE DEFAULT NULL,
    p_Estado NVARCHAR2 DEFAULT NULL,
    p_SearchText NVARCHAR2 DEFAULT NULL,
    p_PageNumber INT DEFAULT 1,
    p_PageSize INT DEFAULT 20,
    p_SortBy NVARCHAR2 DEFAULT 'Fecha',
    p_SortDir NVARCHAR2 DEFAULT 'DESC',
    p_cursor OUT SYS_REFCURSOR
) IS
    v_Offset INT;
    v_SortPhysical VARCHAR2(50);
    v_Sql VARCHAR2(4000);
BEGIN
    -- Paging defaults
    IF p_PageNumber < 1 THEN p_PageNumber := 1; END IF;
    IF p_PageSize < 1 THEN p_PageSize := 20; END IF;
    v_Offset := (p_PageNumber - 1) * p_PageSize;

    -- Normalize sort inputs
    v_SortPhysical := CASE p_SortBy
        WHEN 'TransaccionId' THEN 'IdTransacciones'
        WHEN 'Fecha' THEN 'FechaTransaccion'
        WHEN 'MontoTotal' THEN 'MontoTotal'
        WHEN 'Estado' THEN 'Estado'
        WHEN 'Referencia' THEN 'Referencia'
        ELSE 'FechaTransaccion'
    END;

    OPEN p_cursor FOR
    SELECT *
    FROM (
        SELECT
            t.IdTransacciones AS TransaccionId,
            t.ContratoId,
            t.PropietarioId,
            t.FechaTransaccion AS Fecha,
            t.MontoTotal,
            t.Estado,
            t.Referencia,
            t.Descripcion,
            COUNT(1) OVER() AS TotalCount,
            ROW_NUMBER() OVER (ORDER BY 
                CASE WHEN p_SortDir = 'ASC' THEN 
                    CASE v_SortPhysical
                        WHEN 'IdTransacciones' THEN t.IdTransacciones
                        WHEN 'FechaTransaccion' THEN t.FechaTransaccion
                        WHEN 'MontoTotal' THEN t.MontoTotal
                        WHEN 'Estado' THEN t.Estado
                        WHEN 'Referencia' THEN t.Referencia
                    END
                END ASC,
                CASE WHEN p_SortDir = 'DESC' THEN 
                    CASE v_SortPhysical
                        WHEN 'IdTransacciones' THEN t.IdTransacciones
                        WHEN 'FechaTransaccion' THEN t.FechaTransaccion
                        WHEN 'MontoTotal' THEN t.MontoTotal
                        WHEN 'Estado' THEN t.Estado
                        WHEN 'Referencia' THEN t.Referencia
                    END
                END DESC
            ) AS RowNum
        FROM Transacciones t
        WHERE (p_PropietarioId IS NULL OR t.PropietarioId = p_PropietarioId)
          AND (p_ContratoId IS NULL OR t.ContratoId = p_ContratoId)
          AND (p_DateFrom IS NULL OR t.FechaTransaccion >= p_DateFrom)
          AND (p_DateTo IS NULL OR t.FechaTransaccion <= p_DateTo)
          AND (p_Estado IS NULL OR t.Estado = p_Estado)
          AND (p_SearchText IS NULL OR
               t.Referencia LIKE '%' || p_SearchText || '%' OR
               t.Descripcion LIKE '%' || p_SearchText || '%')
    )
    WHERE RowNum > v_Offset AND RowNum <= v_Offset + p_PageSize
    ORDER BY RowNum;
END sp_Transaccion_GetPaged;
/

-- =============================================
-- 44. sp_Transaccion_ValidateDetails
-- =============================================
CREATE OR REPLACE PROCEDURE sp_Transaccion_ValidateDetails(
    p_Detalles IN TransaccionDetalleTvpTable,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT
        d.IdCuota,
        d.MontoAplicado,
        NVL(c.Monto,0) AS MontoOriginal,
        NVL(c.MontoPagado,0) AS MontoPagadoActual,
        NVL(c.Monto,0) - NVL(c.MontoPagado,0) AS SaldoPendiente,
        CASE WHEN d.MontoAplicado > (NVL(c.Monto,0) - NVL(c.MontoPagado,0)) THEN 1 ELSE 0 END AS ExcedeSaldo
    FROM TABLE(p_Detalles) d
    LEFT JOIN CuotasRenta c ON c.IdCuotasRenta = d.IdCuota;
END sp_Transaccion_ValidateDetails;
/

-- =============================================
-- 45. usp_ImagenPropiedad_Delete
-- =============================================
CREATE OR REPLACE PROCEDURE usp_ImagenPropiedad_Delete(
    p_IdImagenPropiedad INT,
    p_RowsAffected OUT INT
) IS
BEGIN
    UPDATE ImagenPropiedad
    SET Estado = 'I'
    WHERE IdImagenPropiedad = p_IdImagenPropiedad AND (Estado IS NULL OR Estado <> 'I');
    
    p_RowsAffected := SQL%ROWCOUNT;
    COMMIT;
END usp_ImagenPropiedad_Delete;
/

-- =============================================
-- 46. usp_ImagenPropiedad_GetByPropiedad
-- =============================================
CREATE OR REPLACE PROCEDURE usp_ImagenPropiedad_GetByPropiedad(
    p_PropiedadId INT,
    p_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_cursor FOR
    SELECT IdImagenPropiedad, NombreArchivo, Ruta, FechaSubida, PropiedadId, Estado
    FROM ImagenPropiedad
    WHERE PropiedadId = p_PropiedadId AND (Estado IS NULL OR Estado = 'A')
    ORDER BY IdImagenPropiedad;
END usp_ImagenPropiedad_GetByPropiedad;
/

-- =============================================
-- 47. usp_ImagenPropiedad_Insert
-- =============================================
CREATE OR REPLACE PROCEDURE usp_ImagenPropiedad_Insert(
    p_PropiedadId INT,
    p_NombreArchivo VARCHAR2,
    p_Ruta VARCHAR2,
    p_IdImagenPropiedad OUT INT
) IS
BEGIN
    INSERT INTO ImagenPropiedad (NombreArchivo, Ruta, FechaSubida, PropiedadId, Estado)
    VALUES (p_NombreArchivo, p_Ruta, SYSDATE, p_PropiedadId, 'A')
    RETURNING IdImagenPropiedad INTO p_IdImagenPropiedad;
    
    COMMIT;
END usp_ImagenPropiedad_Insert;
/

