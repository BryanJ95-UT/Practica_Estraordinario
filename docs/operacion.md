# Instalación, ejecución y evidencias

## Inicio local (puntos 012–020)

Requiere Docker Engine en funcionamiento y Docker Compose. Desde la raíz, en PowerShell:

```powershell
./scripts/iniciar.ps1
```

El script crea `.env` si no existe, valida Compose e inicia PostgreSQL y pgAdmin. La base `mecagest` se crea mediante `POSTGRES_DB` de la imagen oficial; `01_schema.sql` crea el esquema `taller` y las 25 entidades más `tb_logs`. Los archivos `01` a `04` se aplican en orden únicamente en la primera inicialización de un volumen vacío. Los scripts SQL se ejecutan con `psql`, no con Query Tool, porque incluyen metacomandos.

Se conservan dos volúmenes: `postgres_data` y `pgadmin_data`. `docker compose down` detiene sin borrarlos. Al cambiar SQL después de inicializar, los cambios no se reaplican automáticamente; utiliza una migración o una instalación de prueba independiente. No se incluye un comando que borre los datos.

Para crear la base fuera de Docker, como administrador PostgreSQL, con el usuario propietario ya creado:

```powershell
createdb -U mecagest_owner mecagest
psql -U mecagest_owner -d mecagest -v ON_ERROR_STOP=1 -f sql/01_schema.sql
psql -U mecagest_owner -d mecagest -v ON_ERROR_STOP=1 -f sql/02_reglas_auditoria.sql
# Definir MECAGEST_TEST_PASSWORD en el entorno local antes del siguiente archivo.
psql -U mecagest_owner -d mecagest -v ON_ERROR_STOP=1 -f sql/03_roles.sql
psql -U mecagest_owner -d mecagest -v ON_ERROR_STOP=1 -f sql/04_datos.sql
```

La creación de roles y los cambios de privilegios de base requieren una cuenta administradora del clúster. En Docker la cuenta de inicialización tiene esos atributos; `rol_admin` es un administrador funcional sin SUPERUSER, CREATEDB ni CREATEROLE.

## Acceso pgAdmin (punto 014)

1. Abre <http://localhost:5050>. El correo y la clave están en `.env` (`PGADMIN_EMAIL` y `PGADMIN_PASSWORD`).
2. Abre el servidor preconfigurado **Mecagest PostgreSQL**. Host `postgres`, puerto `5432`, base `mecagest`, usuario `mecagest_owner`, clave `POSTGRES_PASSWORD`.
3. En Query Tool ejecuta `SELECT current_database(), current_user, version();` y consulta `information_schema.tables` para mostrar las tablas de `taller`.
4. Para comprobar un rol funcional crea otra conexión con `demo_cliente` y `MECAGEST_TEST_PASSWORD`. Puede consultar `taller.servicio`, pero no actualizar inventario ni leer clientes.

Si usas un cliente PostgreSQL instalado en Windows, el host es `localhost`; `postgres` se resuelve dentro de la red Compose. Tanto PostgreSQL como pgAdmin se publican solo en loopback.

## SSH, Linux y acceso remoto (puntos 009 y 014)

Faltan el servidor y el usuario reales. Cuando estén disponibles, registra versiones sin incluir contraseñas:

```powershell
./scripts/evidencia-ssh.ps1 -Servidor IP_O_HOST -Usuario TU_USUARIO
```

En el servidor Linux, clona este repositorio, prepara un `.env` con las mismas variables de `.env.example` y claves propias, y ejecuta `docker compose up -d --wait`. Si PowerShell no está instalado allí, crea `.env` con el editor del servidor. No copies el archivo con contraseñas al repositorio.

Desde tu equipo abre un túnel y mantenlo activo:

```powershell
ssh -N -L 15050:127.0.0.1:5050 -L 15432:127.0.0.1:5432 TU_USUARIO@IP_O_HOST
```

Abre <http://localhost:15050> para acceder al pgAdmin remoto. Dentro de ese pgAdmin el motor sigue siendo `postgres:5432`. Desde un cliente local usa `localhost:15432`. Captura la pantalla del acceso y el resultado de `SELECT current_database(), current_user, version();`. El túnel debe conectarse al equipo donde se ejecuta Compose.

## Casos A, B y C (puntos 021–023)

Sobre la carga inicial, sin citas previas:

```powershell
./scripts/ejecutar-practica.ps1
# Para repetir solo las pruebas tras ejecutar los tres casos:
./scripts/ejecutar-practica.ps1 -SoloPruebas
```

Cada caso se puede ejecutar manualmente con `docker compose exec -T postgres psql -U mecagest_owner -d mecagest -v ON_ERROR_STOP=1 -f /casos/21_caso_a.sql`, cambiando el archivo para B y C. Los casos se ejecutan una sola vez; no son semillas idempotentes. Si falla un caso intermedio, revisa las transacciones ya confirmadas antes de reanudar manualmente. Las pruebas suponen exactamente la carga inicial más una ejecución de cada caso.

| Caso | Datos de ejemplo y resultado esperado |
|---|---|
| A | Ana, Nissan Versa, cambio de aceite: servicio $350 y cuatro litros de $180; presupuesto aceptado de $1070 y orden con servicio copiado. |
| B | Mario solicita tres llaves; devuelve una en una segunda transacción. Quedan dos pendientes, tres disponibles de cinco y préstamo abierto. |
| C | Luis, Toyota Corolla, solicita dos juegos de balatas. Se entregan dos, acepta uno y rechaza otro por incompatibilidad. La solicitud queda parcial y el inventario pasa de 20 a 19. |

