// Prueba alternativa de SQL con PostgreSQL WASM. No sustituye Docker, red ni autenticación TCP.
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const { PGlite } = require('../.local-validation/node_modules/@electric-sql/pglite');
const root = path.resolve(__dirname, '..');
const variables = { test_password: crypto.randomBytes(24).toString('hex') };
function substitute(sql) {
  return sql.replace(/:'(\w+)'/g, (_, k) => "'" + String(variables[k]).replaceAll("'", "''") + "'")
    .replace(/(?<!:):(\w+)/g, (match, k) => {
      if (!(k in variables)) throw new Error(`Variable psql desconocida: ${k}`);
      return String(variables[k]);
    });
}
async function runFile(db, file) {
  let buffer = '';
  for (let line of fs.readFileSync(path.join(root, file), 'utf8').split(/\r?\n/)) {
    if (/^\\(?:set|getenv)/.test(line)) continue;
    const meta = line.match(/\\(gset|gexec)\s*(\w*)\s*$/);
    if (meta) {
      buffer += line.slice(0, meta.index) + '\n';
      const results = await db.exec(substitute(buffer));
      const rows = results.at(-1)?.rows ?? [];
      if (meta[1] === 'gset') {
        if (rows.length !== 1) throw new Error(`gset esperaba una fila: ${file}`);
        for (const [key, value] of Object.entries(rows[0])) variables[meta[2] + key] = value;
      } else {
        for (const row of rows) await db.exec(String(Object.values(row)[0]));
      }
      buffer = '';
    } else buffer += line + '\n';
  }
  if (buffer.trim()) await db.exec(substitute(buffer));
  console.log(`OK ${file}`);
}
(async () => {
  const db = new PGlite();
  try {
    console.log((await db.query('SELECT version()')).rows[0].version);
    // Los objetos se prueban en la conexión embebida postgres. Se crea mecagest
    // para validar sin modificaciones los GRANT y ALTER ROLE de los scripts.
    await db.exec('CREATE DATABASE mecagest');
    for (const file of ['sql/01_schema.sql','sql/02_reglas_auditoria.sql','sql/03_roles.sql',
      'sql/04_datos.sql','casos/21_caso_a.sql','casos/22_caso_b.sql','casos/23_caso_c.sql',
      'tests/01_integridad.sql','tests/02_permisos.sql']) await runFile(db, file);
    const columns = await db.query(fs.readFileSync(path.join(root,'consultas/diccionario.sql'),'utf8'));
    let md = '# Diccionario SQL — Mecagest\n\nGenerado desde los catálogos de PostgreSQL a partir de los scripts del proyecto. Incluye 25 entidades y `tb_logs`.\n\n';
    let table = '';
    for (const r of columns.rows) {
      if (table !== r.tabla) {
        table = r.tabla;
        md += `\n## ${table}\n\n| Columna | Tipo | Nulo | Predeterminado | Claves y restricciones |\n|---|---|---|---|---|\n`;
      }
      const clean = x => String(x ?? '—').replaceAll('|','\\|').replaceAll('\n',' ');
      md += `| ${r.columna} | ${r.tipo} | ${r.admite_nulo ? 'Sí' : 'No'} | ${clean(r.predeterminado)} | ${clean(r.restricciones)} |\n`;
    }
    md += '\nLas restricciones entre filas, estados, disponibilidad y auditoría se implementan con los triggers de `sql/02_reglas_auditoria.sql`; consulta `docs/operacion.md`. Los importes utilizan NUMERIC para conservar exactitud decimal.\n';
    fs.writeFileSync(path.join(root,'docs/diccionario-sql.md'),md);
    console.log('OK docs/diccionario-sql.md generado');
  } finally { await db.close(); }
})().catch(error => { console.error(error); process.exitCode = 1; });
