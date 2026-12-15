\set ON_ERROR_STOP on
BEGIN;
SET LOCAL search_path=taller,pg_catalog;
INSERT INTO cita(vehiculo_id,fecha_programada,motivo,estado)
SELECT vehiculo_id,CURRENT_TIMESTAMP,'Revision de frenos','atendida'
FROM vehiculo WHERE placas='DEF-456-B' RETURNING cita_id \gset c_
INSERT INTO diagnostico(cita_id,empleado_id,hallazgos,kilometraje)
SELECT :c_cita_id,empleado_id,'Reemplazar dos juegos de balatas',100000
FROM empleado WHERE nombre='Mario Mecanico' RETURNING diagnostico_id \gset c_
INSERT INTO presupuesto(diagnostico_id,vigencia_hasta)
VALUES(:c_diagnostico_id,CURRENT_DATE+15) RETURNING presupuesto_id \gset c_
INSERT INTO presupuesto_servicio(presupuesto_id,servicio_id,cantidad,precio_unitario)
SELECT :c_presupuesto_id,servicio_id,1,precio_base FROM servicio WHERE nombre='Servicio de frenos';
INSERT INTO presupuesto_refaccion(presupuesto_id,refaccion_id,cantidad,precio_unitario)
SELECT :c_presupuesto_id,refaccion_id,2,precio_venta FROM refaccion WHERE sku='FRE-001';
UPDATE presupuesto SET estado='emitido' WHERE presupuesto_id=:c_presupuesto_id;
UPDATE presupuesto SET estado='aceptado' WHERE presupuesto_id=:c_presupuesto_id;
INSERT INTO orden_trabajo(presupuesto_id,responsable_id)
SELECT :c_presupuesto_id,empleado_id FROM empleado WHERE nombre='Rosa Responsable'
RETURNING orden_id \gset c_
INSERT INTO solicitud_refaccion(orden_id,refaccion_id,solicitante_id,cantidad_solicitada)
SELECT :c_orden_id,r.refaccion_id,e.empleado_id,2 FROM refaccion r CROSS JOIN empleado e
WHERE r.sku='FRE-001' AND e.nombre='Mario Mecanico' RETURNING solicitud_id \gset c_
COMMIT;
BEGIN;
INSERT INTO taller.entrega_refaccion(solicitud_id,despachador_id,receptor_id,
 cantidad_entregada,cantidad_aceptada,cantidad_rechazada,motivo_rechazo)
SELECT :c_solicitud_id,a.empleado_id,m.empleado_id,2,1,1,'Un juego no corresponde al modelo'
FROM taller.empleado a CROSS JOIN taller.empleado m
WHERE a.nombre='Alma Almacen' AND m.nombre='Mario Mecanico';
COMMIT;
SELECT s.solicitud_id,s.estado,i.existencias FROM taller.solicitud_refaccion s
JOIN taller.inventario_refaccion i USING(refaccion_id) WHERE s.solicitud_id=:c_solicitud_id;
-- Esperado: parcial, una aceptada, una rechazada y 19 juegos en almacén.
