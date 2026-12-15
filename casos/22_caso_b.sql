\set ON_ERROR_STOP on
BEGIN;
SET LOCAL search_path=taller,pg_catalog;
INSERT INTO prestamo(solicitante_id,autorizador_id,fecha_limite)
SELECT m.empleado_id,a.empleado_id,CURRENT_TIMESTAMP+interval '2 days'
FROM empleado m CROSS JOIN empleado a
WHERE m.nombre='Mario Mecanico' AND a.nombre='Alma Almacen'
RETURNING prestamo_id \gset b_
INSERT INTO prestamo_detalle(prestamo_id,herramienta_id,cantidad_prestada)
SELECT :b_prestamo_id,herramienta_id,3 FROM herramienta WHERE codigo='LLA-001'
RETURNING prestamo_detalle_id \gset b_
COMMIT;
-- La devolución parcial se registra como una segunda transacción.
BEGIN;
INSERT INTO taller.devolucion(prestamo_detalle_id,receptor_id,cantidad_devuelta,observaciones)
SELECT :b_prestamo_detalle_id,empleado_id,1,'Devuelve una de las tres llaves, sin daños'
FROM taller.empleado WHERE nombre='Alma Almacen';
COMMIT;
SELECT * FROM taller.v_prestamo_pendiente WHERE prestamo_id=:b_prestamo_id;
SELECT * FROM taller.v_herramienta_disponible WHERE codigo='LLA-001';
-- Esperado: dos pendientes, tres disponibles y préstamo abierto.
