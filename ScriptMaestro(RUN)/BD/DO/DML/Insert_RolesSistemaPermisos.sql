-- Administrador (1): todos los permisos
INSERT INTO RolesSistemaPermisos VALUES (1, 1);
INSERT INTO RolesSistemaPermisos VALUES (1, 2);
INSERT INTO RolesSistemaPermisos VALUES (1, 3);
INSERT INTO RolesSistemaPermisos VALUES (1, 4);
INSERT INTO RolesSistemaPermisos VALUES (1, 5);
INSERT INTO RolesSistemaPermisos VALUES (1, 6);
INSERT INTO RolesSistemaPermisos VALUES (1, 7);
INSERT INTO RolesSistemaPermisos VALUES (1, 8);
INSERT INTO RolesSistemaPermisos VALUES (1, 9);
INSERT INTO RolesSistemaPermisos VALUES (1, 10);
INSERT INTO RolesSistemaPermisos VALUES (1, 11);
INSERT INTO RolesSistemaPermisos VALUES (1, 12);
INSERT INTO RolesSistemaPermisos VALUES (1, 13);
INSERT INTO RolesSistemaPermisos VALUES (1, 14);
INSERT INTO RolesSistemaPermisos VALUES (1, 15);
-- Gerente (2): sin eliminar ni configurar sistema
INSERT INTO RolesSistemaPermisos VALUES (2, 1);
INSERT INTO RolesSistemaPermisos VALUES (2, 2);
INSERT INTO RolesSistemaPermisos VALUES (2, 3);
INSERT INTO RolesSistemaPermisos VALUES (2, 5);
INSERT INTO RolesSistemaPermisos VALUES (2, 6);
INSERT INTO RolesSistemaPermisos VALUES (2, 8);
INSERT INTO RolesSistemaPermisos VALUES (2, 9);
INSERT INTO RolesSistemaPermisos VALUES (2, 10);
INSERT INTO RolesSistemaPermisos VALUES (2, 11);
INSERT INTO RolesSistemaPermisos VALUES (2, 13);
-- Agente (3): gestión de propiedades y contratos
INSERT INTO RolesSistemaPermisos VALUES (3, 1);
INSERT INTO RolesSistemaPermisos VALUES (3, 2);
INSERT INTO RolesSistemaPermisos VALUES (3, 3);
INSERT INTO RolesSistemaPermisos VALUES (3, 5);
INSERT INTO RolesSistemaPermisos VALUES (3, 13);
INSERT INTO RolesSistemaPermisos VALUES (3, 14);
-- Contador (4): solo finanzas y reportes
INSERT INTO RolesSistemaPermisos VALUES (4, 2);
INSERT INTO RolesSistemaPermisos VALUES (4, 8);
INSERT INTO RolesSistemaPermisos VALUES (4, 9);
INSERT INTO RolesSistemaPermisos VALUES (4, 10);
INSERT INTO RolesSistemaPermisos VALUES (4, 11);
-- Recepcionista (5): solo lectura y registro básico
INSERT INTO RolesSistemaPermisos VALUES (5, 1);
INSERT INTO RolesSistemaPermisos VALUES (5, 2);
-- Técnico (6): solo mantenimiento
INSERT INTO RolesSistemaPermisos VALUES (6, 2);
INSERT INTO RolesSistemaPermisos VALUES (6, 14);
-- Propietario (7): consulta de sus datos
INSERT INTO RolesSistemaPermisos VALUES (7, 2);
INSERT INTO RolesSistemaPermisos VALUES (7, 11);
-- Inquilino (8): consulta básica
INSERT INTO RolesSistemaPermisos VALUES (8, 2);
-- Auditor (9): solo lectura total
INSERT INTO RolesSistemaPermisos VALUES (9, 2);
INSERT INTO RolesSistemaPermisos VALUES (9, 8);
INSERT INTO RolesSistemaPermisos VALUES (9, 11);
COMMIT;