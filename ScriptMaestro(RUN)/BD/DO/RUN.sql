
-- -----------------------------------------------------------------------------------
-- Autor           	: Cristian Soler, Mario Deras
-- Descripcion      : Archivo maestro que ejecuta los scripts en la secuencia requerida
-- Servidor       	: ip del servidor
-- Fecha          	: 16marzo2026
-- -----------------------------------------------------------------------------------
SET DEFINE OFF
SET VERIFY ON
SET HEADING OFF
SET FEEDBACK OFF

spool  !RUN_InmobiliariaDB2026.log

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

Prompt ***DDL***
Prompt ./DDL/Persona.sql
@ ./DDL/Persona.sql

Prompt ./DDL/tipoPropiedad.sql
@ ./DDL/tipoPropiedad.sql

Prompt ./DDL/CaracteristicasPropiedad.sql
@ ./DDL/CaracteristicasPropiedad.sql

Prompt ./DDL/TipoContrato.sql
@ ./DDL/TipoContrato.sql

Prompt ./DDL/EstadoContrato.sql
@ ./DDL/EstadoContrato.sql

Prompt ./DDL/TipoMantenimiento.sql
@ ./DDL/TipoMantenimiento.sql

Prompt ./DDL/PrioridadMantenimiento.sql
@ ./DDL/PrioridadMantenimiento.sql

Prompt ./DDL/ProveedorServicio.sql
@ ./DDL/ProveedorServicio.sql

Prompt ./DDL/MetodosPago.sql
@ ./DDL/MetodosPago.sql

Prompt ./DDL/RolesSistema.sql
@ ./DDL/RolesSistema.sql

Prompt ./DDL/PermisoSistema.sql
@ ./DDL/PermisoSistema.sql

Prompt ./DDL/Propiedad.sql
@ ./DDL/Propiedad.sql

Prompt ./DDL/Telefono.sql
@ ./DDL/Telefono.sql

Prompt ./DDL/Propietario.sql
@ ./DDL/Propietario.sql

Prompt ./DDL/Inquilino.sql
@ ./DDL/Inquilino.sql

Prompt ./DDL/Referencia.sql
@ ./DDL/Referencia.sql

Prompt ./DDL/HistorialPrecios.sql
@ ./DDL/HistorialPrecios.sql

Prompt ./DDL/PropiedadCaracteristicas.sql
@ ./DDL/PropiedadCaracteristicas.sql

Prompt ./DDL/PropietarioPropiedad.sql
@ ./DDL/PropietarioPropiedad.sql

Prompt ./DDL/ImagenPropiedad.sql
@ ./DDL/ImagenPropiedad.sql

Prompt ./DDL/Documentos.sql
@ ./DDL/Documentos.sql

Prompt ./DDL/Contrato.sql
@ ./DDL/Contrato.sql

Prompt ./DDL/Clausulas.sql
@ ./DDL/Clausulas.sql

Prompt ./DDL/ReferenciaInquilino.sql
@ ./DDL/ReferenciaInquilino.sql

Prompt ./DDL/Avales.sql
@ ./DDL/Avales.sql

Prompt ./DDL/RenovacionContrato.sql
@ ./DDL/RenovacionContrato.sql

Prompt ./DDL/Transacciones.sql
@ ./DDL/Transacciones.sql

Prompt ./DDL/TransaccionesMetodosPago.sql
@ ./DDL/TransaccionesMetodosPago.sql

Prompt ./DDL/CuotasRenta.sql
@ ./DDL/CuotasRenta.sql

Prompt ./DDL/SolicitudMantenimiento.sql
@ ./DDL/SolicitudMantenimiento.sql

Prompt ./DDL/UsuarioSistema.sql
@ ./DDL/UsuarioSistema.sql

Prompt ./DDL/RolesSistemaPermisos.sql
@ ./DDL/RolesSistemaPermisos.sql

Prompt ./DDL/SesionUsuario.sql
@ ./DDL/SesionUsuario.sql

Prompt ./DDL/ConfiguracionReportes.sql
@ ./DDL/ConfiguracionReportes.sql

