# Diccionario SQL — Mecagest

Generado desde los catálogos de PostgreSQL a partir de los scripts del proyecto. Incluye 25 entidades y `tb_logs`.


## categoria_herramienta

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| categoria_herramienta_id | bigint | No | GENERATED ALWAYS AS IDENTITY | categoria_herramienta_categoria_herramienta_id_not_null: NOT NULL categoria_herramienta_id; categoria_herramienta_pkey: PRIMARY KEY (categoria_herramienta_id) |
| nombre | character varying(80) | No | — | categoria_herramienta_nombre_key: UNIQUE (nombre); categoria_herramienta_nombre_not_null: NOT NULL nombre |

## categoria_refaccion

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| categoria_refaccion_id | bigint | No | GENERATED ALWAYS AS IDENTITY | categoria_refaccion_categoria_refaccion_id_not_null: NOT NULL categoria_refaccion_id; categoria_refaccion_pkey: PRIMARY KEY (categoria_refaccion_id) |
| nombre | character varying(80) | No | — | categoria_refaccion_nombre_key: UNIQUE (nombre); categoria_refaccion_nombre_not_null: NOT NULL nombre |

## cita

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| cita_id | bigint | No | GENERATED ALWAYS AS IDENTITY | cita_cita_id_not_null: NOT NULL cita_id; cita_pkey: PRIMARY KEY (cita_id) |
| vehiculo_id | bigint | No | — | cita_vehiculo_id_fkey: FOREIGN KEY (vehiculo_id) REFERENCES vehiculo(vehiculo_id); cita_vehiculo_id_not_null: NOT NULL vehiculo_id |
| empleado_id | bigint | Sí | — | cita_empleado_id_fkey: FOREIGN KEY (empleado_id) REFERENCES empleado(empleado_id) |
| fecha_programada | timestamp with time zone | No | — | cita_fecha_programada_not_null: NOT NULL fecha_programada |
| motivo | text | No | — | cita_motivo_check: CHECK ((btrim(motivo) <> ''::text)); cita_motivo_not_null: NOT NULL motivo |
| estado | character varying(20) | No | 'programada'::character varying | cita_estado_check: CHECK (((estado)::text = ANY ((ARRAY['programada'::character varying, 'atendida'::character varying, 'cancelada'::character varying])::text[]))); cita_estado_not_null: NOT NULL estado |

## cliente

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| cliente_id | bigint | No | GENERATED ALWAYS AS IDENTITY | cliente_cliente_id_not_null: NOT NULL cliente_id; cliente_pkey: PRIMARY KEY (cliente_id) |
| nombre | character varying(120) | No | — | cliente_nombre_check: CHECK ((btrim((nombre)::text) <> ''::text)); cliente_nombre_not_null: NOT NULL nombre |
| telefono | character varying(25) | Sí | — | — |
| correo | character varying(254) | Sí | — | — |

## devolucion

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| devolucion_id | bigint | No | GENERATED ALWAYS AS IDENTITY | devolucion_devolucion_id_not_null: NOT NULL devolucion_id; devolucion_pkey: PRIMARY KEY (devolucion_id) |
| prestamo_detalle_id | bigint | No | — | devolucion_prestamo_detalle_id_fkey: FOREIGN KEY (prestamo_detalle_id) REFERENCES prestamo_detalle(prestamo_detalle_id); devolucion_prestamo_detalle_id_not_null: NOT NULL prestamo_detalle_id |
| receptor_id | bigint | No | — | devolucion_receptor_id_fkey: FOREIGN KEY (receptor_id) REFERENCES empleado(empleado_id); devolucion_receptor_id_not_null: NOT NULL receptor_id |
| cantidad_devuelta | integer | No | — | devolucion_cantidad_devuelta_check: CHECK ((cantidad_devuelta > 0)); devolucion_cantidad_devuelta_not_null: NOT NULL cantidad_devuelta |
| fecha | timestamp with time zone | No | CURRENT_TIMESTAMP | devolucion_fecha_not_null: NOT NULL fecha |
| observaciones | text | Sí | — | — |

