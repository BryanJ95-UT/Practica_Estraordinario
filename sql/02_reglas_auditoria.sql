\set ON_ERROR_STOP on
BEGIN;
SET search_path = taller, pg_catalog;

CREATE FUNCTION auditar() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog,taller AS $$
BEGIN
 INSERT INTO taller.tb_logs(usuario_login,rol_activo,tabla,operacion,antes,despues,transaccion)
 VALUES(session_user, COALESCE(NULLIF(current_setting('role'),'none'),session_user::text),
 TG_TABLE_NAME,TG_OP,CASE WHEN TG_OP<>'INSERT' THEN to_jsonb(OLD) END,
 CASE WHEN TG_OP<>'DELETE' THEN to_jsonb(NEW) END,txid_current());
 RETURN NULL;
END $$;
CREATE TRIGGER auditar_orden AFTER INSERT OR UPDATE OR DELETE ON orden_trabajo
FOR EACH ROW EXECUTE FUNCTION auditar();
CREATE TRIGGER auditar_inventario AFTER INSERT OR UPDATE OR DELETE ON inventario_refaccion
FOR EACH ROW EXECUTE FUNCTION auditar();

CREATE FUNCTION crear_inventario() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog,taller AS $$
BEGIN
 INSERT INTO taller.inventario_refaccion(refaccion_id) VALUES(NEW.refaccion_id);
 RETURN NEW;
END $$;
CREATE TRIGGER refaccion_inventario AFTER INSERT ON refaccion
FOR EACH ROW EXECUTE FUNCTION crear_inventario();
CREATE FUNCTION exigir_inventario() RETURNS trigger LANGUAGE plpgsql
SET search_path = pg_catalog,taller AS $$
DECLARE id bigint;
BEGIN
 id := CASE WHEN TG_OP='DELETE' THEN OLD.refaccion_id ELSE NEW.refaccion_id END;
 IF EXISTS(SELECT 1 FROM taller.refaccion WHERE refaccion_id=id)
 AND NOT EXISTS(SELECT 1 FROM taller.inventario_refaccion WHERE refaccion_id=id) THEN
 RAISE EXCEPTION 'La refaccion % requiere inventario',id USING ERRCODE='23514';
 END IF;
 RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER inventario_obligatorio AFTER DELETE OR UPDATE ON inventario_refaccion
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION exigir_inventario();

CREATE FUNCTION proteger_presupuesto() RETURNS trigger LANGUAGE plpgsql
SET search_path = pg_catalog,taller AS $$
BEGIN
 IF TG_OP='UPDATE' AND OLD.estado<>'borrador' THEN
  IF (to_jsonb(NEW)-'estado') IS DISTINCT FROM (to_jsonb(OLD)-'estado') THEN
   RAISE EXCEPTION 'El presupuesto emitido es inmutable' USING ERRCODE='23514';
  END IF;
  IF NEW.estado<>OLD.estado AND NOT (OLD.estado='emitido' AND NEW.estado IN ('aceptado','rechazado')) THEN
   RAISE EXCEPTION 'Transicion de presupuesto invalida' USING ERRCODE='23514';
  END IF;
 END IF;
 IF TG_OP='UPDATE' AND OLD.estado='borrador' AND NEW.estado NOT IN ('borrador','emitido') THEN
  RAISE EXCEPTION 'Primero debe emitirse el presupuesto' USING ERRCODE='23514';
 END IF;
 IF TG_OP='INSERT' AND NEW.estado<>'borrador' THEN
  RAISE EXCEPTION 'El presupuesto debe comenzar en borrador' USING ERRCODE='23514';
 END IF;
 IF NEW.estado='aceptado' AND NEW.vigencia_hasta<CURRENT_DATE THEN
  RAISE EXCEPTION 'Presupuesto vencido' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER presupuesto_estado BEFORE INSERT OR UPDATE ON presupuesto
FOR EACH ROW EXECUTE FUNCTION proteger_presupuesto();
CREATE FUNCTION proteger_partida() RETURNS trigger LANGUAGE plpgsql
SET search_path = pg_catalog,taller AS $$
DECLARE id bigint; e text;
BEGIN
 IF TG_OP='UPDATE' AND NEW.presupuesto_id<>OLD.presupuesto_id THEN
  RAISE EXCEPTION 'No se puede trasladar una partida' USING ERRCODE='23514';
 END IF;
 id:=CASE WHEN TG_OP='DELETE' THEN OLD.presupuesto_id ELSE NEW.presupuesto_id END;
 SELECT estado INTO e FROM taller.presupuesto WHERE presupuesto_id=id FOR UPDATE;
 IF e<>'borrador' THEN
  RAISE EXCEPTION 'Solo se editan partidas de borradores' USING ERRCODE='23514';
 END IF;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER partida_servicio BEFORE INSERT OR UPDATE OR DELETE ON presupuesto_servicio
