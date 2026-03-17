CREATE OR REPLACE PACKAGE Persona_pkg IS

    -- Tipos
    TYPE r_persona IS RECORD (
        IdPersona INT,
        NombreCompleto VARCHAR2(400),
        CorreoElectronico VARCHAR2(200),
        Estado VARCHAR2(1)
    );
    
    TYPE t_persona IS TABLE OF r_persona;
    
    -- Procedimientos de Persona
    PROCEDURE CreatePersona(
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
    );
    
    PROCEDURE UpdatePersona(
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
    );
    
    -- Procedimientos de Inquilino
    PROCEDURE CreateInquilino(
        p_PersonaId INT,
        p_TipoCliente VARCHAR2,
        p_UsuarioRegistro INT DEFAULT NULL,
        p_NewId OUT INT
    );
    
    PROCEDURE DeleteInquilino(
        p_IdInquilino INT
    );
    
    PROCEDURE RestoreInquilino(
        p_IdInquilino INT
    );
    
    PROCEDURE GetInquilinoById(
        p_IdInquilino INT,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetInquilinosList(
        p_q VARCHAR2 DEFAULT NULL,
        p_Page INT DEFAULT 1,
        p_PageSize INT DEFAULT 25,
        p_cursor OUT SYS_REFCURSOR,
        p_TotalRows OUT INT
    );
    
    PROCEDURE SearchInquilinos(
        p_q VARCHAR2,
        p_Top INT DEFAULT 20,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE UpdateInquilino(
        p_IdInquilino INT,
        p_PersonaId INT,
        p_TipoCliente VARCHAR2
    );
    
    -- Procedimientos de Propietario
    PROCEDURE CreatePropietario(
        p_PrimerNombre VARCHAR2,
        p_SegundoNombre VARCHAR2 DEFAULT NULL,
        p_PrimerApellido VARCHAR2,
        p_SegundoApellido VARCHAR2 DEFAULT NULL,
        p_CorreoElectronico VARCHAR2 DEFAULT NULL,
        p_Direccion VARCHAR2 DEFAULT NULL,
        p_Pais VARCHAR2 DEFAULT NULL,
        p_Departamento VARCHAR2 DEFAULT NULL,
        p_Ciudad VARCHAR2 DEFAULT NULL,
        p_PorcentajeComision NUMBER DEFAULT NULL,
        p_CuentaBancaria VARCHAR2 DEFAULT NULL,
        p_Banco VARCHAR2 DEFAULT NULL,
        p_TipoCuenta VARCHAR2 DEFAULT NULL,
        p_Observacion VARCHAR2 DEFAULT NULL,
        p_IdPropietario OUT INT,
        p_IdPersona OUT INT
    );
    
    PROCEDURE DeletePropietario(
        p_IdPropietario INT
    );
    
    PROCEDURE RestorePropietario(
        p_IdPropietario INT,
        p_ResultCode OUT INT,
        p_RowsAffected OUT INT
    );
    
    PROCEDURE GetPropietarioById(
        p_IdPropietario INT,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE GetPropietariosList(
        p_PageNumber INT DEFAULT 1,
        p_PageSize INT DEFAULT 20,
        p_Search VARCHAR2 DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE UpdatePropietario(
        p_IdPropietario INT,
        p_PrimerNombre VARCHAR2 DEFAULT NULL,
        p_SegundoNombre VARCHAR2 DEFAULT NULL,
        p_PrimerApellido VARCHAR2 DEFAULT NULL,
        p_SegundoApellido VARCHAR2 DEFAULT NULL,
        p_CorreoElectronico VARCHAR2 DEFAULT NULL,
        p_Direccion VARCHAR2 DEFAULT NULL,
        p_Pais VARCHAR2 DEFAULT NULL,
        p_Departamento VARCHAR2 DEFAULT NULL,
        p_Ciudad VARCHAR2 DEFAULT NULL,
        p_PorcentajeComision NUMBER DEFAULT NULL,
        p_CuentaBancaria VARCHAR2 DEFAULT NULL,
        p_Banco VARCHAR2 DEFAULT NULL,
        p_TipoCuenta VARCHAR2 DEFAULT NULL,
        p_Observacion VARCHAR2 DEFAULT NULL,
        p_RowsAffected OUT INT
    );
    
    -- Búsqueda global
    PROCEDURE SearchPropietarios(
        p_SearchText NVARCHAR2,
        p_Top INT DEFAULT 20,
        p_cursor OUT SYS_REFCURSOR
    );
    
END Persona_pkg;
/

CREATE OR REPLACE PACKAGE BODY Persona_pkg IS

    -- Persona
    PROCEDURE CreatePersona(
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
    END CreatePersona;

    PROCEDURE UpdatePersona(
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
    END UpdatePersona;

    -- Inquilino
    PROCEDURE CreateInquilino(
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
    END CreateInquilino;

    PROCEDURE DeleteInquilino(
        p_IdInquilino INT
    ) IS
    BEGIN
        UPDATE Inquilino
        SET Estado = 'I'
        WHERE IdInquilino = p_IdInquilino;
        
        COMMIT;
    END DeleteInquilino;

    PROCEDURE RestoreInquilino(
        p_IdInquilino INT
    ) IS
    BEGIN
        UPDATE Inquilino
        SET Estado = 'A'
        WHERE IdInquilino = p_IdInquilino;
        
        COMMIT;
    END RestoreInquilino;

    PROCEDURE GetInquilinoById(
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
    END GetInquilinoById;

    PROCEDURE GetInquilinosList(
        p_q VARCHAR2 DEFAULT NULL,
        p_Page INT DEFAULT 1,
        p_PageSize INT DEFAULT 25,
        p_cursor OUT SYS_REFCURSOR,
        p_TotalRows OUT INT
    ) IS
        v_Offset INT := (p_Page - 1) * p_PageSize;
    BEGIN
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
    END GetInquilinosList;

    PROCEDURE SearchInquilinos(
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
    END SearchInquilinos;

    PROCEDURE UpdateInquilino(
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
    END UpdateInquilino;

    -- Propietario
    PROCEDURE CreatePropietario(
        p_PrimerNombre VARCHAR2,
        p_SegundoNombre VARCHAR2 DEFAULT NULL,
        p_PrimerApellido VARCHAR2,
        p_SegundoApellido VARCHAR2 DEFAULT NULL,
        p_CorreoElectronico VARCHAR2 DEFAULT NULL,
        p_Direccion VARCHAR2 DEFAULT NULL,
        p_Pais VARCHAR2 DEFAULT NULL,
        p_Departamento VARCHAR2 DEFAULT NULL,
        p_Ciudad VARCHAR2 DEFAULT NULL,
        p_PorcentajeComision NUMBER DEFAULT NULL,
        p_CuentaBancaria VARCHAR2 DEFAULT NULL,
        p_Banco VARCHAR2 DEFAULT NULL,
        p_TipoCuenta VARCHAR2 DEFAULT NULL,
        p_Observacion VARCHAR2 DEFAULT NULL,
        p_IdPropietario OUT INT,
        p_IdPersona OUT INT
    ) IS
    BEGIN
        INSERT INTO Persona (PrimerNombre, SegundoNombre, PrimerApellido, SegundoApellido, 
                            CorreoElectronico, Direccion, Estado, FechaCreacion, Pais, Departamento, Ciudad)
        VALUES (p_PrimerNombre, p_SegundoNombre, p_PrimerApellido, p_SegundoApellido, 
                p_CorreoElectronico, p_Direccion, 'A', SYSDATE, p_Pais, p_Departamento, p_Ciudad)
        RETURNING IdPersona INTO p_IdPersona;

        INSERT INTO Propietario (PersonaId, PorcentajeComision, CuentaBancaria, Banco, TipoCuenta, Observacion)
        VALUES (p_IdPersona, p_PorcentajeComision, p_CuentaBancaria, p_Banco, p_TipoCuenta, p_Observacion)
        RETURNING IdPropietario INTO p_IdPropietario;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END CreatePropietario;

    PROCEDURE DeletePropietario(
        p_IdPropietario INT
    ) IS
        v_PersonaId INT;
    BEGIN
        SELECT PersonaId INTO v_PersonaId FROM Propietario WHERE IdPropietario = p_IdPropietario;
        
        UPDATE Persona
        SET Estado = 'I', FechaModificacion = SYSDATE
        WHERE IdPersona = v_PersonaId;
        
        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20001, 'Propietario no encontrado');
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END DeletePropietario;

    PROCEDURE RestorePropietario(
        p_IdPropietario INT,
        p_ResultCode OUT INT,
        p_RowsAffected OUT INT
    ) IS
        v_IdPersona INT;
    BEGIN
        SELECT PersonaId INTO v_IdPersona
        FROM Propietario
        WHERE IdPropietario = p_IdPropietario;

        UPDATE Persona
        SET Estado = 'A', FechaModificacion = SYSDATE
        WHERE IdPersona = v_IdPersona AND Estado = 'I';

        p_RowsAffected := SQL%ROWCOUNT;
        
        IF p_RowsAffected = 0 THEN
            p_ResultCode := 1; -- already active
        ELSE
            p_ResultCode := 0; -- success
        END IF;
        
        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            p_ResultCode := -1;
            p_RowsAffected := 0;
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END RestorePropietario;

    PROCEDURE GetPropietarioById(
        p_IdPropietario INT,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
        SELECT pr.IdPropietario, pr.PersonaId, pr.PorcentajeComision, pr.CuentaBancaria, 
               pr.Banco, pr.TipoCuenta, pr.Observacion,
               p.IdPersona, p.PrimerNombre, p.SegundoNombre, p.PrimerApellido, 
               p.SegundoApellido, p.CorreoElectronico, p.Direccion, p.Estado AS PersonaEstado, 
               p.FechaCreacion, p.FechaModificacion, p.Pais, p.Departamento, p.Ciudad
        FROM Propietario pr
        INNER JOIN Persona p ON pr.PersonaId = p.IdPersona
        WHERE pr.IdPropietario = p_IdPropietario;
    END GetPropietarioById;

    PROCEDURE GetPropietariosList(
        p_PageNumber INT DEFAULT 1,
        p_PageSize INT DEFAULT 20,
        p_Search VARCHAR2 DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR
    ) IS
        v_offset INT := (p_PageNumber - 1) * p_PageSize;
    BEGIN
        OPEN p_cursor FOR
        SELECT * FROM (
            SELECT pr.IdPropietario, pr.PersonaId, pr.PorcentajeComision, 
                   pr.CuentaBancaria, pr.Banco, pr.TipoCuenta, pr.Observacion,
                   p.IdPersona, p.PrimerNombre, p.PrimerApellido, p.CorreoElectronico, 
                   p.Estado AS PersonaEstado,
                   COUNT(*) OVER() AS TotalCount,
                   ROW_NUMBER() OVER (ORDER BY pr.IdPropietario DESC) AS RN
            FROM Propietario pr
            INNER JOIN Persona p ON pr.PersonaId = p.IdPersona
            WHERE (p_Search IS NULL OR 
                   p.PrimerNombre LIKE '%' || p_Search || '%' OR 
                   p.PrimerApellido LIKE '%' || p_Search || '%' OR 
                   p.CorreoElectronico LIKE '%' || p_Search || '%')
              AND p.Estado <> 'I'
        )
        WHERE RN > v_offset AND RN <= v_offset + p_PageSize
        ORDER BY RN;
    END GetPropietariosList;

    PROCEDURE UpdatePropietario(
        p_IdPropietario INT,
        p_PrimerNombre VARCHAR2 DEFAULT NULL,
        p_SegundoNombre VARCHAR2 DEFAULT NULL,
        p_PrimerApellido VARCHAR2 DEFAULT NULL,
        p_SegundoApellido VARCHAR2 DEFAULT NULL,
        p_CorreoElectronico VARCHAR2 DEFAULT NULL,
        p_Direccion VARCHAR2 DEFAULT NULL,
        p_Pais VARCHAR2 DEFAULT NULL,
        p_Departamento VARCHAR2 DEFAULT NULL,
        p_Ciudad VARCHAR2 DEFAULT NULL,
        p_PorcentajeComision NUMBER DEFAULT NULL,
        p_CuentaBancaria VARCHAR2 DEFAULT NULL,
        p_Banco VARCHAR2 DEFAULT NULL,
        p_TipoCuenta VARCHAR2 DEFAULT NULL,
        p_Observacion VARCHAR2 DEFAULT NULL,
        p_RowsAffected OUT INT
    ) IS
        v_PersonaId INT;
    BEGIN
        SELECT PersonaId INTO v_PersonaId FROM Propietario WHERE IdPropietario = p_IdPropietario;

        UPDATE Persona
        SET PrimerNombre = COALESCE(p_PrimerNombre, PrimerNombre),
            SegundoNombre = COALESCE(p_SegundoNombre, SegundoNombre),
            PrimerApellido = COALESCE(p_PrimerApellido, PrimerApellido),
            SegundoApellido = COALESCE(p_SegundoApellido, SegundoApellido),
            CorreoElectronico = COALESCE(p_CorreoElectronico, CorreoElectronico),
            Direccion = COALESCE(p_Direccion, Direccion),
            FechaModificacion = SYSDATE,
            Pais = COALESCE(p_Pais, Pais),
            Departamento = COALESCE(p_Departamento, Departamento),
            Ciudad = COALESCE(p_Ciudad, Ciudad)
        WHERE IdPersona = v_PersonaId;

        UPDATE Propietario
        SET PorcentajeComision = COALESCE(p_PorcentajeComision, PorcentajeComision),
            CuentaBancaria = COALESCE(p_CuentaBancaria, CuentaBancaria),
            Banco = COALESCE(p_Banco, Banco),
            TipoCuenta = COALESCE(p_TipoCuenta, TipoCuenta),
            Observacion = COALESCE(p_Observacion, Observacion)
        WHERE IdPropietario = p_IdPropietario;

        p_RowsAffected := 1;
        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20001, 'Propietario no encontrado');
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END UpdatePropietario;

    PROCEDURE SearchPropietarios(
        p_SearchText NVARCHAR2,
        p_Top INT DEFAULT 20,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        IF p_SearchText IS NULL OR TRIM(p_SearchText) = '' THEN
            OPEN p_cursor FOR
            SELECT *
            FROM (
                SELECT pr.IdPropietario AS Id,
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
            SELECT pr.IdPropietario AS Id,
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
    END SearchPropietarios;

END Persona_pkg;
/