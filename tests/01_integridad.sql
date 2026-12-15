\set ON_ERROR_STOP on
BEGIN;
SET LOCAL search_path=taller,pg_catalog;
CREATE FUNCTION pg_temp.comprobar(ok boolean, descripcion text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN IF ok IS DISTINCT FROM true THEN RAISE EXCEPTION 'FALLO: %',descripcion; END IF; END $$;
CREATE FUNCTION pg_temp.rechaza(sentencia text, codigo text) RETURNS void LANGUAGE plpgsql AS $$
DECLARE recibido text;
BEGIN
 BEGIN EXECUTE sentencia;
 EXCEPTION WHEN OTHERS THEN GET STACKED DIAGNOSTICS recibido=RETURNED_SQLSTATE; END;
 IF recibido IS DISTINCT FROM codigo THEN
 RAISE EXCEPTION 'Se esperaba SQLSTATE %, recibido %: %',codigo,recibido,sentencia; END IF;
END $$;
SELECT pg_temp.comprobar((SELECT count(*)=26 FROM information_schema.tables
 WHERE table_schema='taller' AND table_type='BASE TABLE'),'25 entidades mas auditoria');
SELECT pg_temp.comprobar((SELECT total=1070 FROM v_presupuesto_total p JOIN presupuesto b USING(presupuesto_id)
 JOIN diagnostico d USING(diagnostico_id) JOIN cita c USING(cita_id) JOIN vehiculo v USING(vehiculo_id)
 WHERE v.placas='ABC-123-A'),'Total exacto caso A');
SELECT pg_temp.comprobar((SELECT count(*)=1 FROM orden_servicio s JOIN orden_trabajo o USING(orden_id)
 JOIN presupuesto p USING(presupuesto_id) JOIN diagnostico d USING(diagnostico_id)
 JOIN cita c USING(cita_id) JOIN vehiculo v USING(vehiculo_id) WHERE v.placas='ABC-123-A'),'Copia automatica de servicios');
SELECT pg_temp.comprobar((SELECT cantidad_pendiente=2 FROM v_prestamo_pendiente),'Devolucion parcial caso B');
SELECT pg_temp.comprobar((SELECT disponible=3 FROM v_herramienta_disponible WHERE codigo='LLA-001'),'Disponibilidad caso B');
SELECT pg_temp.comprobar((SELECT estado='abierto' FROM prestamo),'Prestamo parcial sigue abierto');
SELECT pg_temp.comprobar((SELECT existencias=19 FROM inventario_refaccion JOIN refaccion USING(refaccion_id)
 WHERE sku='FRE-001'),'Salida neta caso C');
SELECT pg_temp.comprobar((SELECT estado='parcial' FROM solicitud_refaccion),'Solicitud parcial caso C');
SELECT pg_temp.rechaza('UPDATE inventario_refaccion SET existencias=-1','23514');
SELECT pg_temp.rechaza('UPDATE servicio SET precio_base=-0.01','23514');
-- Se crea un borrador de prueba para aislar el CHECK de fechas.
SELECT pg_temp.rechaza($q$INSERT INTO presupuesto(diagnostico_id,version,fecha_emision,vigencia_hasta)
 SELECT diagnostico_id,99,CURRENT_DATE,CURRENT_DATE-1 FROM diagnostico LIMIT 1$q$,'23514');
SELECT pg_temp.rechaza('UPDATE presupuesto_servicio SET precio_unitario=0','23514');
SELECT pg_temp.rechaza('UPDATE orden_servicio SET precio_unitario=0','23514');
SELECT pg_temp.rechaza('UPDATE orden_trabajo SET estado=''cerrada'',fecha_cierre=CURRENT_TIMESTAMP','23514');
SELECT pg_temp.rechaza($q$INSERT INTO devolucion(prestamo_detalle_id,receptor_id,cantidad_devuelta)
 SELECT prestamo_detalle_id,(SELECT min(empleado_id) FROM empleado),3 FROM prestamo_detalle$q$,'23514');
SELECT pg_temp.rechaza($q$INSERT INTO devolucion(prestamo_detalle_id,receptor_id,cantidad_devuelta,fecha)
 SELECT prestamo_detalle_id,(SELECT min(empleado_id) FROM empleado),1,'2000-01-01' FROM prestamo_detalle$q$,'23514');
SELECT pg_temp.rechaza('UPDATE devolucion SET cantidad_devuelta=2','23514');
SELECT pg_temp.rechaza('DELETE FROM entrega_refaccion','23514');
SELECT pg_temp.rechaza('UPDATE herramienta SET cantidad_total=1 WHERE codigo=''LLA-001''','23514');
SELECT pg_temp.rechaza($q$INSERT INTO entrega_refaccion(solicitud_id,despachador_id,receptor_id,
 cantidad_entregada,cantidad_aceptada,cantidad_rechazada)
 SELECT solicitud_id,solicitante_id,solicitante_id,2,2,0 FROM solicitud_refaccion$q$,'23514');
SELECT pg_temp.rechaza($q$INSERT INTO solicitud_refaccion(orden_id,refaccion_id,solicitante_id,cantidad_solicitada)
 SELECT orden_id,refaccion_id,solicitante_id,1 FROM solicitud_refaccion$q$,'23514');
SELECT pg_temp.rechaza($q$INSERT INTO prestamo_detalle(prestamo_id,herramienta_id,cantidad_prestada)
 SELECT p.prestamo_id,h.herramienta_id,10 FROM prestamo p CROSS JOIN herramienta h WHERE h.codigo='TOR-001'$q$,'23514');
SELECT pg_temp.rechaza('DELETE FROM cliente','23503');
SELECT pg_temp.rechaza($q$INSERT INTO prestamo(solicitante_id,autorizador_id,fecha_limite)
 SELECT min(empleado_id),min(empleado_id),CURRENT_TIMESTAMP+interval '1 day' FROM empleado;
 SET CONSTRAINTS ALL IMMEDIATE$q$,'23514');
SELECT pg_temp.rechaza($q$INSERT INTO presupuesto(diagnostico_id,version,vigencia_hasta)
 SELECT min(diagnostico_id),97,CURRENT_DATE+1 FROM diagnostico;
 UPDATE presupuesto SET estado='emitido' WHERE version=97;
 SET CONSTRAINTS ALL IMMEDIATE$q$,'23514');
SELECT pg_temp.rechaza($q$DELETE FROM inventario_refaccion;
 SET CONSTRAINTS ALL IMMEDIATE$q$,'23514');
-- Devolución final, también revertida al terminar las pruebas.
INSERT INTO devolucion(prestamo_detalle_id,receptor_id,cantidad_devuelta)
SELECT prestamo_detalle_id,(SELECT min(empleado_id) FROM empleado),2 FROM prestamo_detalle;
SELECT pg_temp.comprobar((SELECT estado='cerrado' FROM prestamo),'Cierre automatico al devolver todo');
SELECT pg_temp.comprobar((SELECT disponible=5 FROM v_herramienta_disponible WHERE codigo='LLA-001'),'Disponibilidad restituida');
SELECT pg_temp.comprobar(EXISTS(SELECT 1 FROM tb_logs WHERE tabla='orden_trabajo' AND operacion='INSERT'),'Auditoria INSERT orden');
UPDATE orden_trabajo SET estado='en_proceso' WHERE estado='abierta';
SELECT pg_temp.comprobar(EXISTS(SELECT 1 FROM tb_logs WHERE tabla='orden_trabajo' AND operacion='UPDATE'
 AND antes->>'estado'='abierta' AND despues->>'estado'='en_proceso'),'Auditoria antes y despues');
-- Orden sin servicios para probar DELETE sin destruir operaciones del caso.
DO $$
DECLARE d bigint; p bigint; o bigint; r bigint; categoria bigint;
BEGIN
 SELECT min(diagnostico_id) INTO d FROM diagnostico;
 INSERT INTO presupuesto(diagnostico_id,version,vigencia_hasta) VALUES(d,98,CURRENT_DATE+1) RETURNING presupuesto_id INTO p;
 SELECT min(categoria_refaccion_id) INTO categoria FROM categoria_refaccion;
 INSERT INTO refaccion(categoria_refaccion_id,sku,nombre,precio_venta) VALUES(categoria,'TEST-AUDIT','Prueba temporal',1) RETURNING refaccion_id INTO r;
 INSERT INTO presupuesto_refaccion(presupuesto_id,refaccion_id,cantidad,precio_unitario) VALUES(p,r,1,1);
 UPDATE presupuesto SET estado='emitido' WHERE presupuesto_id=p;
 -- Otro diagnóstico evita la restricción de una sola versión aceptada.
 INSERT INTO cita(vehiculo_id,fecha_programada,motivo) SELECT min(vehiculo_id),CURRENT_TIMESTAMP,'Prueba auditoria' FROM vehiculo RETURNING cita_id INTO d;
 INSERT INTO diagnostico(cita_id,empleado_id,hallazgos,kilometraje) SELECT d,min(empleado_id),'Prueba',0 FROM empleado RETURNING diagnostico_id INTO d;
 INSERT INTO presupuesto(diagnostico_id,vigencia_hasta) VALUES(d,CURRENT_DATE+1) RETURNING presupuesto_id INTO p;
 INSERT INTO presupuesto_refaccion(presupuesto_id,refaccion_id,cantidad,precio_unitario) VALUES(p,r,1,1);
 UPDATE presupuesto SET estado='emitido' WHERE presupuesto_id=p;
 UPDATE presupuesto SET estado='aceptado' WHERE presupuesto_id=p;
 INSERT INTO orden_trabajo(presupuesto_id,responsable_id) SELECT p,min(empleado_id) FROM empleado RETURNING orden_id INTO o;
 DELETE FROM orden_trabajo WHERE orden_id=o;
 -- Refacción independiente para probar INSERT, UPDATE y DELETE de inventario.
 INSERT INTO refaccion(categoria_refaccion_id,sku,nombre,precio_venta) VALUES(categoria,'TEST-DELETE','Prueba baja',1) RETURNING refaccion_id INTO r;
 UPDATE inventario_refaccion SET existencias=1 WHERE refaccion_id=r;
 DELETE FROM inventario_refaccion WHERE refaccion_id=r;
 DELETE FROM refaccion WHERE refaccion_id=r;
END $$;
SELECT pg_temp.comprobar((SELECT count(DISTINCT operacion)=3 FROM tb_logs WHERE tabla='orden_trabajo'),'Tres operaciones auditadas en orden');
SELECT pg_temp.comprobar((SELECT count(DISTINCT operacion)=3 FROM tb_logs WHERE tabla='inventario_refaccion'),'Tres operaciones auditadas en inventario');
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
SELECT 'Integridad y auditoria: OK' AS resultado;