## diagnostico

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| diagnostico_id | bigint | No | GENERATED ALWAYS AS IDENTITY | diagnostico_diagnostico_id_not_null: NOT NULL diagnostico_id; diagnostico_pkey: PRIMARY KEY (diagnostico_id) |
| cita_id | bigint | No | — | diagnostico_cita_id_fkey: FOREIGN KEY (cita_id) REFERENCES cita(cita_id); diagnostico_cita_id_key: UNIQUE (cita_id); diagnostico_cita_id_not_null: NOT NULL cita_id |
| empleado_id | bigint | No | — | diagnostico_empleado_id_fkey: FOREIGN KEY (empleado_id) REFERENCES empleado(empleado_id); diagnostico_empleado_id_not_null: NOT NULL empleado_id |
| fecha | timestamp with time zone | No | CURRENT_TIMESTAMP | diagnostico_fecha_not_null: NOT NULL fecha |
| hallazgos | text | No | — | diagnostico_hallazgos_check: CHECK ((btrim(hallazgos) <> ''::text)); diagnostico_hallazgos_not_null: NOT NULL hallazgos |
| kilometraje | integer | No | — | diagnostico_kilometraje_check: CHECK ((kilometraje >= 0)); diagnostico_kilometraje_not_null: NOT NULL kilometraje |

## empleado

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| empleado_id | bigint | No | GENERATED ALWAYS AS IDENTITY | empleado_empleado_id_not_null: NOT NULL empleado_id; empleado_pkey: PRIMARY KEY (empleado_id) |
| nombre | character varying(120) | No | — | empleado_nombre_not_null: NOT NULL nombre |
| puesto | character varying(60) | No | — | empleado_puesto_not_null: NOT NULL puesto |
| activo | boolean | No | true | empleado_activo_not_null: NOT NULL activo |

## entrega_refaccion

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| entrega_id | bigint | No | GENERATED ALWAYS AS IDENTITY | entrega_refaccion_entrega_id_not_null: NOT NULL entrega_id; entrega_refaccion_pkey: PRIMARY KEY (entrega_id) |
| solicitud_id | bigint | No | — | entrega_refaccion_solicitud_id_fkey: FOREIGN KEY (solicitud_id) REFERENCES solicitud_refaccion(solicitud_id); entrega_refaccion_solicitud_id_not_null: NOT NULL solicitud_id |
| despachador_id | bigint | No | — | entrega_refaccion_despachador_id_fkey: FOREIGN KEY (despachador_id) REFERENCES empleado(empleado_id); entrega_refaccion_despachador_id_not_null: NOT NULL despachador_id |
| receptor_id | bigint | No | — | entrega_refaccion_receptor_id_fkey: FOREIGN KEY (receptor_id) REFERENCES empleado(empleado_id); entrega_refaccion_receptor_id_not_null: NOT NULL receptor_id |
| cantidad_entregada | integer | No | — | entrega_refaccion_cantidad_entregada_check: CHECK ((cantidad_entregada > 0)); entrega_refaccion_cantidad_entregada_not_null: NOT NULL cantidad_entregada; entrega_refaccion_check: CHECK ((cantidad_entregada = (cantidad_aceptada + cantidad_rechazada))) |
| cantidad_aceptada | integer | No | — | entrega_refaccion_cantidad_aceptada_check: CHECK ((cantidad_aceptada >= 0)); entrega_refaccion_cantidad_aceptada_not_null: NOT NULL cantidad_aceptada; entrega_refaccion_check: CHECK ((cantidad_entregada = (cantidad_aceptada + cantidad_rechazada))) |
| cantidad_rechazada | integer | No | — | entrega_refaccion_cantidad_rechazada_check: CHECK ((cantidad_rechazada >= 0)); entrega_refaccion_cantidad_rechazada_not_null: NOT NULL cantidad_rechazada; entrega_refaccion_check: CHECK ((cantidad_entregada = (cantidad_aceptada + cantidad_rechazada))); entrega_refaccion_check1: CHECK (((cantidad_rechazada = 0) OR (NULLIF(btrim(motivo_rechazo), ''::text) IS NOT NULL))) |
| motivo_rechazo | text | Sí | — | entrega_refaccion_check1: CHECK (((cantidad_rechazada = 0) OR (NULLIF(btrim(motivo_rechazo), ''::text) IS NOT NULL))) |
| fecha | timestamp with time zone | No | CURRENT_TIMESTAMP | entrega_refaccion_fecha_not_null: NOT NULL fecha |

