# Mecagest — Práctica de bases de datos

Diseño de una base de datos para la gestión de un taller mecánico.

- [Modelo entidad-relación: 25 tablas, cardinalidades y reglas de integridad](docs/diseno-mer.md)
- [Diccionario SQL: tipos, nulabilidad, claves y restricciones](docs/diccionario-sql.md)
- [Instalación, casos, roles y evidencias](docs/operacion.md)
- [Estado por punto de la práctica y validaciones realizadas](docs/avance.md)

## Inicio

Con Docker Engine activo, ejecuta desde PowerShell:

```powershell
./scripts/iniciar.ps1
./scripts/ejecutar-practica.ps1
```

El primer comando genera `.env` con claves aleatorias e inicia PostgreSQL y pgAdmin con volúmenes persistentes. El segundo registra los casos A/B/C y ejecuta pruebas de integridad, auditoría y permisos. Abre <http://localhost:5050> y consulta las credenciales locales en `.env`.

Los scripts de casos se ejecutan una sola vez sobre la carga inicial. Las pruebas pueden repetirse con `./scripts/ejecutar-practica.ps1 -SoloPruebas`. No se eliminan datos automáticamente.

El diseño y los datos son una propuesta basada en los procesos visibles en la hoja. Los supuestos deben validarse con los enunciados completos de A, B y C. La prueba SQL embebida pasó; la ejecución real de Compose, SSH y pgAdmin remoto sigue pendiente (ver avance).