FOR EACH ROW EXECUTE FUNCTION proteger_partida();
CREATE TRIGGER partida_refaccion BEFORE INSERT OR UPDATE OR DELETE ON presupuesto_refaccion
FOR EACH ROW EXECUTE FUNCTION proteger_partida();
CREATE FUNCTION exigir_partidas() RETURNS trigger LANGUAGE plpgsql
SET search_path = pg_catalog,taller AS $$
BEGIN
 IF EXISTS(SELECT 1 FROM taller.presupuesto WHERE presupuesto_id=NEW.presupuesto_id AND estado<>'borrador')
 AND NOT EXISTS(SELECT 1 FROM taller.presupuesto_servicio WHERE presupuesto_id=NEW.presupuesto_id)
 AND NOT EXISTS(SELECT 1 FROM taller.presupuesto_refaccion WHERE presupuesto_id=NEW.presupuesto_id) THEN
  RAISE EXCEPTION 'Un presupuesto emitido requiere partidas' USING ERRCODE='23514';
 END IF;
 RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER presupuesto_con_partidas AFTER INSERT OR UPDATE ON presupuesto
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION exigir_partidas();

CREATE FUNCTION validar_orden() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog,taller AS $$
DECLARE e text; vencimiento date;
BEGIN
 IF TG_OP='UPDATE' THEN
  IF NEW.presupuesto_id<>OLD.presupuesto_id OR NEW.fecha_apertura<>OLD.fecha_apertura
  OR NEW.orden_id<>OLD.orden_id THEN
   RAISE EXCEPTION 'No se cambia el origen de la orden' USING ERRCODE='23514';
  END IF;
  IF OLD.estado IN ('cerrada','cancelada') AND NEW IS DISTINCT FROM OLD THEN
   RAISE EXCEPTION 'Orden finalizada' USING ERRCODE='23514';
  END IF;
 ELSE
  IF NEW.estado<>'abierta' THEN RAISE EXCEPTION 'La orden debe iniciar abierta' USING ERRCODE='23514'; END IF;
 END IF;
 SELECT estado,vigencia_hasta INTO e,vencimiento FROM taller.presupuesto
 WHERE presupuesto_id=NEW.presupuesto_id FOR UPDATE;
 IF e IS DISTINCT FROM 'aceptado' THEN
  RAISE EXCEPTION 'Se requiere presupuesto aceptado' USING ERRCODE='23514';
 END IF;
 IF TG_OP='INSERT' AND NEW.fecha_apertura::date>vencimiento THEN
  RAISE EXCEPTION 'Presupuesto vencido al abrir orden' USING ERRCODE='23514';
 END IF;
 IF NEW.estado='cerrada' AND EXISTS(SELECT 1 FROM taller.orden_servicio
 WHERE orden_id=NEW.orden_id AND estado<>'terminado') THEN
  RAISE EXCEPTION 'Hay servicios pendientes' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER orden_valida BEFORE INSERT OR UPDATE ON orden_trabajo
FOR EACH ROW EXECUTE FUNCTION validar_orden();
CREATE FUNCTION copiar_servicios() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog,taller AS $$
BEGIN
 INSERT INTO taller.orden_servicio(orden_id,servicio_id,cantidad,precio_unitario)
 SELECT NEW.orden_id,servicio_id,cantidad,precio_unitario FROM taller.presupuesto_servicio
 WHERE presupuesto_id=NEW.presupuesto_id;
 RETURN NEW;
END $$;
CREATE TRIGGER orden_copiar AFTER INSERT ON orden_trabajo
FOR EACH ROW EXECUTE FUNCTION copiar_servicios();
CREATE FUNCTION validar_servicio_orden() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog,taller AS $$
DECLARE p bigint; e text;
BEGIN
 IF TG_OP='UPDATE' AND (NEW.orden_id<>OLD.orden_id OR NEW.servicio_id<>OLD.servicio_id) THEN
 RAISE EXCEPTION 'No se cambia el origen del servicio' USING ERRCODE='23514'; END IF;
 SELECT presupuesto_id,estado INTO p,e FROM taller.orden_trabajo WHERE orden_id=NEW.orden_id FOR UPDATE;
 IF e NOT IN ('abierta','en_proceso') THEN RAISE EXCEPTION 'Orden finalizada' USING ERRCODE='23514'; END IF;
 IF NOT EXISTS(SELECT 1 FROM taller.presupuesto_servicio WHERE presupuesto_id=p
 AND servicio_id=NEW.servicio_id AND cantidad=NEW.cantidad AND precio_unitario=NEW.precio_unitario) THEN
 RAISE EXCEPTION 'Servicio o precio no autorizado' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER servicio_autorizado BEFORE INSERT OR UPDATE ON orden_servicio