## herramienta

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| herramienta_id | bigint | No | GENERATED ALWAYS AS IDENTITY | herramienta_herramienta_id_not_null: NOT NULL herramienta_id; herramienta_pkey: PRIMARY KEY (herramienta_id) |
| categoria_herramienta_id | bigint | No | — | herramienta_categoria_herramienta_id_fkey: FOREIGN KEY (categoria_herramienta_id) REFERENCES categoria_herramienta(categoria_herramienta_id); herramienta_categoria_herramienta_id_not_null: NOT NULL categoria_herramienta_id |
| codigo | character varying(40) | No | — | herramienta_codigo_key: UNIQUE (codigo); herramienta_codigo_not_null: NOT NULL codigo |
| nombre | character varying(120) | No | — | herramienta_nombre_not_null: NOT NULL nombre |
| cantidad_total | integer | No | — | herramienta_cantidad_total_check: CHECK ((cantidad_total >= 0)); herramienta_cantidad_total_not_null: NOT NULL cantidad_total; herramienta_check: CHECK (((cantidad_fuera_servicio >= 0) AND (cantidad_fuera_servicio <= cantidad_total))) |
| cantidad_fuera_servicio | integer | No | 0 | herramienta_cantidad_fuera_servicio_not_null: NOT NULL cantidad_fuera_servicio; herramienta_check: CHECK (((cantidad_fuera_servicio >= 0) AND (cantidad_fuera_servicio <= cantidad_total))) |

## inventario_refaccion

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| refaccion_id | bigint | No | — | inventario_refaccion_pkey: PRIMARY KEY (refaccion_id); inventario_refaccion_refaccion_id_fkey: FOREIGN KEY (refaccion_id) REFERENCES refaccion(refaccion_id); inventario_refaccion_refaccion_id_not_null: NOT NULL refaccion_id |
| existencias | integer | No | 0 | inventario_refaccion_existencias_check: CHECK ((existencias >= 0)); inventario_refaccion_existencias_not_null: NOT NULL existencias |
| stock_minimo | integer | No | 0 | inventario_refaccion_stock_minimo_check: CHECK ((stock_minimo >= 0)); inventario_refaccion_stock_minimo_not_null: NOT NULL stock_minimo |
| ubicacion | character varying(60) | No | 'Por asignar'::character varying | inventario_refaccion_ubicacion_not_null: NOT NULL ubicacion |

## marca

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| marca_id | bigint | No | GENERATED ALWAYS AS IDENTITY | marca_marca_id_not_null: NOT NULL marca_id; marca_pkey: PRIMARY KEY (marca_id) |
| nombre | character varying(60) | No | — | marca_nombre_key: UNIQUE (nombre); marca_nombre_not_null: NOT NULL nombre |

## modelo

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| modelo_id | bigint | No | GENERATED ALWAYS AS IDENTITY | modelo_modelo_id_not_null: NOT NULL modelo_id; modelo_pkey: PRIMARY KEY (modelo_id) |
| marca_id | bigint | No | — | modelo_marca_id_fkey: FOREIGN KEY (marca_id) REFERENCES marca(marca_id); modelo_marca_id_nombre_key: UNIQUE (marca_id, nombre); modelo_marca_id_not_null: NOT NULL marca_id |
| nombre | character varying(80) | No | — | modelo_marca_id_nombre_key: UNIQUE (marca_id, nombre); modelo_nombre_not_null: NOT NULL nombre |

