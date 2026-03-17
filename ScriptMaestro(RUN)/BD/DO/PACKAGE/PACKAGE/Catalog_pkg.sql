CREATE OR REPLACE PACKAGE Catalog_pkg IS
    -- Procedimientos para obtener catálogos
    PROCEDURE GetEstadosContrato(
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetMetodosPago(
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetMonedas(
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetTiposContrato(
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetTiposPropiedad(
        p_cursor OUT SYS_REFCURSOR
    );
    
END Catalog_pkg;
/

CREATE OR REPLACE PACKAGE BODY Catalog_pkg IS

    PROCEDURE GetEstadosContrato(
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
    END GetEstadosContrato;

    PROCEDURE GetMetodosPago(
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
    END GetMetodosPago;

    PROCEDURE GetMonedas(
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
        SELECT IdMoneda AS Id, Codigo, Nombre, Simbolo
        FROM Moneda
        WHERE Activo = 1
        ORDER BY Codigo;
    END GetMonedas;

    PROCEDURE GetTiposContrato(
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
    END GetTiposContrato;

    PROCEDURE GetTiposPropiedad(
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
    END GetTiposPropiedad;

END Catalog_pkg;
/