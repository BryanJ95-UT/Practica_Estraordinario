# Avance de la práctica

Registro del 15 de diciembre de 2026. «Validado en SQL» significa ejecutado en PostgreSQL embebido 19.0 mediante PGlite 0.6.3; no significa ejecutado en el contenedor PostgreSQL 17 configurado en Compose.

| Punto | Entregable | Estado |
|---|---|---|
| 009 | `scripts/evidencia-ssh.ps1` | Preparado; faltan servidor y usuario para registrar Linux, Docker y Compose remotos. |
| 010 | Repositorio y `.gitignore` | Repositorio con remoto `origin` y commit inicial `25aff62`. Los entregables se incluyen en esta entrega; `.gitignore` excluye contraseñas, dependencias locales y evidencias. |
| 011 | `docs/diseno-mer.md` | MER de 25 entidades, cardinalidades y supuestos. |
| 012 | `docs/diccionario-sql.md`, `consultas/diccionario.sql` | Diccionario generado desde los catálogos de PostgreSQL. |
| 013 | `compose.yaml`, `.env.example`, `config/servers.json` | Configuración validada con `docker compose config --quiet`. Motor Docker no disponible: contenedores, red y persistencia sin prueba de ejecución. |
| 014 | Instrucciones de pgAdmin y túnel en `docs/operacion.md` | Pendiente demostración local/remota con servidor operativo. |
| 015 | `POSTGRES_DB=mecagest`, `sql/01_schema.sql` | Creación reproducible configurada. Esquema validado en la conexión embebida; creación mediante entrypoint Docker pendiente. |
| 016 | `sql/01_schema.sql` | 25 tablas funcionales más `tb_logs`, claves y relaciones; validado en SQL. |
| 017 | `sql/01_schema.sql`, `sql/02_reglas_auditoria.sql` | Restricciones por fila y reglas entre tablas; pruebas SQL aprobadas. |
| 018 | `sql/03_roles.sql` | Siete roles funcionales y siete usuarios de prueba; creación validada en SQL. |
| 019 | `tests/02_permisos.sql` | Permisos probados con SET ROLE y denegación al cliente. Autenticación TCP preparada en el ejecutor Docker, pendiente de ejecución real. |
| 020 | `sql/04_datos.sql` | Catálogos y entidades de ejemplo cargados y validados. Falta contrastar los mínimos del enunciado completo. |
| 021 | `casos/21_caso_a.sql` | Caso de ejemplo ejecutado: total exacto 1070.00 y orden generada. |
| 022 | `casos/22_caso_b.sql` | Préstamo y devolución parcial ejecutados en transacciones separadas: dos pendientes. |
| 023 | `casos/23_caso_c.sql` | Entrega/rechazo ejecutados: solicitud parcial y 19 juegos de balatas restantes. |
| 024 | `sql/02_reglas_auditoria.sql`, `tests/01_integridad.sql` | INSERT/UPDATE/DELETE de orden e inventario auditados; pruebas SQL aprobadas. |

## Comprobaciones realizadas

```text
PostgreSQL 19.0 (PGlite 0.6.3)
OK sql/01_schema.sql
OK sql/02_reglas_auditoria.sql
OK sql/03_roles.sql
OK sql/04_datos.sql
OK casos/21_caso_a.sql
OK casos/22_caso_b.sql
OK casos/23_caso_c.sql
OK tests/01_integridad.sql
OK tests/02_permisos.sql
OK docs/diccionario-sql.md generado
docker compose config --quiet: OK
Scripts PowerShell: sintaxis OK
```

El motor Docker no respondió en el pipe `dockerDesktopLinuxEngine`. `docker desktop start` informó que falta la clave de registro de instalación de Docker Desktop. No se modificó la instalación del equipo. WSL tampoco estuvo accesible desde este entorno. No se generaron capturas ni resultados remotos ficticios.

## Pendiente para cerrar la evidencia

1. Poner en funcionamiento Docker Engine local o usar el servidor Linux asignado.
2. Ejecutar `scripts/iniciar.ps1` y `scripts/ejecutar-practica.ps1` para verificar la versión PostgreSQL del contenedor, inicialización, autenticación TCP y resultados reales.
3. Registrar versiones por SSH y demostrar pgAdmin remoto mediante el túnel documentado.
4. Contrastar los datos de ejemplo con los enunciados completos de A/B/C, si establecen otros datos o cantidades.

La prueba embebida verifica SQL y permisos en una sesión. No verifica conexiones concurrentes, autenticación por contraseña, compatibilidad de imágenes, red, persistencia ni interfaz pgAdmin.