## orden_servicio

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| orden_servicio_id | bigint | No | GENERATED ALWAYS AS IDENTITY | orden_servicio_orden_servicio_id_not_null: NOT NULL orden_servicio_id; orden_servicio_pkey: PRIMARY KEY (orden_servicio_id) |
| orden_id | bigint | No | — | orden_servicio_orden_id_fkey: FOREIGN KEY (orden_id) REFERENCES orden_trabajo(orden_id); orden_servicio_orden_id_not_null: NOT NULL orden_id; orden_servicio_orden_id_servicio_id_key: UNIQUE (orden_id, servicio_id) |
| servicio_id | bigint | No | — | orden_servicio_orden_id_servicio_id_key: UNIQUE (orden_id, servicio_id); orden_servicio_servicio_id_fkey: FOREIGN KEY (servicio_id) REFERENCES servicio(servicio_id); orden_servicio_servicio_id_not_null: NOT NULL servicio_id |
| empleado_id | bigint | Sí | — | orden_servicio_empleado_id_fkey: FOREIGN KEY (empleado_id) REFERENCES empleado(empleado_id) |
| cantidad | numeric(10,2) | No | — | orden_servicio_cantidad_check: CHECK ((cantidad > (0)::numeric)); orden_servicio_cantidad_not_null: NOT NULL cantidad |
| precio_unitario | numeric(12,2) | No | — | orden_servicio_precio_unitario_check: CHECK ((precio_unitario >= (0)::numeric)); orden_servicio_precio_unitario_not_null: NOT NULL precio_unitario |
| estado | character varying(20) | No | 'pendiente'::character varying | orden_servicio_estado_check: CHECK (((estado)::text = ANY ((ARRAY['pendiente'::character varying, 'en_proceso'::character varying, 'terminado'::character varying])::text[]))); orden_servicio_estado_not_null: NOT NULL estado |

## orden_trabajo

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| orden_id | bigint | No | GENERATED ALWAYS AS IDENTITY | orden_trabajo_orden_id_not_null: NOT NULL orden_id; orden_trabajo_pkey: PRIMARY KEY (orden_id) |
| presupuesto_id | bigint | No | — | orden_trabajo_presupuesto_id_fkey: FOREIGN KEY (presupuesto_id) REFERENCES presupuesto(presupuesto_id); orden_trabajo_presupuesto_id_key: UNIQUE (presupuesto_id); orden_trabajo_presupuesto_id_not_null: NOT NULL presupuesto_id |
| responsable_id | bigint | No | — | orden_trabajo_responsable_id_fkey: FOREIGN KEY (responsable_id) REFERENCES empleado(empleado_id); orden_trabajo_responsable_id_not_null: NOT NULL responsable_id |
| fecha_apertura | timestamp with time zone | No | CURRENT_TIMESTAMP | orden_trabajo_check: CHECK (((fecha_cierre IS NULL) OR (fecha_cierre >= fecha_apertura))); orden_trabajo_fecha_apertura_not_null: NOT NULL fecha_apertura |
| fecha_cierre | timestamp with time zone | Sí | — | orden_trabajo_check: CHECK (((fecha_cierre IS NULL) OR (fecha_cierre >= fecha_apertura))); orden_trabajo_check1: CHECK ((((estado)::text = ANY ((ARRAY['cerrada'::character varying, 'cancelada'::character varying])::text[])) = (fecha_cierre IS NOT NULL))) |
| estado | character varying(20) | No | 'abierta'::character varying | orden_trabajo_check1: CHECK ((((estado)::text = ANY ((ARRAY['cerrada'::character varying, 'cancelada'::character varying])::text[])) = (fecha_cierre IS NOT NULL))); orden_trabajo_estado_check: CHECK (((estado)::text = ANY ((ARRAY['abierta'::character varying, 'en_proceso'::character varying, 'cerrada'::character varying, 'cancelada'::character varying])::text[]))); orden_trabajo_estado_not_null: NOT NULL estado |

