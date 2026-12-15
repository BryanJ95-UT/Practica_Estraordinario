\set ON_ERROR_STOP on
BEGIN;
SET LOCAL ROLE demo_cliente;
SELECT servicio_id,nombre,precio_base FROM taller.servicio;
DO $$
DECLARE denegado boolean:=false;
BEGIN
 BEGIN UPDATE taller.inventario_refaccion SET existencias=0;
 EXCEPTION WHEN insufficient_privilege THEN denegado:=true; END;
 IF NOT denegado THEN RAISE EXCEPTION 'Cliente pudo modificar inventario'; END IF;
 RAISE NOTICE 'OK: denegacion SQLSTATE 42501 al cliente';
 denegado:=false;
 BEGIN PERFORM * FROM taller.cliente;
 EXCEPTION WHEN insufficient_privilege THEN denegado:=true; END;
 IF NOT denegado THEN RAISE EXCEPTION 'Cliente pudo leer datos personales'; END IF;
END $$;
RESET ROLE;
SET LOCAL ROLE demo_auditor;
SELECT count(*) AS eventos_visibles FROM taller.tb_logs;
DO $$
BEGIN
 BEGIN DELETE FROM taller.tb_logs;
 RAISE EXCEPTION 'Auditor pudo borrar logs';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
SET LOCAL ROLE demo_compras;
INSERT INTO taller.refaccion(categoria_refaccion_id,sku,nombre,precio_venta)
SELECT min(categoria_refaccion_id),'TEST-COMPRAS','Prueba permisos',1 FROM taller.categoria_refaccion;
RESET ROLE;
SET LOCAL ROLE demo_almacen;
INSERT INTO taller.devolucion(prestamo_detalle_id,receptor_id,cantidad_devuelta)
SELECT prestamo_detalle_id,(SELECT min(empleado_id) FROM taller.empleado),1 FROM taller.prestamo_detalle;
RESET ROLE;
SET LOCAL ROLE demo_recepcion;
INSERT INTO taller.cita(vehiculo_id,fecha_programada,motivo)
SELECT min(vehiculo_id),CURRENT_TIMESTAMP,'Prueba permisos' FROM taller.vehiculo;
RESET ROLE;
SET LOCAL ROLE demo_mecanico;
INSERT INTO taller.diagnostico(cita_id,empleado_id,hallazgos,kilometraje)
SELECT c.cita_id,(SELECT min(empleado_id) FROM taller.empleado),'Prueba de rol',1
FROM taller.cita c WHERE c.motivo='Prueba permisos';
UPDATE taller.orden_servicio SET estado='en_proceso';
RESET ROLE;
SET LOCAL ROLE demo_admin;
SELECT count(*) FROM taller.tb_logs;
DO $$
BEGIN
 BEGIN UPDATE taller.tb_logs SET tabla='alterada';
 RAISE EXCEPTION 'Admin funcional pudo alterar auditoria';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
SELECT 'Siete roles y denegacion al cliente: OK' AS resultado;