FOR EACH ROW EXECUTE FUNCTION validar_servicio_orden();

CREATE FUNCTION validar_solicitud() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog,taller AS $$
DECLARE p bigint; e text; aprobada integer; solicitada bigint;
BEGIN
 IF TG_OP='UPDATE' THEN
  IF (to_jsonb(NEW)-'estado') IS DISTINCT FROM (to_jsonb(OLD)-'estado') THEN
  RAISE EXCEPTION 'Solicitud inmutable; registre otra solicitud' USING ERRCODE='23514'; END IF;
  SELECT CASE WHEN COALESCE(sum(cantidad_aceptada),0)=0 THEN 'pendiente'
   WHEN sum(cantidad_aceptada)<NEW.cantidad_solicitada THEN 'parcial' ELSE 'completa' END
  INTO e FROM taller.entrega_refaccion WHERE solicitud_id=NEW.solicitud_id;
  IF NEW.estado<>e THEN RAISE EXCEPTION 'Estado de solicitud calculado' USING ERRCODE='23514'; END IF;
  RETURN NEW;
 END IF;
 IF NEW.estado<>'pendiente' THEN RAISE EXCEPTION 'Solicitud debe iniciar pendiente' USING ERRCODE='23514'; END IF;
 SELECT presupuesto_id,estado INTO p,e FROM taller.orden_trabajo WHERE orden_id=NEW.orden_id FOR UPDATE;
 IF e NOT IN ('abierta','en_proceso') THEN RAISE EXCEPTION 'Orden finalizada' USING ERRCODE='23514'; END IF;
 SELECT cantidad INTO aprobada FROM taller.presupuesto_refaccion WHERE presupuesto_id=p AND refaccion_id=NEW.refaccion_id;
 SELECT COALESCE(sum(cantidad_solicitada),0) INTO solicitada FROM taller.solicitud_refaccion
 WHERE orden_id=NEW.orden_id AND refaccion_id=NEW.refaccion_id;
 IF aprobada IS NULL OR solicitada+NEW.cantidad_solicitada>aprobada THEN
 RAISE EXCEPTION 'Cantidad de refacciones no autorizada' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER solicitud_autorizada BEFORE INSERT OR UPDATE ON solicitud_refaccion
FOR EACH ROW EXECUTE FUNCTION validar_solicitud();
CREATE FUNCTION procesar_entrega() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog,taller AS $$
DECLARE s taller.solicitud_refaccion%ROWTYPE; aceptadas bigint; stock integer; e text;
BEGIN
 SELECT * INTO STRICT s FROM taller.solicitud_refaccion WHERE solicitud_id=NEW.solicitud_id FOR UPDATE;
 SELECT estado INTO e FROM taller.orden_trabajo WHERE orden_id=s.orden_id FOR UPDATE;
 IF e NOT IN ('abierta','en_proceso') THEN RAISE EXCEPTION 'Orden finalizada' USING ERRCODE='23514'; END IF;
 IF NEW.fecha<s.fecha THEN RAISE EXCEPTION 'Entrega anterior a solicitud' USING ERRCODE='23514'; END IF;
 SELECT COALESCE(sum(cantidad_aceptada),0) INTO aceptadas FROM taller.entrega_refaccion WHERE solicitud_id=s.solicitud_id;
 IF NEW.cantidad_entregada>s.cantidad_solicitada-aceptadas THEN
 RAISE EXCEPTION 'Entrega supera cantidad pendiente' USING ERRCODE='23514'; END IF;
 SELECT existencias INTO STRICT stock FROM taller.inventario_refaccion WHERE refaccion_id=s.refaccion_id FOR UPDATE;
 IF stock<NEW.cantidad_entregada THEN RAISE EXCEPTION 'Existencias insuficientes para entrega' USING ERRCODE='23514'; END IF;
 UPDATE taller.inventario_refaccion SET existencias=existencias-NEW.cantidad_aceptada WHERE refaccion_id=s.refaccion_id;
 RETURN NEW;