Los datos son supuestos explícitos porque falta el enunciado completo. Se usa rechazo inmediato: la refacción rechazada vuelve al mismo almacén y solo la aceptada descuenta existencias netas. No se modelan devoluciones tardías ni piezas dañadas.

## Roles y privilegios mínimos (puntos 018 y 019)

| Grupo | Usuario de prueba | Facultades |
|---|---|---|
| rol_admin | demo_admin | Administración funcional; no modifica ni borra auditoría. |
| rol_recepcion | demo_recepcion | Clientes, vehículos, citas, presupuestos y apertura de órdenes. |
| rol_mecanico | demo_mecanico | Diagnósticos, solicitudes y avance de servicios/órdenes; no cambia precios. |
| rol_almacen | demo_almacen | Existencias, entregas, préstamos, devoluciones y capacidad de herramientas. |
| rol_compras | demo_compras | Proveedores, refacciones y costos de referencia; no modifica órdenes. |
| rol_auditor | demo_auditor | Lectura de todas las tablas y eventos; no escritura. |
| rol_cliente | demo_cliente | Lectura del catálogo de servicios y precios de refacciones. |

Los siete usuarios comparten la clave aleatoria `MECAGEST_TEST_PASSWORD` exclusivamente para esta práctica. No hay contraseñas reales versionadas. Los roles no aíslan filas por cliente: el cliente no recibe acceso a tablas de datos personales ni a órdenes. Para un portal que muestre sus propias órdenes se necesitaría identidad de aplicación y seguridad por fila.

La prueba de permisos usa `SET ROLE` para comprobar los siete grupos y espera SQLSTATE `42501` al cliente. El ejecutor Docker además abre una conexión TCP como `demo_cliente`, verifica autenticación y exige que el intento de UPDATE termine con error de permisos.

## Integridad, transacciones y auditoría (puntos 017 y 024)

Los `CHECK` y claves definen cantidades, importes, fechas y unicidad. El índice parcial `presupuesto_un_aceptado` admite como máximo una versión aceptada por diagnóstico. Los presupuestos emitidos y sus partidas se congelan; las órdenes solo nacen de presupuestos aceptados y copian sus servicios con precios autorizados.

Los triggers bloquean filas con `FOR UPDATE` al verificar solicitudes, entregas, disponibilidad de herramientas y devoluciones. Las operaciones históricas de entrega, devolución y detalle de préstamo admiten solo inserciones. No hay correcciones destructivas de esas operaciones en este alcance; una corrección futura requiere un movimiento compensatorio. El estado de solicitudes y préstamos se calcula automáticamente. Un préstamo vacío y un presupuesto emitido sin partidas se rechazan al confirmar la transacción.

`tb_logs` registra INSERT, UPDATE y DELETE sobre `orden_trabajo` e `inventario_refaccion`: fecha, usuario de sesión, rol activo, operación, valores anteriores/posteriores JSONB y transacción. Los logs participan en la misma transacción: un ROLLBACK revierte también la auditoría. Solo el propietario del motor puede administrar esos registros; los siete roles no pueden alterarlos. Las pruebas ejercitan las seis combinaciones tabla/operación en transacciones que se revierten al finalizar.

Los tests comprueban resultados de los casos, cantidades excedidas, importes negativos, fechas inválidas, protección de precios, estados, integridad referencial, devolución final, requisitos diferidos y permisos. No sustituyen una prueba con dos conexiones simultáneas ni la ejecución real de Compose.

## Diccionario y consultas

[Diccionario de columnas](diccionario-sql.md): tipos, nulabilidad, valores predeterminados, claves y restricciones. Se genera consultando los catálogos mediante `consultas/diccionario.sql`; el índice parcial y las reglas entre tablas se describen en este documento y en `02_reglas_auditoria.sql`.

`consultas/evidencias.sql` reúne los resultados del motor, tablas, roles, casos e inventario. Las evidencias locales se guardan en `evidencias/` y se excluyen de Git.

## Prueba SQL alternativa sin Docker

```powershell
npm install --prefix .local-validation --no-save --package-lock=false @electric-sql/pglite@0.6.3
node scripts/validar-embebido.cjs
```

Esta validación ejecuta los archivos SQL sin cambiar sus reglas en PostgreSQL embebido. Interpreta los metacomandos psql necesarios y usa una clave efímera. Los objetos se prueban en la conexión embebida `postgres`; se crea también una base `mecagest` para validar GRANT y ALTER ROLE. Genera el diccionario desde los catálogos. No comprueba autenticación de red, volúmenes, contenedores ni conexión pgAdmin. La versión real utilizada se imprime al ejecutar.

## Fuentes técnicas

- [Imagen oficial PostgreSQL](https://hub.docker.com/_/postgres): variables de inicialización y ejecución de archivos de `docker-entrypoint-initdb.d` en volúmenes vacíos.
- [pgAdmin en contenedores](https://www.pgadmin.org/docs/pgadmin4/latest/container_deployment.html): configuración e importación de servidores.
- [Triggers PostgreSQL](https://www.postgresql.org/docs/17/sql-createtrigger.html): eventos y triggers de restricción diferidos.
