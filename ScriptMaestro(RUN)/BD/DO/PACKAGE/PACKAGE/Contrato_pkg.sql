CREATE OR REPLACE PACKAGE Contrato_pkg IS
    
    -- Tipos para manejo de colecciones
    TYPE r_contrato_detail IS RECORD (
        IdContrato INT,
        CodigoContrato VARCHAR2(45),
        FechaInicio DATE,
        FechaFin DATE,
        InquilinoNombre VARCHAR2(400),
        PropietarioNombre VARCHAR2(400),
        PropiedadDireccion VARCHAR2(400)
    );
    
    TYPE t_contrato_detail IS TABLE OF r_contrato_detail;
    
    -- Procedimientos de Contrato
    PROCEDURE CheckAvailability(
        p_PropiedadId INT,
        p_FechaInicio DATE,
        p_FechaFin DATE,
        p_ExcludeContratoId INT DEFAULT NULL,
        p_IsAvailable OUT INT
    );
    
    PROCEDURE CreateContrato(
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
    );
    
    PROCEDURE GetContratoById(
        p_IdContrato INT,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetContratosPaged(
        p_Page INT DEFAULT 1,
        p_PageSize INT DEFAULT 20,
        p_Search NVARCHAR2 DEFAULT NULL,
        p_EstadoContratoId INT DEFAULT NULL,
        p_PropiedadId INT DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR,
        p_TotalRows OUT INT
    );
    
    PROCEDURE UpdateContrato(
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
    );
    
    PROCEDURE UpdateEstadoContrato(
        p_IdContrato INT,
        p_EstadoContratoId INT,
        p_Motivo VARCHAR2 DEFAULT NULL,
        p_ModifiedBy NVARCHAR2 DEFAULT NULL,
        p_OutSuccess OUT NUMBER,
        p_OutMessage OUT NVARCHAR2
    );
    
    -- Procedimientos de Cuotas
    PROCEDURE GetCuotasPendientes(
        p_ContratoId INT,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetCuotasByContrato(
        p_IdContrato INT,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetCuotasPaged(
        p_PageNumber INT DEFAULT 1,
        p_PageSize INT DEFAULT 20,
        p_ContratoId INT DEFAULT NULL,
        p_Estado CHAR DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE MarcarCuotaPagada(
        p_CuotaId INT,
        p_MontoPagado NUMBER,
        p_FechaPago DATE,
        p_Recargos NUMBER DEFAULT 0.00
    );
    
    PROCEDURE GenerarCuotasContrato(
        p_IdContrato INT,
        p_MontoPorCuota NUMBER,
        p_DiaPago INT DEFAULT NULL
    );
    
END Contrato_pkg;
/

CREATE OR REPLACE PACKAGE BODY Contrato_pkg IS

    PROCEDURE CheckAvailability(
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

        p_IsAvailable := CASE WHEN v_count = 0 THEN 1 ELSE 0 END;
    END CheckAvailability;

    PROCEDURE CreateContrato(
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
    END CreateContrato;

    PROCEDURE GetContratoById(
        p_IdContrato INT,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
        SELECT
            c.*,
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
    END GetContratoById;

    PROCEDURE GetContratosPaged(
        p_Page INT DEFAULT 1,
        p_PageSize INT DEFAULT 20,
        p_Search NVARCHAR2 DEFAULT NULL,
        p_EstadoContratoId INT DEFAULT NULL,
        p_PropiedadId INT DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR,
        p_TotalRows OUT INT
    ) IS
        v_Offset INT := (p_Page - 1) * p_PageSize;
    BEGIN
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
    END GetContratosPaged;

    PROCEDURE UpdateContrato(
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
    END UpdateContrato;

    PROCEDURE UpdateEstadoContrato(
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
    END UpdateEstadoContrato;

    -- Procedimientos de Cuotas
    PROCEDURE GetCuotasPendientes(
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
    END GetCuotasPendientes;

    PROCEDURE GetCuotasByContrato(
        p_IdContrato INT,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
        SELECT *
        FROM CuotasRenta
        WHERE ContratoId = p_IdContrato
        ORDER BY NumeroCuotaInt ASC, FechaVencimiento ASC;
    END GetCuotasByContrato;

    PROCEDURE GetCuotasPaged(
        p_PageNumber INT DEFAULT 1,
        p_PageSize INT DEFAULT 20,
        p_ContratoId INT DEFAULT NULL,
        p_Estado CHAR DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR
    ) IS
        v_Offset INT := (p_PageNumber - 1) * p_PageSize;
    BEGIN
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
    END GetCuotasPaged;

    PROCEDURE MarcarCuotaPagada(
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
        SELECT Monto, NVL(MontoPagado,0), FechaVencimiento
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
            RAISE;
    END MarcarCuotaPagada;

    PROCEDURE GenerarCuotasContrato(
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

        IF v_FechaFin < v_FechaInicio THEN
            RAISE_APPLICATION_ERROR(-20002, 'FechaFin no puede ser menor que FechaInicio.');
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
            v_Anchor := ADD_MONTHS(v_FechaInicio, v_i);
            v_Year := EXTRACT(YEAR FROM v_Anchor);
            v_Month := EXTRACT(MONTH FROM v_Anchor);
            v_DayInMonth := EXTRACT(DAY FROM LAST_DAY(v_Anchor));

            IF v_DiaDefault <= v_DayInMonth THEN
                v_DueDate := TO_DATE(v_Year || '-' || v_Month || '-' || v_DiaDefault, 'YYYY-MM-DD');
            ELSE
                v_DueDate := TO_DATE(v_Year || '-' || v_Month || '-' || v_DayInMonth, 'YYYY-MM-DD');
            END IF;

            v_NumeroCuotaTxt := TO_CHAR(v_i + 1);

            INSERT INTO CuotasRenta
            (NumeroCuota, NumeroCuotaInt, FechaVencimiento, Monto,
             MontoPagado, FechaPago, Estado, DiasRetraso, Recargos, ContratoId)
            VALUES
            (v_NumeroCuotaTxt, v_i + 1, v_DueDate, p_MontoPorCuota,
             0.00, NULL, 'P', 0, 0.00, p_IdContrato);

            v_i := v_i + 1;
        END LOOP;

        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20003, 'Contrato no existe.');
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END GenerarCuotasContrato;

END Contrato_pkg;
/