END $$;
CREATE TRIGGER entrega_stock BEFORE INSERT ON entrega_refaccion
FOR EACH ROW EXECUTE FUNCTION procesar_entrega();
CREATE FUNCTION actualizar_solicitud() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog,taller AS $$
BEGIN
 UPDATE taller.solicitud_refaccion s SET estado=CASE
 WHEN (SELECT sum(cantidad_aceptada) FROM taller.entrega_refaccion WHERE solicitud_id=s.solicitud_id)=0 THEN 'pendiente'
 WHEN (SELECT sum(cantidad_aceptada) FROM taller.entrega_refaccion WHERE solicitud_id=s.solicitud_id)<s.cantidad_solicitada THEN 'parcial'
 ELSE 'completa' END WHERE s.solicitud_id=NEW.solicitud_id;
 RETURN NEW;
END $$;
CREATE TRIGGER entrega_estado AFTER INSERT ON entrega_refaccion
FOR EACH ROW EXECUTE FUNCTION actualizar_solicitud();

CREATE VIEW v_prestamo_pendiente AS
SELECT d.prestamo_detalle_id,d.prestamo_id,d.herramienta_id,d.cantidad_prestada,
 d.cantidad_prestada-COALESCE(sum(v.cantidad_devuelta),0) AS cantidad_pendiente
FROM prestamo_detalle d LEFT JOIN devolucion v USING(prestamo_detalle_id)
GROUP BY d.prestamo_detalle_id;
CREATE VIEW v_herramienta_disponible AS
SELECT h.herramienta_id,h.codigo,h.nombre,h.cantidad_total,h.cantidad_fuera_servicio,
 h.cantidad_total-h.cantidad_fuera_servicio-COALESCE(sum(p.cantidad_pendiente),0) AS disponible
FROM herramienta h LEFT JOIN v_prestamo_pendiente p USING(herramienta_id)
GROUP BY h.herramienta_id;

CREATE FUNCTION validar_prestamo() RETURNS trigger LANGUAGE plpgsql
SET search_path = pg_catalog,taller AS $$
DECLARE esperado text;
BEGIN
 IF TG_OP='INSERT' THEN
  IF NEW.estado<>'abierto' THEN RAISE EXCEPTION 'Prestamo debe iniciar abierto' USING ERRCODE='23514'; END IF;
 ELSE
  IF (to_jsonb(NEW)-'estado'-'fecha_limite') IS DISTINCT FROM (to_jsonb(OLD)-'estado'-'fecha_limite') THEN
  RAISE EXCEPTION 'No se cambia el origen del prestamo' USING ERRCODE='23514'; END IF;
  SELECT CASE WHEN EXISTS(SELECT 1 FROM taller.v_prestamo_pendiente
  WHERE prestamo_id=NEW.prestamo_id AND cantidad_pendiente>0) THEN 'abierto' ELSE 'cerrado' END INTO esperado;
  IF NEW.estado<>esperado THEN RAISE EXCEPTION 'Estado del prestamo calculado por devoluciones' USING ERRCODE='23514'; END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER prestamo_estado BEFORE INSERT OR UPDATE ON prestamo
FOR EACH ROW EXECUTE FUNCTION validar_prestamo();
CREATE FUNCTION exigir_detalle_prestamo() RETURNS trigger LANGUAGE plpgsql
SET search_path = pg_catalog,taller AS $$
BEGIN
 IF NOT EXISTS(SELECT 1 FROM taller.prestamo_detalle WHERE prestamo_id=NEW.prestamo_id) THEN
 RAISE EXCEPTION 'Prestamo sin herramientas' USING ERRCODE='23514'; END IF;
 RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER prestamo_con_detalles AFTER INSERT ON prestamo
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION exigir_detalle_prestamo();
CREATE FUNCTION validar_prestamo_detalle() RETURNS trigger LANGUAGE plpgsql
SET search_path = pg_catalog,taller AS $$
DECLARE e text; libres bigint;
BEGIN
 SELECT estado INTO e FROM taller.prestamo WHERE prestamo_id=NEW.prestamo_id FOR UPDATE;
 IF e<>'abierto' THEN RAISE EXCEPTION 'Prestamo cerrado' USING ERRCODE='23514'; END IF;
 PERFORM 1 FROM taller.herramienta WHERE herramienta_id=NEW.herramienta_id FOR UPDATE;
 SELECT disponible INTO libres FROM taller.v_herramienta_disponible WHERE herramienta_id=NEW.herramienta_id;
 IF NEW.cantidad_prestada>libres THEN RAISE EXCEPTION 'Herramientas insuficientes' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER prestamo_disponibilidad BEFORE INSERT ON prestamo_detalle
