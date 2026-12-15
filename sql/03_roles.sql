\set ON_ERROR_STOP on
\getenv test_password MECAGEST_TEST_PASSWORD
BEGIN;
-- Roles de grupo sin LOGIN y sin atributos administrativos del motor.
CREATE ROLE rol_admin NOLOGIN;
CREATE ROLE rol_recepcion NOLOGIN;
CREATE ROLE rol_mecanico NOLOGIN;
CREATE ROLE rol_almacen NOLOGIN;
CREATE ROLE rol_compras NOLOGIN;
CREATE ROLE rol_auditor NOLOGIN;
CREATE ROLE rol_cliente NOLOGIN;
REVOKE ALL ON DATABASE mecagest FROM PUBLIC;
GRANT CONNECT ON DATABASE mecagest TO rol_admin,rol_recepcion,rol_mecanico,rol_almacen,rol_compras,rol_auditor,rol_cliente;
GRANT USAGE ON SCHEMA taller TO rol_admin,rol_recepcion,rol_mecanico,rol_almacen,rol_compras,rol_auditor,rol_cliente;
REVOKE ALL ON ALL TABLES IN SCHEMA taller FROM PUBLIC;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA taller FROM PUBLIC;
ALTER DEFAULT PRIVILEGES IN SCHEMA taller REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
GRANT SELECT,INSERT,UPDATE,DELETE ON ALL TABLES IN SCHEMA taller TO rol_admin;
REVOKE INSERT,UPDATE,DELETE ON taller.tb_logs FROM rol_admin;
GRANT USAGE,SELECT ON ALL SEQUENCES IN SCHEMA taller TO rol_admin;

GRANT SELECT ON taller.cliente,taller.vehiculo,taller.marca,taller.modelo,taller.empleado,
 taller.cita,taller.diagnostico,taller.presupuesto,taller.presupuesto_servicio,
 taller.presupuesto_refaccion,taller.servicio,taller.refaccion,taller.orden_trabajo,
 taller.orden_servicio,taller.v_presupuesto_total TO rol_recepcion;
GRANT INSERT,UPDATE ON taller.cliente,taller.vehiculo,taller.cita,taller.presupuesto,
 taller.presupuesto_servicio,taller.presupuesto_refaccion,taller.orden_trabajo TO rol_recepcion;
GRANT DELETE ON taller.presupuesto_servicio,taller.presupuesto_refaccion TO rol_recepcion;
GRANT USAGE ON SEQUENCE taller.cliente_cliente_id_seq,taller.vehiculo_vehiculo_id_seq,
 taller.cita_cita_id_seq,taller.presupuesto_presupuesto_id_seq,
 taller.presupuesto_servicio_presupuesto_servicio_id_seq,
 taller.presupuesto_refaccion_presupuesto_refaccion_id_seq,
 taller.orden_trabajo_orden_id_seq TO rol_recepcion;

GRANT SELECT ON taller.vehiculo,taller.cita,taller.empleado,taller.diagnostico,
 taller.presupuesto,taller.presupuesto_servicio,taller.presupuesto_refaccion,
 taller.orden_trabajo,taller.orden_servicio,taller.servicio,taller.refaccion,
 taller.solicitud_refaccion,taller.entrega_refaccion,taller.herramienta,
 taller.prestamo,taller.prestamo_detalle,taller.devolucion,
 taller.v_herramienta_disponible,taller.v_prestamo_pendiente TO rol_mecanico;
GRANT INSERT ON taller.diagnostico,taller.solicitud_refaccion TO rol_mecanico;
GRANT UPDATE(empleado_id,estado) ON taller.orden_servicio TO rol_mecanico;
GRANT UPDATE(estado,fecha_cierre) ON taller.orden_trabajo TO rol_mecanico;
GRANT USAGE ON SEQUENCE taller.diagnostico_diagnostico_id_seq,
 taller.solicitud_refaccion_solicitud_id_seq TO rol_mecanico;

