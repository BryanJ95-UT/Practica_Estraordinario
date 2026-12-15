# Modelo entidad-relación — Mecagest

Diseño inicial para el punto 011 de la práctica: **25 tablas funcionales**, sin contar `tb_logs`, con claves y cardinalidades.

## Alcance y supuestos

La hoja muestra los procesos de cita, diagnóstico, presupuesto, orden de trabajo, préstamo y devolución parcial, así como entrega y rechazo de refacciones. Se asume un taller mecánico y que los préstamos corresponden a herramientas asignadas a empleados. Los enunciados completos de los casos A, B y C no están disponibles; este diseño deberá contrastarse con ellos antes de implementar SQL.

Una orden nace de un presupuesto aceptado. Un vehículo pertenece a un cliente; no se modela el historial de cambios de propietario. El inventario pertenece a un único almacén. Los usuarios y roles SQL del punto 018 son mecanismos de acceso del motor y no se cuentan como entidades del negocio.

## Diagrama

Notación: `||` exactamente uno, `o|` cero o uno, `o{` cero o muchos y `|{` uno o muchos. Cada relación se interpreta de izquierda a derecha y también en sentido inverso. `PK` identifica una clave primaria y `FK` una clave foránea.

```mermaid
erDiagram
    CLIENTE ||--o{ VEHICULO : posee
    MARCA ||--o{ MODELO : agrupa
    MODELO ||--o{ VEHICULO : clasifica
    VEHICULO ||--o{ CITA : recibe
    EMPLEADO o|--o{ CITA : atiende
    CITA ||--o| DIAGNOSTICO : genera
    EMPLEADO ||--o{ DIAGNOSTICO : realiza
    DIAGNOSTICO ||--o{ PRESUPUESTO : origina
    PRESUPUESTO ||--o{ PRESUPUESTO_SERVICIO : incluye
    SERVICIO ||--o{ PRESUPUESTO_SERVICIO : cotiza
    PRESUPUESTO ||--o{ PRESUPUESTO_REFACCION : incluye
    REFACCION ||--o{ PRESUPUESTO_REFACCION : cotiza
    PRESUPUESTO ||--o| ORDEN_TRABAJO : autoriza
    EMPLEADO ||--o{ ORDEN_TRABAJO : supervisa
    ORDEN_TRABAJO ||--o{ ORDEN_SERVICIO : contiene
    SERVICIO ||--o{ ORDEN_SERVICIO : especifica
    EMPLEADO o|--o{ ORDEN_SERVICIO : ejecuta
    CATEGORIA_REFACCION ||--o{ REFACCION : clasifica
    REFACCION ||--|| INVENTARIO_REFACCION : mantiene
    PROVEEDOR ||--o{ PROVEEDOR_REFACCION : ofrece
    REFACCION ||--o{ PROVEEDOR_REFACCION : abastece
    ORDEN_TRABAJO ||--o{ SOLICITUD_REFACCION : requiere
    REFACCION ||--o{ SOLICITUD_REFACCION : solicita
    EMPLEADO ||--o{ SOLICITUD_REFACCION : registra
    SOLICITUD_REFACCION ||--o{ ENTREGA_REFACCION : recibe
    EMPLEADO ||--o{ ENTREGA_REFACCION : despacha
    EMPLEADO ||--o{ ENTREGA_REFACCION : recibe
    CATEGORIA_HERRAMIENTA ||--o{ HERRAMIENTA : clasifica
    EMPLEADO ||--o{ PRESTAMO : solicita
    EMPLEADO ||--o{ PRESTAMO : autoriza
    ORDEN_TRABAJO o|--o{ PRESTAMO : contextualiza
    PRESTAMO ||--|{ PRESTAMO_DETALLE : incluye
    HERRAMIENTA ||--o{ PRESTAMO_DETALLE : presta
    PRESTAMO_DETALLE ||--o{ DEVOLUCION : registra
    EMPLEADO ||--o{ DEVOLUCION : recibe

    CLIENTE {
        bigint cliente_id PK
        string nombre
        string telefono
        string correo
    }
    MARCA {
        bigint marca_id PK
        string nombre UK
    }
    MODELO {
        bigint modelo_id PK
        bigint marca_id FK
        string nombre
    }
    VEHICULO {
        bigint vehiculo_id PK
        bigint cliente_id FK
        bigint modelo_id FK
        string vin UK
        string placas UK
        int anio
    }
    EMPLEADO {
        bigint empleado_id PK
        string nombre
        string puesto
        boolean activo
    }
    CITA {
        bigint cita_id PK
        bigint vehiculo_id FK
        bigint empleado_id FK
        datetime fecha_programada
        string motivo
        string estado
    }
    DIAGNOSTICO {
        bigint diagnostico_id PK
        bigint cita_id FK,UK
        bigint empleado_id FK
        datetime fecha
        string hallazgos
        int kilometraje
    }
    PRESUPUESTO {
        bigint presupuesto_id PK
        bigint diagnostico_id FK
        int version
        date fecha_emision
        date vigencia_hasta
        string estado
    }
    SERVICIO {
        bigint servicio_id PK
        string nombre UK
        decimal precio_base
        boolean activo
    }
    PRESUPUESTO_SERVICIO {
        bigint presupuesto_servicio_id PK
        bigint presupuesto_id FK
        bigint servicio_id FK
        decimal cantidad
        decimal precio_unitario
    }
    PRESUPUESTO_REFACCION {
        bigint presupuesto_refaccion_id PK
        bigint presupuesto_id FK
        bigint refaccion_id FK
        int cantidad
        decimal precio_unitario
    }
    ORDEN_TRABAJO {
        bigint orden_id PK
        bigint presupuesto_id FK,UK
        bigint responsable_id FK
        datetime fecha_apertura
        datetime fecha_cierre
        string estado
    }
    ORDEN_SERVICIO {
        bigint orden_servicio_id PK
        bigint orden_id FK
        bigint servicio_id FK
        bigint empleado_id FK
        decimal cantidad
        decimal precio_unitario
        string estado
    }
    CATEGORIA_REFACCION {
        bigint categoria_refaccion_id PK
        string nombre UK
    }
    REFACCION {
        bigint refaccion_id PK
        bigint categoria_refaccion_id FK
        string sku UK
        string nombre
        decimal precio_venta
    }
    INVENTARIO_REFACCION {
        bigint refaccion_id PK,FK
        int existencias
        int stock_minimo
        string ubicacion
    }
    PROVEEDOR {
        bigint proveedor_id PK
        string nombre
        string telefono
        string correo
    }
    PROVEEDOR_REFACCION {
        bigint proveedor_id PK,FK
        bigint refaccion_id PK,FK
        string codigo_proveedor
        decimal costo_referencia
    }
    SOLICITUD_REFACCION {
        bigint solicitud_id PK
        bigint orden_id FK
        bigint refaccion_id FK
        bigint solicitante_id FK
        int cantidad_solicitada
        datetime fecha
        string estado
    }
    ENTREGA_REFACCION {
        bigint entrega_id PK
        bigint solicitud_id FK
        bigint despachador_id FK
        bigint receptor_id FK
        int cantidad_entregada
        int cantidad_aceptada
        int cantidad_rechazada
        string motivo_rechazo
        datetime fecha
    }
    CATEGORIA_HERRAMIENTA {
        bigint categoria_herramienta_id PK
        string nombre UK
    }
    HERRAMIENTA {
        bigint herramienta_id PK
        bigint categoria_herramienta_id FK
        string codigo UK
        string nombre
        int cantidad_total
        int cantidad_fuera_servicio
    }
    PRESTAMO {
        bigint prestamo_id PK
        bigint solicitante_id FK
        bigint autorizador_id FK
        bigint orden_id FK
        datetime fecha_prestamo
        datetime fecha_limite
        string estado
    }
    PRESTAMO_DETALLE {
        bigint prestamo_detalle_id PK
        bigint prestamo_id FK
        bigint herramienta_id FK
        int cantidad_prestada
    }
    DEVOLUCION {
        bigint devolucion_id PK
        bigint prestamo_detalle_id FK
        bigint receptor_id FK
        int cantidad_devuelta
        datetime fecha
        string observaciones
    }
```

