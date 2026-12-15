SELECT version();
SELECT current_database(),current_user,clock_timestamp();
SELECT table_name FROM information_schema.tables
WHERE table_schema='taller' AND table_type='BASE TABLE' ORDER BY table_name;
SELECT rolname,rolcanlogin,rolsuper,rolcreatedb,rolcreaterole
FROM pg_roles WHERE rolname LIKE 'rol\_%' OR rolname LIKE 'demo\_%' ORDER BY rolname;
SELECT * FROM taller.v_presupuesto_total ORDER BY presupuesto_id;
SELECT * FROM taller.v_prestamo_pendiente ORDER BY prestamo_detalle_id;
SELECT * FROM taller.v_herramienta_disponible ORDER BY herramienta_id;
SELECT s.solicitud_id,s.estado,e.cantidad_entregada,e.cantidad_aceptada,e.cantidad_rechazada,e.motivo_rechazo
FROM taller.solicitud_refaccion s JOIN taller.entrega_refaccion e USING(solicitud_id);
SELECT r.sku,i.existencias FROM taller.refaccion r JOIN taller.inventario_refaccion i USING(refaccion_id);
SELECT log_id,fecha,usuario_login,rol_activo,tabla,operacion,antes,despues,transaccion
FROM taller.tb_logs ORDER BY log_id;