## prestamo

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| prestamo_id | bigint | No | GENERATED ALWAYS AS IDENTITY | prestamo_pkey: PRIMARY KEY (prestamo_id); prestamo_prestamo_id_not_null: NOT NULL prestamo_id |
| solicitante_id | bigint | No | — | prestamo_solicitante_id_fkey: FOREIGN KEY (solicitante_id) REFERENCES empleado(empleado_id); prestamo_solicitante_id_not_null: NOT NULL solicitante_id |
| autorizador_id | bigint | No | — | prestamo_autorizador_id_fkey: FOREIGN KEY (autorizador_id) REFERENCES empleado(empleado_id); prestamo_autorizador_id_not_null: NOT NULL autorizador_id |
| orden_id | bigint | Sí | — | prestamo_orden_id_fkey: FOREIGN KEY (orden_id) REFERENCES orden_trabajo(orden_id) |
| fecha_prestamo | timestamp with time zone | No | CURRENT_TIMESTAMP | prestamo_check: CHECK ((fecha_limite >= fecha_prestamo)); prestamo_fecha_prestamo_not_null: NOT NULL fecha_prestamo |
| fecha_limite | timestamp with time zone | No | — | prestamo_check: CHECK ((fecha_limite >= fecha_prestamo)); prestamo_fecha_limite_not_null: NOT NULL fecha_limite |
| estado | character varying(20) | No | 'abierto'::character varying | prestamo_estado_check: CHECK (((estado)::text = ANY ((ARRAY['abierto'::character varying, 'cerrado'::character varying])::text[]))); prestamo_estado_not_null: NOT NULL estado |

## prestamo_detalle

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| prestamo_detalle_id | bigint | No | GENERATED ALWAYS AS IDENTITY | prestamo_detalle_pkey: PRIMARY KEY (prestamo_detalle_id); prestamo_detalle_prestamo_detalle_id_not_null: NOT NULL prestamo_detalle_id |
| prestamo_id | bigint | No | — | prestamo_detalle_prestamo_id_fkey: FOREIGN KEY (prestamo_id) REFERENCES prestamo(prestamo_id); prestamo_detalle_prestamo_id_herramienta_id_key: UNIQUE (prestamo_id, herramienta_id); prestamo_detalle_prestamo_id_not_null: NOT NULL prestamo_id |
| herramienta_id | bigint | No | — | prestamo_detalle_herramienta_id_fkey: FOREIGN KEY (herramienta_id) REFERENCES herramienta(herramienta_id); prestamo_detalle_herramienta_id_not_null: NOT NULL herramienta_id; prestamo_detalle_prestamo_id_herramienta_id_key: UNIQUE (prestamo_id, herramienta_id) |
| cantidad_prestada | integer | No | — | prestamo_detalle_cantidad_prestada_check: CHECK ((cantidad_prestada > 0)); prestamo_detalle_cantidad_prestada_not_null: NOT NULL cantidad_prestada |

