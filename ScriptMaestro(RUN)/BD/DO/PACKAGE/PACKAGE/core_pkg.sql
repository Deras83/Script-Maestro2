CREATE OR REPLACE PACKAGE Core_pkg IS

    -- Reportes
    PROCEDURE sp_Report_KPIsGenerales(
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE sp_Report_ContratosPorVencer(
        p_DiasAhead INT DEFAULT 30,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE sp_Report_PagosPendientes(
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE sp_Report_PagosAtrasados(
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE sp_Report_IngresosUltimos6Meses(
        p_cursor OUT SYS_REFCURSOR
    );
    
    -- Búsqueda global
    PROCEDURE sp_Search_Propiedad(
        p_SearchText NVARCHAR2,
        p_Top INT DEFAULT 20,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE sp_Search_Propietario(
        p_SearchText NVARCHAR2,
        p_Top INT DEFAULT 20,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE sp_Search_Inquilino(
        p_SearchText NVARCHAR2,
        p_Top INT DEFAULT 20,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE sp_Search_Contrato(
        p_SearchText NVARCHAR2,
        p_Top INT DEFAULT 20,
        p_cursor OUT SYS_REFCURSOR
    );
    
    -- Refresh Tokens
    PROCEDURE sp_RefreshToken_GetByToken(
        p_Token NVARCHAR2,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE sp_RefreshToken_Insert(
        p_UsuarioSistemaId INT DEFAULT NULL,
        p_Token NVARCHAR2,
        p_ExpiresAt TIMESTAMP,
        p_CreatedByIp NVARCHAR2,
        p_NewId OUT INT
    );
    
    PROCEDURE sp_RefreshToken_Revoke(
        p_Token NVARCHAR2,
        p_RevokedByIp NVARCHAR2,
        p_ReplacedByToken NVARCHAR2 DEFAULT NULL
    );
    
    -- Transacciones
    PROCEDURE sp_Transaccion_GetById(
        p_IdTransacciones INT,
        p_cursor1 OUT SYS_REFCURSOR,
        p_cursor2 OUT SYS_REFCURSOR,
        p_cursor3 OUT SYS_REFCURSOR
    );
    
    PROCEDURE sp_Transaccion_GetPaged(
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
    );
    
    -- Usuarios Sistema
    PROCEDURE usp_UsuarioSistema_Create(
        p_NombreUsuario VARCHAR2,
        p_CorreoElectronico VARCHAR2,
        p_PasswordHash VARCHAR2,
        p_PrimerNombre VARCHAR2 DEFAULT NULL,
        p_SegundoNombre VARCHAR2 DEFAULT NULL,
        p_PrimerApellido VARCHAR2 DEFAULT NULL,
        p_SegundoApellido VARCHAR2 DEFAULT NULL,
        p_FechaRegistro DATE DEFAULT NULL,
        p_Estado VARCHAR2 DEFAULT 'A',
        p_RolesSistemaId INT DEFAULT NULL,
        p_NewId OUT INT
    );
    
    PROCEDURE usp_UsuarioSistema_Update(
        p_IdUsuarioSistema INT,
        p_NombreUsuario VARCHAR2 DEFAULT NULL,
        p_CorreoElectronico VARCHAR2 DEFAULT NULL,
        p_PasswordHash VARCHAR2 DEFAULT NULL,
        p_PrimerNombre VARCHAR2 DEFAULT NULL,
        p_SegundoNombre VARCHAR2 DEFAULT NULL,
        p_PrimerApellido VARCHAR2 DEFAULT NULL,
        p_SegundoApellido VARCHAR2 DEFAULT NULL,
        p_Estado VARCHAR2 DEFAULT NULL,
        p_RolesSistemaId INT DEFAULT NULL,
        p_RowsAffected OUT INT
    );
    
    PROCEDURE usp_UsuarioSistema_Delete(
        p_IdUsuarioSistema INT,
        p_RowsAffected OUT INT
    );
    
    PROCEDURE usp_UsuarioSistema_GetById(
        p_IdUsuarioSistema INT,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE usp_UsuarioSistema_GetList(
        p_PageNumber INT DEFAULT 1,
        p_PageSize INT DEFAULT 20,
        p_Search NVARCHAR2 DEFAULT NULL,
        p_RolesSistemaId INT DEFAULT NULL,
        p_Estado VARCHAR2 DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR,
        p_TotalCount OUT INT
    );
    
END Core_pkg;
/

CREATE OR REPLACE PACKAGE BODY Core_pkg IS

    -- =============================================
    -- REPORTES
    -- =============================================
    
    PROCEDURE sp_Report_KPIsGenerales(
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

    PROCEDURE sp_Report_ContratosPorVencer(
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

    PROCEDURE sp_Report_PagosPendientes(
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

    PROCEDURE sp_Report_PagosAtrasados(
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

    PROCEDURE sp_Report_IngresosUltimos6Meses(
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

    -- =============================================
    -- BÚSQUEDA GLOBAL
    -- =============================================
    
    PROCEDURE sp_Search_Propiedad(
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

    PROCEDURE sp_Search_Propietario(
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

    PROCEDURE sp_Search_Inquilino(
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

    PROCEDURE sp_Search_Contrato(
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

    -- =============================================
    -- REFRESH TOKENS
    -- =============================================
    
    PROCEDURE sp_RefreshToken_GetByToken(
        p_Token NVARCHAR2,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
        SELECT *
        FROM RefreshToken
        WHERE Token = p_Token;
    END sp_RefreshToken_GetByToken;

    PROCEDURE sp_RefreshToken_Insert(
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

    PROCEDURE sp_RefreshToken_Revoke(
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

    -- =============================================
    -- TRANSACCIONES
    -- =============================================
    
    PROCEDURE sp_Transaccion_GetById(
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

    PROCEDURE sp_Transaccion_GetPaged(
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
        v_SortDirUpper VARCHAR2(4);
    BEGIN
        -- Paging defaults
        IF p_PageNumber < 1 THEN p_PageNumber := 1; END IF;
        IF p_PageSize < 1 THEN p_PageSize := 20; END IF;
        v_Offset := (p_PageNumber - 1) * p_PageSize;
        v_SortDirUpper := UPPER(p_SortDir);
        IF v_SortDirUpper NOT IN ('ASC','DESC') THEN v_SortDirUpper := 'DESC'; END IF;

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
                    CASE WHEN v_SortDirUpper = 'ASC' THEN 
                        CASE v_SortPhysical
                            WHEN 'IdTransacciones' THEN t.IdTransacciones
                            WHEN 'FechaTransaccion' THEN t.FechaTransaccion
                            WHEN 'MontoTotal' THEN t.MontoTotal
                            WHEN 'Estado' THEN TO_NUMBER(RAWTOHEX(t.Estado))
                            WHEN 'Referencia' THEN TO_NUMBER(RAWTOHEX(t.Referencia))
                        END
                    END ASC,
                    CASE WHEN v_SortDirUpper = 'DESC' THEN 
                        CASE v_SortPhysical
                            WHEN 'IdTransacciones' THEN t.IdTransacciones
                            WHEN 'FechaTransaccion' THEN t.FechaTransaccion
                            WHEN 'MontoTotal' THEN t.MontoTotal
                            WHEN 'Estado' THEN TO_NUMBER(RAWTOHEX(t.Estado))
                            WHEN 'Referencia' THEN TO_NUMBER(RAWTOHEX(t.Referencia))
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

    -- =============================================
    -- USUARIOS SISTEMA
    -- =============================================
    
    PROCEDURE usp_UsuarioSistema_Create(
        p_NombreUsuario VARCHAR2,
        p_CorreoElectronico VARCHAR2,
        p_PasswordHash VARCHAR2,
        p_PrimerNombre VARCHAR2 DEFAULT NULL,
        p_SegundoNombre VARCHAR2 DEFAULT NULL,
        p_PrimerApellido VARCHAR2 DEFAULT NULL,
        p_SegundoApellido VARCHAR2 DEFAULT NULL,
        p_FechaRegistro DATE DEFAULT NULL,
        p_Estado VARCHAR2 DEFAULT 'A',
        p_RolesSistemaId INT DEFAULT NULL,
        p_NewId OUT INT
    ) IS
    BEGIN
        INSERT INTO UsuarioSistema
            (NombreUsuario, CorreoElectronico, Contrasena, PrimerNombre, SegundoNombre, 
             PrimerApellido, SegundoApellido, FechaRegistro, Estado, RolesSistemaId)
        VALUES
            (p_NombreUsuario, p_CorreoElectronico, p_PasswordHash, p_PrimerNombre, p_SegundoNombre,
             p_PrimerApellido, p_SegundoApellido, NVL(p_FechaRegistro, SYSDATE), p_Estado, p_RolesSistemaId)
        RETURNING IdUsuarioSistema INTO p_NewId;
        
        COMMIT;
    END usp_UsuarioSistema_Create;

    PROCEDURE usp_UsuarioSistema_Update(
        p_IdUsuarioSistema INT,
        p_NombreUsuario VARCHAR2 DEFAULT NULL,
        p_CorreoElectronico VARCHAR2 DEFAULT NULL,
        p_PasswordHash VARCHAR2 DEFAULT NULL,
        p_PrimerNombre VARCHAR2 DEFAULT NULL,
        p_SegundoNombre VARCHAR2 DEFAULT NULL,
        p_PrimerApellido VARCHAR2 DEFAULT NULL,
        p_SegundoApellido VARCHAR2 DEFAULT NULL,
        p_Estado VARCHAR2 DEFAULT NULL,
        p_RolesSistemaId INT DEFAULT NULL,
        p_RowsAffected OUT INT
    ) IS
    BEGIN
        UPDATE UsuarioSistema
        SET
            NombreUsuario = COALESCE(p_NombreUsuario, NombreUsuario),
            CorreoElectronico = COALESCE(p_CorreoElectronico, CorreoElectronico),
            Contrasena = COALESCE(p_PasswordHash, Contrasena),
            PrimerNombre = COALESCE(p_PrimerNombre, PrimerNombre),
            SegundoNombre = COALESCE(p_SegundoNombre, SegundoNombre),
            PrimerApellido = COALESCE(p_PrimerApellido, PrimerApellido),
            SegundoApellido = COALESCE(p_SegundoApellido, SegundoApellido),
            Estado = COALESCE(p_Estado, Estado),
            RolesSistemaId = COALESCE(p_RolesSistemaId, RolesSistemaId)
        WHERE IdUsuarioSistema = p_IdUsuarioSistema;

        p_RowsAffected := SQL%ROWCOUNT;
        COMMIT;
    END usp_UsuarioSistema_Update;

    PROCEDURE usp_UsuarioSistema_Delete(
        p_IdUsuarioSistema INT,
        p_RowsAffected OUT INT
    ) IS
    BEGIN
        UPDATE UsuarioSistema
        SET Estado = 'I'
        WHERE IdUsuarioSistema = p_IdUsuarioSistema;

        p_RowsAffected := SQL%ROWCOUNT;
        COMMIT;
    END usp_UsuarioSistema_Delete;

    PROCEDURE usp_UsuarioSistema_GetById(
        p_IdUsuarioSistema INT,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
        SELECT u.IdUsuarioSistema, u.NombreUsuario, u.CorreoElectronico, 
               u.PrimerNombre, u.SegundoNombre, u.PrimerApellido, u.SegundoApellido,
               u.FechaRegistro, u.Estado, u.FechaUltimoLogin, u.RolesSistemaId, 
               rs.Nombre AS RolNombre
        FROM UsuarioSistema u
        LEFT JOIN RolesSistema rs ON rs.IdRolesSistema = u.RolesSistemaId
        WHERE u.IdUsuarioSistema = p_IdUsuarioSistema;
    END usp_UsuarioSistema_GetById;

    PROCEDURE usp_UsuarioSistema_GetList(
        p_PageNumber INT DEFAULT 1,
        p_PageSize INT DEFAULT 20,
        p_Search NVARCHAR2 DEFAULT NULL,
        p_RolesSistemaId INT DEFAULT NULL,
        p_Estado VARCHAR2 DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR,
        p_TotalCount OUT INT
    ) IS
        v_Offset INT := (p_PageNumber - 1) * p_PageSize;
    BEGIN
        OPEN p_cursor FOR
        SELECT * FROM (
            SELECT u.IdUsuarioSistema, u.NombreUsuario, u.CorreoElectronico, 
                   u.PrimerNombre, u.PrimerApellido,
                   u.Estado, u.FechaRegistro, u.RolesSistemaId, 
                   rs.Nombre AS RolNombre,
                   ROW_NUMBER() OVER (ORDER BY u.FechaRegistro DESC) AS RowNum
            FROM UsuarioSistema u
            LEFT JOIN RolesSistema rs ON rs.IdRolesSistema = u.RolesSistemaId
            WHERE (p_Search IS NULL OR 
                   u.NombreUsuario LIKE '%' || p_Search || '%' OR 
                   u.CorreoElectronico LIKE '%' || p_Search || '%' OR
                   u.PrimerNombre LIKE '%' || p_Search || '%' OR 
                   u.PrimerApellido LIKE '%' || p_Search || '%')
              AND (p_RolesSistemaId IS NULL OR u.RolesSistemaId = p_RolesSistemaId)
              AND (p_Estado IS NULL OR u.Estado = p_Estado)
        )
        WHERE RowNum > v_Offset AND RowNum <= v_Offset + p_PageSize;

        SELECT COUNT(1) INTO p_TotalCount 
        FROM UsuarioSistema u
        WHERE (p_Search IS NULL OR 
               u.NombreUsuario LIKE '%' || p_Search || '%' OR 
               u.CorreoElectronico LIKE '%' || p_Search || '%' OR
               u.PrimerNombre LIKE '%' || p_Search || '%' OR 
               u.PrimerApellido LIKE '%' || p_Search || '%')
          AND (p_RolesSistemaId IS NULL OR u.RolesSistemaId = p_RolesSistemaId)
          AND (p_Estado IS NULL OR u.Estado = p_Estado);
    END usp_UsuarioSistema_GetList;

END Core_pkg;
/