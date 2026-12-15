\set ON_ERROR_STOP on
-- Ejecutar una vez sobre la carga inicial. Los datos son ejemplos, no el enunciado original.
BEGIN;
SET LOCAL search_path=taller,pg_catalog;
INSERT INTO cita(vehiculo_id,empleado_id,fecha_programada,motivo,estado)
SELECT v.vehiculo_id,e.empleado_id,CURRENT_TIMESTAMP,'Mantenimiento de aceite','atendida'
FROM vehiculo v CROSS JOIN empleado e WHERE v.placas='ABC-123-A' AND e.nombre='Mario Mecanico'
RETURNING cita_id \gset a_
INSERT INTO diagnostico(cita_id,empleado_id,hallazgos,kilometraje)
SELECT :a_cita_id,empleado_id,'Aceite degradado; reemplazar cuatro litros.',85000
FROM empleado WHERE nombre='Mario Mecanico' RETURNING diagnostico_id \gset a_
INSERT INTO presupuesto(diagnostico_id,vigencia_hasta)
VALUES(:a_diagnostico_id,CURRENT_DATE+15) RETURNING presupuesto_id \gset a_
INSERT INTO presupuesto_servicio(presupuesto_id,servicio_id,cantidad,precio_unitario)
SELECT :a_presupuesto_id,servicio_id,1,precio_base FROM servicio WHERE nombre='Cambio de aceite';
INSERT INTO presupuesto_refaccion(presupuesto_id,refaccion_id,cantidad,precio_unitario)
SELECT :a_presupuesto_id,refaccion_id,4,precio_venta FROM refaccion WHERE sku='ACE-001';
UPDATE presupuesto SET estado='emitido' WHERE presupuesto_id=:a_presupuesto_id;
UPDATE presupuesto SET estado='aceptado' WHERE presupuesto_id=:a_presupuesto_id;
INSERT INTO orden_trabajo(presupuesto_id,responsable_id)
SELECT :a_presupuesto_id,empleado_id FROM empleado WHERE nombre='Rosa Responsable'
RETURNING orden_id \gset a_
COMMIT;
SELECT * FROM taller.v_presupuesto_total WHERE presupuesto_id=:a_presupuesto_id;
-- Total esperado: 350 + 4*180 = 1070.00.
SELECT * FROM taller.orden_servicio WHERE orden_id=:a_orden_id;
