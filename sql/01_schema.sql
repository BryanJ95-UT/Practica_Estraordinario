\set ON_ERROR_STOP on
BEGIN;
CREATE SCHEMA taller;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
SET search_path = taller, pg_catalog;

CREATE TABLE cliente (
 cliente_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 nombre varchar(120) NOT NULL CHECK (btrim(nombre) <> ''),
 telefono varchar(25), correo varchar(254)
);
CREATE TABLE marca (
 marca_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 nombre varchar(60) NOT NULL UNIQUE
);
CREATE TABLE modelo (
 modelo_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 marca_id bigint NOT NULL REFERENCES marca,
 nombre varchar(80) NOT NULL, UNIQUE (marca_id,nombre)
);
CREATE TABLE vehiculo (
 vehiculo_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 cliente_id bigint NOT NULL REFERENCES cliente,
 modelo_id bigint NOT NULL REFERENCES modelo,
 vin varchar(17) NOT NULL UNIQUE CHECK (vin ~ '^[A-HJ-NPR-Z0-9]{17}$'),
 placas varchar(15) NOT NULL UNIQUE,
 anio integer NOT NULL CHECK (anio BETWEEN 1900 AND 2100)
);
CREATE TABLE empleado (
 empleado_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 nombre varchar(120) NOT NULL, puesto varchar(60) NOT NULL,
 activo boolean NOT NULL DEFAULT true
);
CREATE TABLE cita (
 cita_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 vehiculo_id bigint NOT NULL REFERENCES vehiculo,
 empleado_id bigint REFERENCES empleado,
 fecha_programada timestamptz NOT NULL,
 motivo text NOT NULL CHECK (btrim(motivo) <> ''),
 estado varchar(20) NOT NULL DEFAULT 'programada'
 CHECK (estado IN ('programada','atendida','cancelada'))
);
CREATE TABLE diagnostico (
 diagnostico_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 cita_id bigint NOT NULL UNIQUE REFERENCES cita,
 empleado_id bigint NOT NULL REFERENCES empleado,
 fecha timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
 hallazgos text NOT NULL CHECK (btrim(hallazgos) <> ''),
 kilometraje integer NOT NULL CHECK (kilometraje >= 0)
);
CREATE TABLE presupuesto (
 presupuesto_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 diagnostico_id bigint NOT NULL REFERENCES diagnostico,
 version integer NOT NULL DEFAULT 1 CHECK (version > 0),
 fecha_emision date NOT NULL DEFAULT CURRENT_DATE,
 vigencia_hasta date NOT NULL,
 estado varchar(20) NOT NULL DEFAULT 'borrador'
 CHECK (estado IN ('borrador','emitido','aceptado','rechazado')),
 CHECK (vigencia_hasta >= fecha_emision), UNIQUE(diagnostico_id,version)
);
CREATE UNIQUE INDEX presupuesto_un_aceptado ON presupuesto(diagnostico_id) WHERE estado='aceptado';
CREATE TABLE servicio (
 servicio_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 nombre varchar(120) NOT NULL UNIQUE,
 precio_base numeric(12,2) NOT NULL CHECK(precio_base >= 0),
 activo boolean NOT NULL DEFAULT true
);
CREATE TABLE presupuesto_servicio (
 presupuesto_servicio_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 presupuesto_id bigint NOT NULL REFERENCES presupuesto,
 servicio_id bigint NOT NULL REFERENCES servicio,
 cantidad numeric(10,2) NOT NULL CHECK(cantidad > 0),
 precio_unitario numeric(12,2) NOT NULL CHECK(precio_unitario >= 0),
 UNIQUE(presupuesto_id,servicio_id)
);
CREATE TABLE categoria_refaccion (
 categoria_refaccion_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 nombre varchar(80) NOT NULL UNIQUE
);
CREATE TABLE refaccion (
 refaccion_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 categoria_refaccion_id bigint NOT NULL REFERENCES categoria_refaccion,
 sku varchar(40) NOT NULL UNIQUE, nombre varchar(120) NOT NULL,
 precio_venta numeric(12,2) NOT NULL CHECK(precio_venta >= 0)
);
CREATE TABLE inventario_refaccion (
 refaccion_id bigint PRIMARY KEY REFERENCES refaccion,
 existencias integer NOT NULL DEFAULT 0 CHECK(existencias >= 0),
 stock_minimo integer NOT NULL DEFAULT 0 CHECK(stock_minimo >= 0),
 ubicacion varchar(60) NOT NULL DEFAULT 'Por asignar'
);
CREATE TABLE presupuesto_refaccion (
 presupuesto_refaccion_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 presupuesto_id bigint NOT NULL REFERENCES presupuesto,
 refaccion_id bigint NOT NULL REFERENCES refaccion,
 cantidad integer NOT NULL CHECK(cantidad > 0),
 precio_unitario numeric(12,2) NOT NULL CHECK(precio_unitario >= 0),
 UNIQUE(presupuesto_id,refaccion_id)
);
CREATE TABLE orden_trabajo (
 orden_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 presupuesto_id bigint NOT NULL UNIQUE REFERENCES presupuesto,
 responsable_id bigint NOT NULL REFERENCES empleado,
 fecha_apertura timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
 fecha_cierre timestamptz,
 estado varchar(20) NOT NULL DEFAULT 'abierta'
 CHECK(estado IN ('abierta','en_proceso','cerrada','cancelada')),
 CHECK(fecha_cierre IS NULL OR fecha_cierre >= fecha_apertura),
 CHECK((estado IN ('cerrada','cancelada')) = (fecha_cierre IS NOT NULL))
);
CREATE TABLE orden_servicio (
 orden_servicio_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 orden_id bigint NOT NULL REFERENCES orden_trabajo,
 servicio_id bigint NOT NULL REFERENCES servicio,
 empleado_id bigint REFERENCES empleado,
 cantidad numeric(10,2) NOT NULL CHECK(cantidad > 0),
 precio_unitario numeric(12,2) NOT NULL CHECK(precio_unitario >= 0),
 estado varchar(20) NOT NULL DEFAULT 'pendiente'
 CHECK(estado IN ('pendiente','en_proceso','terminado')),
 UNIQUE(orden_id,servicio_id)
);
CREATE TABLE proveedor (
 proveedor_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 nombre varchar(120) NOT NULL, telefono varchar(25), correo varchar(254)
);
CREATE TABLE proveedor_refaccion (
 proveedor_id bigint NOT NULL REFERENCES proveedor,
 refaccion_id bigint NOT NULL REFERENCES refaccion,
 codigo_proveedor varchar(40) NOT NULL,
 costo_referencia numeric(12,2) NOT NULL CHECK(costo_referencia >= 0),
 PRIMARY KEY(proveedor_id,refaccion_id)
);
CREATE TABLE solicitud_refaccion (
 solicitud_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 orden_id bigint NOT NULL REFERENCES orden_trabajo,
 refaccion_id bigint NOT NULL REFERENCES refaccion,
 solicitante_id bigint NOT NULL REFERENCES empleado,
 cantidad_solicitada integer NOT NULL CHECK(cantidad_solicitada > 0),
 fecha timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
 estado varchar(20) NOT NULL DEFAULT 'pendiente'
 CHECK(estado IN ('pendiente','parcial','completa'))
);
CREATE TABLE entrega_refaccion (
 entrega_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 solicitud_id bigint NOT NULL REFERENCES solicitud_refaccion,
 despachador_id bigint NOT NULL REFERENCES empleado,
 receptor_id bigint NOT NULL REFERENCES empleado,
 cantidad_entregada integer NOT NULL CHECK(cantidad_entregada > 0),
 cantidad_aceptada integer NOT NULL CHECK(cantidad_aceptada >= 0),
 cantidad_rechazada integer NOT NULL CHECK(cantidad_rechazada >= 0),
 motivo_rechazo text,
 fecha timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CHECK(cantidad_entregada = cantidad_aceptada + cantidad_rechazada),
 CHECK(cantidad_rechazada=0 OR NULLIF(btrim(motivo_rechazo),'') IS NOT NULL)
);
CREATE TABLE categoria_herramienta (
 categoria_herramienta_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 nombre varchar(80) NOT NULL UNIQUE
);
CREATE TABLE herramienta (
 herramienta_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 categoria_herramienta_id bigint NOT NULL REFERENCES categoria_herramienta,
 codigo varchar(40) NOT NULL UNIQUE, nombre varchar(120) NOT NULL,
 cantidad_total integer NOT NULL CHECK(cantidad_total >= 0),
 cantidad_fuera_servicio integer NOT NULL DEFAULT 0
 CHECK(cantidad_fuera_servicio >= 0 AND cantidad_fuera_servicio <= cantidad_total)
);
CREATE TABLE prestamo (
 prestamo_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 solicitante_id bigint NOT NULL REFERENCES empleado,
 autorizador_id bigint NOT NULL REFERENCES empleado,
 orden_id bigint REFERENCES orden_trabajo,
 fecha_prestamo timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
 fecha_limite timestamptz NOT NULL,
 estado varchar(20) NOT NULL DEFAULT 'abierto' CHECK(estado IN ('abierto','cerrado')),
 CHECK(fecha_limite >= fecha_prestamo)
);
CREATE TABLE prestamo_detalle (
 prestamo_detalle_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 prestamo_id bigint NOT NULL REFERENCES prestamo,
 herramienta_id bigint NOT NULL REFERENCES herramienta,
 cantidad_prestada integer NOT NULL CHECK(cantidad_prestada > 0),
 UNIQUE(prestamo_id,herramienta_id)
);
CREATE TABLE devolucion (
 devolucion_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 prestamo_detalle_id bigint NOT NULL REFERENCES prestamo_detalle,
 receptor_id bigint NOT NULL REFERENCES empleado,
 cantidad_devuelta integer NOT NULL CHECK(cantidad_devuelta > 0),
 fecha timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP, observaciones text
);
CREATE TABLE tb_logs (
 log_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 fecha timestamptz NOT NULL DEFAULT clock_timestamp(),
 usuario_login name NOT NULL, rol_activo text NOT NULL,
 tabla text NOT NULL, operacion varchar(6) NOT NULL
 CHECK(operacion IN ('INSERT','UPDATE','DELETE')),
 antes jsonb, despues jsonb, transaccion bigint NOT NULL
);

-- Índices de claves foráneas de mayor uso operacional.
CREATE INDEX ON vehiculo(cliente_id);
CREATE INDEX ON cita(vehiculo_id);
CREATE INDEX ON diagnostico(empleado_id);
CREATE INDEX ON solicitud_refaccion(orden_id,refaccion_id);
CREATE INDEX ON entrega_refaccion(solicitud_id);
CREATE INDEX ON prestamo_detalle(herramienta_id);
CREATE INDEX ON devolucion(prestamo_detalle_id);
CREATE INDEX ON tb_logs(tabla,fecha);
COMMIT;