Prompt ./DDL/ReporteFinanciero.sql
@ ./DDL/ReporteFinanciero.sql

Prompt ./DDL/DetalleReporteFinanciero.sql
@ ./DDL/DetalleReporteFinanciero.sql

Prompt ./DDL/ReporteOcupacion.sql
@ ./DDL/ReporteOcupacion.sql

Prompt ./DDL/DetalleOcupacionPropiedad.sql
@ ./DDL/DetalleOcupacionPropiedad.sql

Prompt ./DDL/HistorialOcupacion.sql
@ ./DDL/HistorialOcupacion.sql

Prompt ./DDL/Indices.sql
@ ./DDL/Indices.sql


Prompt ***Secuencias***
Prompt ./Secuencias/Secuencia_Persona.sql
@ ./Secuencias/Secuencia_Persona.sql

Prompt ./Secuencias/Secuencia_tipoPropiedad.sql
@ ./Secuencias/Secuencia_tipoPropiedad.sql

Prompt ./Secuencias/Secuencia_CaracteristicasPropiedad.sql
@ ./Secuencias/Secuencia_CaracteristicasPropiedad.sql

Prompt ./Secuencias/Secuencia_TipoContrato.sql
@ ./Secuencias/Secuencia_TipoContrato.sql

Prompt ./Secuencias/Secuencia_EstadoContrato.sql
@ ./Secuencias/Secuencia_EstadoContrato.sql

Prompt ./Secuencias/Secuencia_TipoMantenimiento.sql
@ ./Secuencias/Secuencia_TipoMantenimiento.sql

Prompt ./Secuencias/Secuencia_PrioridadMantenimiento.sql
@ ./Secuencias/Secuencia_PrioridadMantenimiento.sql

Prompt ./Secuencias/Secuencia_ProveedorServicio.sql
@ ./Secuencias/Secuencia_ProveedorServicio.sql

Prompt ./Secuencias/Secuencia_MetodosPago.sql
@ ./Secuencias/Secuencia_MetodosPago.sql

Prompt ./Secuencias/Secuencia_RolesSistema.sql
@ ./Secuencias/Secuencia_RolesSistema.sql

Prompt ./Secuencias/Secuencia_PermisoSistema.sql
@ ./Secuencias/Secuencia_PermisoSistema.sql

Prompt ./Secuencias/Secuencia_Propiedad.sql
@ ./Secuencias/Secuencia_Propiedad.sql

Prompt ./Secuencias/Secuencia_Telefono.sql
@ ./Secuencias/Secuencia_Telefono.sql

Prompt ./Secuencias/Secuencia_Propietario.sql
@ ./Secuencias/Secuencia_Propietario.sql

Prompt ./Secuencias/Secuencia_Inquilino.sql
@ ./Secuencias/Secuencia_Inquilino.sql

Prompt ./Secuencias/Secuencia_Referencia.sql
@ ./Secuencias/Secuencia_Referencia.sql

Prompt ./Secuencias/Secuencia_HistorialPrecios.sql
@ ./Secuencias/Secuencia_HistorialPrecios.sql

Prompt ./Secuencias/Secuencia_ImagenPropiedad.sql
@ ./Secuencias/Secuencia_ImagenPropiedad.sql

Prompt ./Secuencias/Secuencia_Documentos.sql
@ ./Secuencias/Secuencia_Documentos.sql

Prompt ./Secuencias/Secuencia_Contrato.sql
@ ./Secuencias/Secuencia_Contrato.sql

Prompt ./Secuencias/Secuencia_Clausulas.sql
@ ./Secuencias/Secuencia_Clausulas.sql

Prompt ./Secuencias/Secuencia_Avales.sql
@ ./Secuencias/Secuencia_Avales.sql

Prompt ./Secuencias/Secuencia_RenovacionContrato.sql
@ ./Secuencias/Secuencia_RenovacionContrato.sql

Prompt ./Secuencias/Secuencia_Transacciones.sql
@ ./Secuencias/Secuencia_Transacciones.sql