## presupuesto

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| presupuesto_id | bigint | No | GENERATED ALWAYS AS IDENTITY | presupuesto_pkey: PRIMARY KEY (presupuesto_id); presupuesto_presupuesto_id_not_null: NOT NULL presupuesto_id |
| diagnostico_id | bigint | No | — | presupuesto_diagnostico_id_fkey: FOREIGN KEY (diagnostico_id) REFERENCES diagnostico(diagnostico_id); presupuesto_diagnostico_id_not_null: NOT NULL diagnostico_id; presupuesto_diagnostico_id_version_key: UNIQUE (diagnostico_id, version) |
| version | integer | No | 1 | presupuesto_diagnostico_id_version_key: UNIQUE (diagnostico_id, version); presupuesto_version_check: CHECK ((version > 0)); presupuesto_version_not_null: NOT NULL version |
| fecha_emision | date | No | CURRENT_DATE | presupuesto_check: CHECK ((vigencia_hasta >= fecha_emision)); presupuesto_fecha_emision_not_null: NOT NULL fecha_emision |
| vigencia_hasta | date | No | — | presupuesto_check: CHECK ((vigencia_hasta >= fecha_emision)); presupuesto_vigencia_hasta_not_null: NOT NULL vigencia_hasta |
| estado | character varying(20) | No | 'borrador'::character varying | presupuesto_estado_check: CHECK (((estado)::text = ANY ((ARRAY['borrador'::character varying, 'emitido'::character varying, 'aceptado'::character varying, 'rechazado'::character varying])::text[]))); presupuesto_estado_not_null: NOT NULL estado |

## presupuesto_refaccion

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| presupuesto_refaccion_id | bigint | No | GENERATED ALWAYS AS IDENTITY | presupuesto_refaccion_pkey: PRIMARY KEY (presupuesto_refaccion_id); presupuesto_refaccion_presupuesto_refaccion_id_not_null: NOT NULL presupuesto_refaccion_id |
| presupuesto_id | bigint | No | — | presupuesto_refaccion_presupuesto_id_fkey: FOREIGN KEY (presupuesto_id) REFERENCES presupuesto(presupuesto_id); presupuesto_refaccion_presupuesto_id_not_null: NOT NULL presupuesto_id; presupuesto_refaccion_presupuesto_id_refaccion_id_key: UNIQUE (presupuesto_id, refaccion_id) |
| refaccion_id | bigint | No | — | presupuesto_refaccion_presupuesto_id_refaccion_id_key: UNIQUE (presupuesto_id, refaccion_id); presupuesto_refaccion_refaccion_id_fkey: FOREIGN KEY (refaccion_id) REFERENCES refaccion(refaccion_id); presupuesto_refaccion_refaccion_id_not_null: NOT NULL refaccion_id |
| cantidad | integer | No | — | presupuesto_refaccion_cantidad_check: CHECK ((cantidad > 0)); presupuesto_refaccion_cantidad_not_null: NOT NULL cantidad |
| precio_unitario | numeric(12,2) | No | — | presupuesto_refaccion_precio_unitario_check: CHECK ((precio_unitario >= (0)::numeric)); presupuesto_refaccion_precio_unitario_not_null: NOT NULL precio_unitario |

## presupuesto_servicio

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| presupuesto_servicio_id | bigint | No | GENERATED ALWAYS AS IDENTITY | presupuesto_servicio_pkey: PRIMARY KEY (presupuesto_servicio_id); presupuesto_servicio_presupuesto_servicio_id_not_null: NOT NULL presupuesto_servicio_id |
| presupuesto_id | bigint | No | — | presupuesto_servicio_presupuesto_id_fkey: FOREIGN KEY (presupuesto_id) REFERENCES presupuesto(presupuesto_id); presupuesto_servicio_presupuesto_id_not_null: NOT NULL presupuesto_id; presupuesto_servicio_presupuesto_id_servicio_id_key: UNIQUE (presupuesto_id, servicio_id) |
| servicio_id | bigint | No | — | presupuesto_servicio_presupuesto_id_servicio_id_key: UNIQUE (presupuesto_id, servicio_id); presupuesto_servicio_servicio_id_fkey: FOREIGN KEY (servicio_id) REFERENCES servicio(servicio_id); presupuesto_servicio_servicio_id_not_null: NOT NULL servicio_id |
| cantidad | numeric(10,2) | No | — | presupuesto_servicio_cantidad_check: CHECK ((cantidad > (0)::numeric)); presupuesto_servicio_cantidad_not_null: NOT NULL cantidad |
| precio_unitario | numeric(12,2) | No | — | presupuesto_servicio_precio_unitario_check: CHECK ((precio_unitario >= (0)::numeric)); presupuesto_servicio_precio_unitario_not_null: NOT NULL precio_unitario |