FOR EACH ROW EXECUTE FUNCTION validar_prestamo_detalle();
CREATE FUNCTION validar_capacidad_herramienta() RETURNS trigger LANGUAGE plpgsql
SET search_path = pg_catalog,taller AS $$
DECLARE pendientes bigint;
BEGIN
 SELECT COALESCE(sum(cantidad_pendiente),0) INTO pendientes FROM taller.v_prestamo_pendiente WHERE herramienta_id=OLD.herramienta_id;
 IF NEW.cantidad_total-NEW.cantidad_fuera_servicio<pendientes THEN
 RAISE EXCEPTION 'Capacidad inferior a herramientas prestadas' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER herramienta_capacidad BEFORE UPDATE ON herramienta
FOR EACH ROW EXECUTE FUNCTION validar_capacidad_herramienta();
CREATE FUNCTION procesar_devolucion() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog,taller AS $$
DECLARE d taller.prestamo_detalle%ROWTYPE; inicio timestamptz; pendiente bigint; p bigint;
BEGIN
 SELECT prestamo_id INTO STRICT p FROM taller.prestamo_detalle WHERE prestamo_detalle_id=NEW.prestamo_detalle_id;
 SELECT fecha_prestamo INTO inicio FROM taller.prestamo WHERE prestamo_id=p FOR UPDATE;
 SELECT * INTO STRICT d FROM taller.prestamo_detalle WHERE prestamo_detalle_id=NEW.prestamo_detalle_id FOR UPDATE;
 PERFORM 1 FROM taller.herramienta WHERE herramienta_id=d.herramienta_id FOR UPDATE;
 SELECT cantidad_pendiente INTO pendiente FROM taller.v_prestamo_pendiente WHERE prestamo_detalle_id=d.prestamo_detalle_id;
 IF NEW.cantidad_devuelta>pendiente THEN RAISE EXCEPTION 'Devolucion supera prestamo pendiente' USING ERRCODE='23514'; END IF;
 IF NEW.fecha<inicio THEN RAISE EXCEPTION 'Devolucion anterior al prestamo' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER devolucion_valida BEFORE INSERT ON devolucion
FOR EACH ROW EXECUTE FUNCTION procesar_devolucion();
CREATE FUNCTION cerrar_prestamo() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog,taller AS $$
DECLARE p bigint;
BEGIN
 SELECT prestamo_id INTO p FROM taller.prestamo_detalle WHERE prestamo_detalle_id=NEW.prestamo_detalle_id;
 UPDATE taller.prestamo SET estado=CASE WHEN EXISTS(SELECT 1 FROM taller.v_prestamo_pendiente
 WHERE prestamo_id=p AND cantidad_pendiente>0) THEN 'abierto' ELSE 'cerrado' END WHERE prestamo_id=p;
 RETURN NEW;
END $$;
CREATE TRIGGER devolucion_cierre AFTER INSERT ON devolucion
FOR EACH ROW EXECUTE FUNCTION cerrar_prestamo();
CREATE FUNCTION impedir_cambio_historico() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 RAISE EXCEPTION 'Operacion historica: no se permite % en %',TG_OP,TG_TABLE_NAME USING ERRCODE='23514';
END $$;
CREATE TRIGGER entrega_inmutable BEFORE UPDATE OR DELETE ON entrega_refaccion
FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();
CREATE TRIGGER devolucion_inmutable BEFORE UPDATE OR DELETE ON devolucion
FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();
CREATE TRIGGER detalle_inmutable BEFORE UPDATE OR DELETE ON prestamo_detalle
FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();
CREATE TRIGGER prestamo_conservar BEFORE DELETE ON prestamo
FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();
CREATE TRIGGER solicitud_conservar BEFORE DELETE ON solicitud_refaccion
FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();
CREATE TRIGGER servicio_conservar BEFORE DELETE ON orden_servicio
FOR EACH ROW EXECUTE FUNCTION impedir_cambio_historico();

CREATE VIEW v_presupuesto_total AS
SELECT p.presupuesto_id,p.estado,
 COALESCE((SELECT sum(cantidad*precio_unitario) FROM presupuesto_servicio s WHERE s.presupuesto_id=p.presupuesto_id),0)
 +COALESCE((SELECT sum(cantidad*precio_unitario) FROM presupuesto_refaccion r WHERE r.presupuesto_id=p.presupuesto_id),0) AS total
FROM presupuesto p;
COMMIT;
