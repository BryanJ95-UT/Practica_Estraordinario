\set ON_ERROR_STOP on
BEGIN;
SET search_path=taller,pg_catalog;
INSERT INTO marca(nombre) VALUES('Nissan'),('Toyota');
INSERT INTO modelo(marca_id,nombre) SELECT marca_id,'Versa' FROM marca WHERE nombre='Nissan';
INSERT INTO modelo(marca_id,nombre) SELECT marca_id,'Corolla' FROM marca WHERE nombre='Toyota';
INSERT INTO cliente(nombre,telefono,correo) VALUES
 ('Ana Caso A','5550001001','ana@example.com'),('Luis Caso C','5550001002','luis@example.com');
INSERT INTO vehiculo(cliente_id,modelo_id,vin,placas,anio)
SELECT c.cliente_id,m.modelo_id,'3N1CN7AP5KL123456','ABC-123-A',2019
FROM cliente c CROSS JOIN modelo m WHERE c.nombre='Ana Caso A' AND m.nombre='Versa';
INSERT INTO vehiculo(cliente_id,modelo_id,vin,placas,anio)
SELECT c.cliente_id,m.modelo_id,'2T1BURHE5JC123456','DEF-456-B',2018
FROM cliente c CROSS JOIN modelo m WHERE c.nombre='Luis Caso C' AND m.nombre='Corolla';
INSERT INTO empleado(nombre,puesto) VALUES
 ('Elena Recepcion','Recepcionista'),('Mario Mecanico','Mecanico'),
 ('Alma Almacen','Almacenista'),('Rosa Responsable','Jefe de taller');
INSERT INTO servicio(nombre,precio_base) VALUES('Cambio de aceite',350.00),('Servicio de frenos',600.00);
INSERT INTO categoria_refaccion(nombre) VALUES('Lubricacion'),('Frenos');
INSERT INTO refaccion(categoria_refaccion_id,sku,nombre,precio_venta)
SELECT categoria_refaccion_id,'ACE-001','Aceite 1 litro',180.00 FROM categoria_refaccion WHERE nombre='Lubricacion';
INSERT INTO refaccion(categoria_refaccion_id,sku,nombre,precio_venta)
SELECT categoria_refaccion_id,'FRE-001','Juego de balatas',850.00 FROM categoria_refaccion WHERE nombre='Frenos';
UPDATE inventario_refaccion SET existencias=20,stock_minimo=5,ubicacion='Estante A';
INSERT INTO proveedor(nombre,telefono,correo) VALUES('Refacciones Ejemplo','5550002001','ventas@example.com');
INSERT INTO proveedor_refaccion(proveedor_id,refaccion_id,codigo_proveedor,costo_referencia)
SELECT p.proveedor_id,r.refaccion_id,r.sku,CASE WHEN r.sku='ACE-001' THEN 120 ELSE 600 END
FROM proveedor p CROSS JOIN refaccion r;
INSERT INTO categoria_herramienta(nombre) VALUES('Manuales'),('Medicion');
INSERT INTO herramienta(categoria_herramienta_id,codigo,nombre,cantidad_total)
SELECT categoria_herramienta_id,'LLA-001','Llave combinada',5 FROM categoria_herramienta WHERE nombre='Manuales';
INSERT INTO herramienta(categoria_herramienta_id,codigo,nombre,cantidad_total)
SELECT categoria_herramienta_id,'TOR-001','Torquimetro',2 FROM categoria_herramienta WHERE nombre='Medicion';
COMMIT;