## proveedor

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| proveedor_id | bigint | No | GENERATED ALWAYS AS IDENTITY | proveedor_pkey: PRIMARY KEY (proveedor_id); proveedor_proveedor_id_not_null: NOT NULL proveedor_id |
| nombre | character varying(120) | No | — | proveedor_nombre_not_null: NOT NULL nombre |
| telefono | character varying(25) | Sí | — | — |
| correo | character varying(254) | Sí | — | — |

## proveedor_refaccion

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| proveedor_id | bigint | No | — | proveedor_refaccion_pkey: PRIMARY KEY (proveedor_id, refaccion_id); proveedor_refaccion_proveedor_id_fkey: FOREIGN KEY (proveedor_id) REFERENCES proveedor(proveedor_id); proveedor_refaccion_proveedor_id_not_null: NOT NULL proveedor_id |
| refaccion_id | bigint | No | — | proveedor_refaccion_pkey: PRIMARY KEY (proveedor_id, refaccion_id); proveedor_refaccion_refaccion_id_fkey: FOREIGN KEY (refaccion_id) REFERENCES refaccion(refaccion_id); proveedor_refaccion_refaccion_id_not_null: NOT NULL refaccion_id |
| codigo_proveedor | character varying(40) | No | — | proveedor_refaccion_codigo_proveedor_not_null: NOT NULL codigo_proveedor |
| costo_referencia | numeric(12,2) | No | — | proveedor_refaccion_costo_referencia_check: CHECK ((costo_referencia >= (0)::numeric)); proveedor_refaccion_costo_referencia_not_null: NOT NULL costo_referencia |

## refaccion

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| refaccion_id | bigint | No | GENERATED ALWAYS AS IDENTITY | refaccion_pkey: PRIMARY KEY (refaccion_id); refaccion_refaccion_id_not_null: NOT NULL refaccion_id |
| categoria_refaccion_id | bigint | No | — | refaccion_categoria_refaccion_id_fkey: FOREIGN KEY (categoria_refaccion_id) REFERENCES categoria_refaccion(categoria_refaccion_id); refaccion_categoria_refaccion_id_not_null: NOT NULL categoria_refaccion_id |
| sku | character varying(40) | No | — | refaccion_sku_key: UNIQUE (sku); refaccion_sku_not_null: NOT NULL sku |
| nombre | character varying(120) | No | — | refaccion_nombre_not_null: NOT NULL nombre |
| precio_venta | numeric(12,2) | No | — | refaccion_precio_venta_check: CHECK ((precio_venta >= (0)::numeric)); refaccion_precio_venta_not_null: NOT NULL precio_venta |

## servicio

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| servicio_id | bigint | No | GENERATED ALWAYS AS IDENTITY | servicio_pkey: PRIMARY KEY (servicio_id); servicio_servicio_id_not_null: NOT NULL servicio_id |
| nombre | character varying(120) | No | — | servicio_nombre_key: UNIQUE (nombre); servicio_nombre_not_null: NOT NULL nombre |
| precio_base | numeric(12,2) | No | — | servicio_precio_base_check: CHECK ((precio_base >= (0)::numeric)); servicio_precio_base_not_null: NOT NULL precio_base |
| activo | boolean | No | true | servicio_activo_not_null: NOT NULL activo |