## Reglas de integridad para la implementación

1. Todos los identificadores son obligatorios. Son opcionales el empleado de una cita, el empleado ejecutor de un servicio aún sin asignar, la orden asociada a un préstamo, la fecha de cierre y los datos de contacto no disponibles. El motivo de rechazo es obligatorio si hay cantidad rechazada.
2. Marca y nombre de modelo forman una combinación única. También son únicas las parejas diagnóstico/versión (`diagnostico_id`, `version`), presupuesto/servicio, presupuesto/refacción, orden/servicio y préstamo/herramienta.
3. Cada cita tiene como máximo un diagnóstico. Un diagnóstico puede tener varias versiones de presupuesto, pero como máximo una versión aceptada. Cada presupuesto puede originar como máximo una orden y debe estar aceptado al abrirla.
4. Los presupuestos en borrador pueden estar vacíos. Antes de emitirlos deben tener al menos un servicio o una refacción. Toda orden copia los servicios y precios autorizados de su presupuesto; las refacciones se solicitan contra sus partidas aprobadas. Los cambios posteriores requieren actualizar la autorización.
5. Los importes se implementarán con `NUMERIC(12,2)` y serán no negativos. Las cantidades de servicios usarán `NUMERIC(10,2)`; las de piezas y herramientas serán enteras. Todas las cantidades de partidas, solicitudes, préstamos y devoluciones serán mayores que cero.
6. Las existencias, el stock mínimo y las cantidades de herramientas serán no negativos; las herramientas fuera de servicio no podrán superar el total. Cada refacción debe contar con su fila de inventario, creada en la misma transacción.
7. Cada entrega corresponde a una solicitud de una sola refacción. `cantidad_entregada = cantidad_aceptada + cantidad_rechazada`; aceptadas y rechazadas admiten cero. La suma de cantidades aceptadas no puede superar lo solicitado. Se asume que el rechazo se registra al recibir y que la pieza rechazada regresa inmediatamente al almacén: la salida neta de inventario es la cantidad aceptada. Un rechazo posterior requeriría otro proceso.
8. Un préstamo debe contener al menos un detalle. Una devolución registra una cantidad de un detalle y permite devoluciones parciales sucesivas. La suma de devoluciones nunca puede superar lo prestado. Se cierra el préstamo cuando todos sus detalles están completamente devueltos.
9. La disponibilidad de una herramienta se calcula como cantidad total menos cantidad fuera de servicio menos cantidades pendientes de devolución. Un préstamo no puede superar esa disponibilidad. El código identifica un tipo de herramienta intercambiable; el seguimiento por número de serie requeriría una entidad de ejemplares.
10. La vigencia del presupuesto no puede preceder a su emisión; el cierre de la orden no puede preceder a su apertura; el límite y las devoluciones no pueden preceder al préstamo. Se usarán marcas de tiempo con zona horaria para los eventos.
11. Las sumas entre filas, las transiciones de estado y las operaciones de inventario requieren transacciones y bloqueo de las filas afectadas; un `CHECK` por fila no basta para garantizarlas ante concurrencia.
12. Los registros con historial se conservarán mediante estados o desactivación. Las claves foráneas impedirán eliminar clientes, vehículos, empleados o catálogos que tengan operaciones relacionadas.

## Correspondencia con los casos de la hoja

| Proceso | Entidades principales |
|---|---|
| Caso A: cita, diagnóstico, presupuesto y orden | `CITA`, `DIAGNOSTICO`, `PRESUPUESTO`, sus dos detalles, `ORDEN_TRABAJO`, `ORDEN_SERVICIO` |
| Caso B: préstamo y devolución parcial | `HERRAMIENTA`, `PRESTAMO`, `PRESTAMO_DETALLE`, `DEVOLUCION` |
| Caso C: entrega y rechazo de refacciones | `SOLICITUD_REFACCION`, `ENTREGA_REFACCION`, `INVENTARIO_REFACCION` |
| Auditoría posterior, punto 024 | `tb_logs`, fuera del conteo y del MER funcional inicial |

Este documento cubre el diseño inicial del MER. El diccionario SQL, los scripts de creación, roles, datos y pruebas corresponden a los siguientes puntos de la práctica.
