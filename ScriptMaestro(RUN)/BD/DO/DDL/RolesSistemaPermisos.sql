CREATE TABLE RolesSistemaPermisos (
    RolesSistemaId NUMBER(10) NOT NULL,
    PermisoSistemaId NUMBER(10) NOT NULL,
    PRIMARY KEY (RolesSistemaId, PermisoSistemaId),
    CONSTRAINT FK_RolesPerm_Roles FOREIGN KEY (RolesSistemaId)
        REFERENCES RolesSistema(IdRolesSistema) ON DELETE CASCADE,
    CONSTRAINT FK_RolesPerm_Permisos FOREIGN KEY (PermisoSistemaId)
        REFERENCES PermisoSistema(IdPermisoSistema) ON DELETE CASCADE
);
