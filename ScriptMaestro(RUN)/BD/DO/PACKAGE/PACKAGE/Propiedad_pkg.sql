CREATE OR REPLACE PACKAGE Propiedad_pkg IS

    -- Procedimientos de Propiedad
    PROCEDURE CreatePropiedad(
        p_PropietarioId INT DEFAULT NULL,
        p_AreaConstruida VARCHAR2 DEFAULT NULL,
        p_AreaTerreno VARCHAR2 DEFAULT NULL,
        p_Descripcion VARCHAR2 DEFAULT NULL,
        p_Observaciones VARCHAR2 DEFAULT NULL,
        p_FechaConstruccion DATE DEFAULT NULL,
        p_FechaRegistro DATE DEFAULT NULL,
        p_TipoPropiedadId INT DEFAULT NULL,
        p_DireccionExacta VARCHAR2 DEFAULT NULL,
        p_DireccionGPS VARCHAR2 DEFAULT NULL,
        p_IdPropiedad OUT INT
    );
    
    PROCEDURE UpdatePropiedad(
        p_IdPropiedad INT,
        p_PropietarioId INT DEFAULT NULL,
        p_AreaConstruida VARCHAR2 DEFAULT NULL,
        p_AreaTerreno VARCHAR2 DEFAULT NULL,
        p_Descripcion VARCHAR2 DEFAULT NULL,
        p_Observaciones VARCHAR2 DEFAULT NULL,
        p_FechaConstruccion DATE DEFAULT NULL,
        p_TipoPropiedadId INT DEFAULT NULL,
        p_DireccionExacta VARCHAR2 DEFAULT NULL,
        p_DireccionGPS VARCHAR2 DEFAULT NULL,
        p_RowsAffected OUT INT
    );
    
    PROCEDURE DeletePropiedad(
        p_IdPropiedad INT,
        p_RowsAffected OUT INT
    );
    
    PROCEDURE RestorePropiedad(
        p_IdPropiedad INT,
        p_ResultCode OUT INT,
        p_RowsAffected OUT INT
    );
    
    PROCEDURE GetPropiedadById(
        p_IdPropiedad INT,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetPropiedadesList(
        p_PageNumber INT,
        p_PageSize INT,
        p_Search VARCHAR2 DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE VerificarDisponibilidadPropiedad(
        p_PropiedadId INT,
        p_FechaInicio DATE,
        p_FechaFin DATE,
        p_ExcludeContratoId INT DEFAULT NULL,
        p_Disponible OUT INT
    );
    
    -- Dashboard
    PROCEDURE GetPropiedadesByType(
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetRecentProperties(
        p_Top INT DEFAULT 6,
        p_cursor OUT SYS_REFCURSOR
    );
    
    -- Búsqueda
    PROCEDURE SearchPropiedades(
        p_SearchText NVARCHAR2,
        p_Top INT DEFAULT 20,
        p_cursor OUT SYS_REFCURSOR
    );
    
    -- Procedimientos de Imágenes
    PROCEDURE InsertImagenPropiedad(
        p_PropiedadId INT,
        p_NombreArchivo VARCHAR2,
        p_Ruta VARCHAR2,
        p_IdImagenPropiedad OUT INT
    );
    
    PROCEDURE DeleteImagenPropiedad(
        p_IdImagenPropiedad INT,
        p_RowsAffected OUT INT
    );
    
    PROCEDURE GetImagenesByPropiedad(
        p_PropiedadId INT,
        p_cursor OUT SYS_REFCURSOR
    );
    
END Propiedad_pkg;
/

CREATE OR REPLACE PACKAGE BODY Propiedad_pkg IS

    PROCEDURE CreatePropiedad(
        p_PropietarioId INT DEFAULT NULL,
        p_AreaConstruida VARCHAR2 DEFAULT NULL,
        p_AreaTerreno VARCHAR2 DEFAULT NULL,
        p_Descripcion VARCHAR2 DEFAULT NULL,
        p_Observaciones VARCHAR2 DEFAULT NULL,
        p_FechaConstruccion DATE DEFAULT NULL,
        p_FechaRegistro DATE DEFAULT NULL,
        p_TipoPropiedadId INT DEFAULT NULL,
        p_DireccionExacta VARCHAR2 DEFAULT NULL,
        p_DireccionGPS VARCHAR2 DEFAULT NULL,
        p_IdPropiedad OUT INT
    ) IS
    BEGIN
        INSERT INTO Propiedad
        (PropietarioId, AreaConstruida, AreaTerreno, Descripcion, Observaciones, 
         FechaConstruccion, FechaRegistro, TipoPropiedadId, DireccionExacta, DireccionGPS, Estado, FechaModificacion)
        VALUES
        (p_PropietarioId, p_AreaConstruida, p_AreaTerreno, p_Descripcion, p_Observaciones, 
         p_FechaConstruccion, NVL(p_FechaRegistro, SYSDATE), p_TipoPropiedadId, p_DireccionExacta, p_DireccionGPS, 'A', SYSDATE)
        RETURNING IdPropiedad INTO p_IdPropiedad;
        
        COMMIT;
    END CreatePropiedad;

    PROCEDURE UpdatePropiedad(
        p_IdPropiedad INT,
        p_PropietarioId INT DEFAULT NULL,
        p_AreaConstruida VARCHAR2 DEFAULT NULL,
        p_AreaTerreno VARCHAR2 DEFAULT NULL,
        p_Descripcion VARCHAR2 DEFAULT NULL,
        p_Observaciones VARCHAR2 DEFAULT NULL,
        p_FechaConstruccion DATE DEFAULT NULL,
        p_TipoPropiedadId INT DEFAULT NULL,
        p_DireccionExacta VARCHAR2 DEFAULT NULL,
        p_DireccionGPS VARCHAR2 DEFAULT NULL,
        p_RowsAffected OUT INT
    ) IS
    BEGIN
        UPDATE Propiedad
        SET
            PropietarioId = p_PropietarioId,
            AreaConstruida = p_AreaConstruida,
            AreaTerreno = p_AreaTerreno,
            Descripcion = p_Descripcion,
            Observaciones = p_Observaciones,
            FechaConstruccion = p_FechaConstruccion,
            TipoPropiedadId = p_TipoPropiedadId,
            DireccionExacta = p_DireccionExacta,
            DireccionGPS = p_DireccionGPS,
            FechaModificacion = SYSDATE
        WHERE IdPropiedad = p_IdPropiedad;
        
        p_RowsAffected := SQL%ROWCOUNT;
        COMMIT;
    END UpdatePropiedad;

    PROCEDURE DeletePropiedad(
        p_IdPropiedad INT,
        p_RowsAffected OUT INT
    ) IS
    BEGIN
        UPDATE Propiedad
        SET Estado = 'I', FechaModificacion = SYSDATE
        WHERE IdPropiedad = p_IdPropiedad AND (Estado IS NULL OR Estado <> 'I');
        
        p_RowsAffected := SQL%ROWCOUNT;
        COMMIT;
    END DeletePropiedad;

    PROCEDURE RestorePropiedad(
        p_IdPropiedad INT,
        p_ResultCode OUT INT,
        p_RowsAffected OUT INT
    ) IS
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM Propiedad WHERE IdPropiedad = p_IdPropiedad) THEN
            p_ResultCode := -1;
            p_RowsAffected := 0;
            RETURN;
        END IF;

        UPDATE Propiedad
        SET Estado = 'A', FechaModificacion = SYSDATE
        WHERE IdPropiedad = p_IdPropiedad AND (Estado IS NULL OR Estado = 'I');
        
        p_RowsAffected := SQL%ROWCOUNT;
        p_ResultCode := CASE WHEN p_RowsAffected = 0 THEN 1 ELSE 0 END;
        COMMIT;
    END RestorePropiedad;

    PROCEDURE GetPropiedadById(
        p_IdPropiedad INT,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
        SELECT
            p.IdPropiedad,
            p.PropietarioId,
            p.AreaConstruida,
            p.AreaTerreno,
            p.Descripcion,
            p.Observaciones,
            p.FechaConstruccion,
            p.FechaRegistro,
            p.TipoPropiedadId,
            p.DireccionExacta,
            p.DireccionGPS,
            p.Estado,
            p.FechaModificacion,
            pr.PersonaId AS PropietarioPersonaId
        FROM Propiedad p
        LEFT JOIN Propietario pr ON p.PropietarioId = pr.IdPropietario
        WHERE p.IdPropiedad = p_IdPropiedad;
    END GetPropiedadById;

    PROCEDURE GetPropiedadesList(
        p_PageNumber INT,
        p_PageSize INT,
        p_Search VARCHAR2 DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR
    ) IS
        v_Offset INT := (p_PageNumber - 1) * p_PageSize;
    BEGIN
        OPEN p_cursor FOR
        SELECT *
        FROM (
            SELECT
                p.IdPropiedad,
                p.PropietarioId,
                p.AreaConstruida,
                p.AreaTerreno,
                p.Descripcion,
                p.Observaciones,
                p.FechaConstruccion,
                p.FechaRegistro,
                p.TipoPropiedadId,
                p.DireccionExacta,
                p.DireccionGPS,
                p.Estado,
                p.FechaModificacion,
                COUNT(1) OVER() AS TotalCount,
                ROW_NUMBER() OVER (ORDER BY p.IdPropiedad) AS RN
            FROM Propiedad p
            WHERE (p_Search IS NULL OR p_Search = ''
                    OR (p.DireccionExacta LIKE '%' || p_Search || '%' 
                    OR p.Descripcion LIKE '%' || p_Search || '%'))
              AND (p.Estado IS NULL OR p.Estado = 'A')
        )
        WHERE RN > v_Offset AND RN <= v_Offset + p_PageSize
        ORDER BY RN;
    END GetPropiedadesList;

    PROCEDURE VerificarDisponibilidadPropiedad(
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

        p_Disponible := CASE WHEN v_count = 0 THEN 1 ELSE 0 END;
    END VerificarDisponibilidadPropiedad;

    PROCEDURE GetPropiedadesByType(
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
    END GetPropiedadesByType;

    PROCEDURE GetRecentProperties(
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
    END GetRecentProperties;

    PROCEDURE SearchPropiedades(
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
    END SearchPropiedades;

    -- Imágenes
    PROCEDURE InsertImagenPropiedad(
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
    END InsertImagenPropiedad;

    PROCEDURE DeleteImagenPropiedad(
        p_IdImagenPropiedad INT,
        p_RowsAffected OUT INT
    ) IS
    BEGIN
        UPDATE ImagenPropiedad
        SET Estado = 'I'
        WHERE IdImagenPropiedad = p_IdImagenPropiedad AND (Estado IS NULL OR Estado <> 'I');
        
        p_RowsAffected := SQL%ROWCOUNT;
        COMMIT;
    END DeleteImagenPropiedad;

    PROCEDURE GetImagenesByPropiedad(
        p_PropiedadId INT,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
        SELECT IdImagenPropiedad, NombreArchivo, Ruta, FechaSubida, PropiedadId, Estado
        FROM ImagenPropiedad
        WHERE PropiedadId = p_PropiedadId AND (Estado IS NULL OR Estado = 'A')
        ORDER BY IdImagenPropiedad;
    END GetImagenesByPropiedad;

END Propiedad_pkg;
/