Prompt ./Secuencias/Secuencia_CuotasRenta.sql
@ ./Secuencias/Secuencia_CuotasRenta.sql

Prompt ./Secuencias/Secuencia_SolicitudMantenimiento.sql
@ ./Secuencias/Secuencia_SolicitudMantenimiento.sql

Prompt ./Secuencias/Secuencia_UsuarioSistema.sql
@ ./Secuencias/Secuencia_UsuarioSistema.sql

Prompt ./Secuencias/Secuencia_SesionUsuario.sql
@ ./Secuencias/Secuencia_SesionUsuario.sql

Prompt ./Secuencias/Secuencia_ConfiguracionReportes.sql
@ ./Secuencias/Secuencia_ConfiguracionReportes.sql

Prompt ./Secuencias/Secuencia_ReporteFinanciero.sql
@ ./Secuencias/Secuencia_ReporteFinanciero.sql

Prompt ./Secuencias/Secuencia_DetalleReporteFinanciero.sql
@ ./Secuencias/Secuencia_DetalleReporteFinanciero.sql

Prompt ./Secuencias/Secuencia_ReporteOcupacion.sql
@ ./Secuencias/Secuencia_ReporteOcupacion.sql

Prompt ./Secuencias/Secuencia_DetalleOcupacionPropiedad.sql
@ ./Secuencias/Secuencia_DetalleOcupacionPropiedad.sql

Prompt ./Secuencias/Secuencia_HistorialOcupacion.sql
@ ./Secuencias/Secuencia_HistorialOcupacion.sql

Prompt ***DML***


Prompt ./DML/Insert_Persona.sql
@ ./DML/Insert_Persona.sql

Prompt ./DML/Insert_TipoPropiedad.sql
@ ./DML/Insert_TipoPropiedad.sql

Prompt ./DML/Insert_CaracteristicasPropiedad.sql
@ ./DML/Insert_CaracteristicasPropiedad.sql

Prompt ./DML/Insert_TipoContrato.sql
@ ./DML/Insert_TipoContrato.sql

Prompt ./DML/Insert_EstadoContrato.sql
@ ./DML/Insert_EstadoContrato.sql

Prompt ./DML/Insert_TipoMantenimiento.sql
@ ./DML/Insert_TipoMantenimiento.sql

Prompt ./DML/Insert_PrioridadMantenimiento.sql
@ ./DML/Insert_PrioridadMantenimiento.sql

Prompt ./DML/Insert_ProveedorServicio.sql
@ ./DML/Insert_ProveedorServicio.sql

Prompt ./DML/Insert_MetodosPago.sql
@ ./DML/Insert_MetodosPago.sql

Prompt ./DML/Insert_RolesSistema.sql
@ ./DML/Insert_RolesSistema.sql

Prompt ./DML/Insert_PermisoSistema.sql
@ ./DML/Insert_PermisoSistema.sql

Prompt ./DML/Insert_Propiedad.sql
@ ./DML/Insert_Propiedad.sql

Prompt ./DML/Insert_Telefono.sql
@ ./DML/Insert_Telefono.sql

Prompt ./DML/Insert_Propietario.sql
@ ./DML/Insert_Propietario.sql

Prompt ./DML/Insert_Inquilino.sql
@ ./DML/Insert_Inquilino.sql

Prompt ./DML/Insert_Referencia.sql
@ ./DML/Insert_Referencia.sql

Prompt ./DML/Insert_UsuarioSistema.sql
@ ./DML/Insert_UsuarioSistema.sql

Prompt ./DML/Insert_PropietarioPropiedad.sql
@ ./DML/Insert_PropietarioPropiedad.sql

Prompt ./DML/Insert_HistorialPrecios.sql
@ ./DML/Insert_HistorialPrecios.sql

Prompt ./DML/Insert_PropiedadCaracteristicas.sql
@ ./DML/Insert_PropiedadCaracteristicas.sql

Prompt ./DML/Insert_Contrato.sql
@ ./DML/Insert_Contrato.sql

Prompt ./DML/Insert_Clausulas.sql
@ ./DML/Insert_Clausulas.sql