## solicitud_refaccion

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| solicitud_id | bigint | No | GENERATED ALWAYS AS IDENTITY | solicitud_refaccion_pkey: PRIMARY KEY (solicitud_id); solicitud_refaccion_solicitud_id_not_null: NOT NULL solicitud_id |
| orden_id | bigint | No | — | solicitud_refaccion_orden_id_fkey: FOREIGN KEY (orden_id) REFERENCES orden_trabajo(orden_id); solicitud_refaccion_orden_id_not_null: NOT NULL orden_id |
| refaccion_id | bigint | No | — | solicitud_refaccion_refaccion_id_fkey: FOREIGN KEY (refaccion_id) REFERENCES refaccion(refaccion_id); solicitud_refaccion_refaccion_id_not_null: NOT NULL refaccion_id |
| solicitante_id | bigint | No | — | solicitud_refaccion_solicitante_id_fkey: FOREIGN KEY (solicitante_id) REFERENCES empleado(empleado_id); solicitud_refaccion_solicitante_id_not_null: NOT NULL solicitante_id |
| cantidad_solicitada | integer | No | — | solicitud_refaccion_cantidad_solicitada_check: CHECK ((cantidad_solicitada > 0)); solicitud_refaccion_cantidad_solicitada_not_null: NOT NULL cantidad_solicitada |
| fecha | timestamp with time zone | No | CURRENT_TIMESTAMP | solicitud_refaccion_fecha_not_null: NOT NULL fecha |
| estado | character varying(20) | No | 'pendiente'::character varying | solicitud_refaccion_estado_check: CHECK (((estado)::text = ANY ((ARRAY['pendiente'::character varying, 'parcial'::character varying, 'completa'::character varying])::text[]))); solicitud_refaccion_estado_not_null: NOT NULL estado |

## tb_logs

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| log_id | bigint | No | GENERATED ALWAYS AS IDENTITY | tb_logs_log_id_not_null: NOT NULL log_id; tb_logs_pkey: PRIMARY KEY (log_id) |
| fecha | timestamp with time zone | No | clock_timestamp() | tb_logs_fecha_not_null: NOT NULL fecha |
| usuario_login | name | No | — | tb_logs_usuario_login_not_null: NOT NULL usuario_login |
| rol_activo | text | No | — | tb_logs_rol_activo_not_null: NOT NULL rol_activo |
| tabla | text | No | — | tb_logs_tabla_not_null: NOT NULL tabla |
| operacion | character varying(6) | No | — | tb_logs_operacion_check: CHECK (((operacion)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying, 'DELETE'::character varying])::text[]))); tb_logs_operacion_not_null: NOT NULL operacion |
| antes | jsonb | Sí | — | — |
| despues | jsonb | Sí | — | — |
| transaccion | bigint | No | — | tb_logs_transaccion_not_null: NOT NULL transaccion |

## vehiculo

| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |
|---|---|---|---|---|
| vehiculo_id | bigint | No | GENERATED ALWAYS AS IDENTITY | vehiculo_pkey: PRIMARY KEY (vehiculo_id); vehiculo_vehiculo_id_not_null: NOT NULL vehiculo_id |
| cliente_id | bigint | No | — | vehiculo_cliente_id_fkey: FOREIGN KEY (cliente_id) REFERENCES cliente(cliente_id); vehiculo_cliente_id_not_null: NOT NULL cliente_id |
| modelo_id | bigint | No | — | vehiculo_modelo_id_fkey: FOREIGN KEY (modelo_id) REFERENCES modelo(modelo_id); vehiculo_modelo_id_not_null: NOT NULL modelo_id |
| vin | character varying(17) | No | — | vehiculo_vin_check: CHECK (((vin)::text ~ '^[A-HJ-NPR-Z0-9]{17}$'::text)); vehiculo_vin_key: UNIQUE (vin); vehiculo_vin_not_null: NOT NULL vin |
| placas | character varying(15) | No | — | vehiculo_placas_key: UNIQUE (placas); vehiculo_placas_not_null: NOT NULL placas |
| anio | integer | No | — | vehiculo_anio_check: CHECK (((anio >= 1900) AND (anio <= 2100))); vehiculo_anio_not_null: NOT NULL anio |

Las restricciones entre filas, estados, disponibilidad y auditoría se implementan con los triggers de `sql/02_reglas_auditoria.sql`; consulta `docs/operacion.md`. Los importes utilizan NUMERIC para conservar exactitud decimal.
