-- -----------------------------------------------------------------------------------
-- Autor           : Cristian Soler, Mario Deras
-- Descripcion     : Archivo maestro que elimina todos los objetos de la base de datos
-- Servidor        : ip del servidor
-- Fecha           : 16marzo2026
-- -----------------------------------------------------------------------------------
SET DEFINE OFF
SET VERIFY ON
SET HEADING OFF
SET FEEDBACK OFF

spool !RUN_UNDO_InmobiliariaDB2026.log

PROMPT *** Iniciando la Ejecucion de Comandos ****

Select banner from v$version;

select 'Instancia=' || sys_context('USERENV','DB_NAME') as INSTANCIA FROM DUAL
UNION ALL
select 'Database =' || global_name from global_name
UNION ALL
Select 'Usuario  =' || USER AS USUARIO FROM DUAL
UNION ALL
Select 'Fecha    =' || to_char(SYSDATE,'DD/MON/YYYY HH:MM:SS AM') AS FECHA FROM DUAL;


SET HEADING ON
SET FEEDBACK ON
SET ECHO ON

Prompt ***Inicio***

Prompt ***DML***
Prompt ./Undo/delete_data.sql
@ ./Undo/delete_data.sql

Prompt ***DDL***
Prompt ./Undo/Drop_DDL.sql
@ ./Undo/Drop_DDL.sql

COMMIT;

PROMPT ----------------------------------------------------------------------------------
PROMPT    FIN DE EJECUCION DE SCRIPTS
PROMPT ----------------------------------------------------------------------------------

spool off