Prompt ./DML/Insert_ReferenciaInquilino.sql
@ ./DML/Insert_ReferenciaInquilino.sql

Prompt ./DML/Insert_Avales.sql
@ ./DML/Insert_Avales.sql

Prompt ./DML/Insert_RenovacionContrato.sql
@ ./DML/Insert_RenovacionContrato.sql

Prompt ./DML/Insert_Transacciones.sql
@ ./DML/Insert_Transacciones.sql

Prompt ./DML/Insert_TransaccionesMetodosPago.sql
@ ./DML/Insert_TransaccionesMetodosPago.sql

Prompt ./DML/Insert_CuotasRenta.sql
@ ./DML/Insert_CuotasRenta.sql

Prompt ./DML/Insert_SolicitudMantenimiento.sql
@ ./DML/Insert_SolicitudMantenimiento.sql

Prompt ./DML/Insert_Documentos.sql
@ ./DML/Insert_Documentos.sql

Prompt ./DML/Insert_RolesSistemaPermisos.sql
@ ./DML/Insert_RolesSistemaPermisos.sql

Prompt ./DML/Insert_SesionUsuario.sql
@ ./DML/Insert_SesionUsuario.sql

Prompt ./DML/Insert_ConfiguracionReportes.sql
@ ./DML/Insert_ConfiguracionReportes.sql

Prompt ./DML/Insert_ReporteFinanciero.sql
@ ./DML/Insert_ReporteFinanciero.sql

Prompt ./DML/Insert_DetalleReporteFinanciero.sql
@ ./DML/Insert_DetalleReporteFinanciero.sql

Prompt ./DML/Insert_ReporteOcupacion.sql
@ ./DML/Insert_ReporteOcupacion.sql

Prompt ./DML/Insert_DetalleOcupacionPropiedad.sql
@ ./DML/Insert_DetalleOcupacionPropiedad.sql

Prompt ./DML/Insert_HistorialOcupacion.sql
@ ./DML/Insert_HistorialOcupacion.sql

Prompt ***Packages***

Prompt ./Packages/Catalog_pkg.sql
@ ./Packages/Catalog_pkg.sql

Prompt ./Packages/Persona_pkg.sql
@ ./Packages/Persona_pkg.sql

Prompt ./Packages/Propiedad_pkg.sql
@ ./Packages/Propiedad_pkg.sql

Prompt ./Packages/Contrato_pkg.sql
@ ./Packages/Contrato_pkg.sql

Prompt ./Packages/core_pkg.sql
@ ./Packages/core_pkg.sql

Prompt ***Views***
Prompt ./Views/vw_InquilinosActivos.sql
@ ./Views/vw_InquilinosActivos.sql

Prompt ./Views/vw_PropiedadesDisponibles.sql
@ ./Views/vw_PropiedadesDisponibles.sql

Prompt ./Views/vw_PropiedadesCompletas.sql
@ ./Views/vw_PropiedadesCompletas.sql

Prompt ./Views/vw_ContratosActivos.sql
@ ./Views/vw_ContratosActivos.sql

Prompt ./Views/vw_ContratosPorVencer.sql
@ ./Views/vw_ContratosPorVencer.sql

Prompt ./Views/vw_PagosPendientes.sql
@ ./Views/vw_PagosPendientes.sql

Prompt ./Views/vw_TransaccionesFinancieras.sql
@ ./Views/vw_TransaccionesFinancieras.sql

Prompt ./Views/vw_DocumentosPorVencer.sql
@ ./Views/vw_DocumentosPorVencer.sql

Prompt ./Views/vw_ResumenFinancieroPropietarios.sql
@ ./Views/vw_ResumenFinancieroPropietarios.sql

Prompt ./Views/vw_ReporteOcupacion.sql
@ ./Views/vw_ReporteOcupacion.sql

COMMIT;

PROMPT ----------------------------------------------------------------------------------
PROMPT    FIN DE EJECUCION DE SCRIPTS
PROMPT ----------------------------------------------------------------------------------

spool off