GRANT SELECT ON taller.refaccion,taller.inventario_refaccion,taller.solicitud_refaccion,
 taller.entrega_refaccion,taller.orden_trabajo,taller.empleado,taller.herramienta,
 taller.categoria_herramienta,taller.prestamo,taller.prestamo_detalle,taller.devolucion,
 taller.v_prestamo_pendiente,taller.v_herramienta_disponible TO rol_almacen;
GRANT INSERT ON taller.entrega_refaccion,taller.prestamo,taller.prestamo_detalle,taller.devolucion TO rol_almacen;
GRANT UPDATE(existencias,stock_minimo,ubicacion) ON taller.inventario_refaccion TO rol_almacen;
GRANT UPDATE(cantidad_total,cantidad_fuera_servicio) ON taller.herramienta TO rol_almacen;
GRANT UPDATE(fecha_limite,estado) ON taller.prestamo TO rol_almacen;
GRANT USAGE ON SEQUENCE taller.entrega_refaccion_entrega_id_seq,
 taller.prestamo_prestamo_id_seq,taller.prestamo_detalle_prestamo_detalle_id_seq,
 taller.devolucion_devolucion_id_seq TO rol_almacen;

GRANT SELECT ON taller.proveedor,taller.proveedor_refaccion,taller.categoria_refaccion,
 taller.refaccion,taller.inventario_refaccion TO rol_compras;
GRANT INSERT,UPDATE ON taller.proveedor,taller.proveedor_refaccion,
 taller.categoria_refaccion,taller.refaccion TO rol_compras;
GRANT USAGE ON SEQUENCE taller.proveedor_proveedor_id_seq,
 taller.categoria_refaccion_categoria_refaccion_id_seq,taller.refaccion_refaccion_id_seq TO rol_compras;
GRANT SELECT ON ALL TABLES IN SCHEMA taller TO rol_auditor;
-- Catálogo público de precios; no se exponen clientes, empleados ni costos.
GRANT SELECT ON taller.servicio,taller.refaccion TO rol_cliente;

CREATE ROLE demo_admin LOGIN INHERIT;
CREATE ROLE demo_recepcion LOGIN INHERIT;
CREATE ROLE demo_mecanico LOGIN INHERIT;
CREATE ROLE demo_almacen LOGIN INHERIT;
CREATE ROLE demo_compras LOGIN INHERIT;
CREATE ROLE demo_auditor LOGIN INHERIT;
CREATE ROLE demo_cliente LOGIN INHERIT;
GRANT rol_admin TO demo_admin;
GRANT rol_recepcion TO demo_recepcion;
GRANT rol_mecanico TO demo_mecanico;
GRANT rol_almacen TO demo_almacen;
GRANT rol_compras TO demo_compras;
GRANT rol_auditor TO demo_auditor;
GRANT rol_cliente TO demo_cliente;
SELECT format('ALTER ROLE %I PASSWORD %L',rolname, :'test_password')
FROM pg_roles WHERE rolname IN ('demo_admin','demo_recepcion','demo_mecanico',
 'demo_almacen','demo_compras','demo_auditor','demo_cliente')
\gexec
ALTER ROLE demo_admin IN DATABASE mecagest SET search_path=taller,pg_catalog;
ALTER ROLE demo_recepcion IN DATABASE mecagest SET search_path=taller,pg_catalog;
ALTER ROLE demo_mecanico IN DATABASE mecagest SET search_path=taller,pg_catalog;
ALTER ROLE demo_almacen IN DATABASE mecagest SET search_path=taller,pg_catalog;
ALTER ROLE demo_compras IN DATABASE mecagest SET search_path=taller,pg_catalog;
ALTER ROLE demo_auditor IN DATABASE mecagest SET search_path=taller,pg_catalog;
ALTER ROLE demo_cliente IN DATABASE mecagest SET search_path=taller,pg_catalog;
COMMIT;
