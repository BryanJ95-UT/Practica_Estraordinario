SELECT c.relname AS tabla,a.attname AS columna,
 pg_catalog.format_type(a.atttypid,a.atttypmod) AS tipo,
 NOT a.attnotnull AS admite_nulo,
 CASE WHEN a.attidentity<>'' THEN 'GENERATED ALWAYS AS IDENTITY'
 ELSE pg_get_expr(d.adbin,d.adrelid) END AS predeterminado,
 (SELECT string_agg(con.conname||': '||pg_get_constraintdef(con.oid),'; ' ORDER BY con.conname)
  FROM pg_constraint con WHERE con.conrelid=c.oid AND a.attnum=ANY(con.conkey)) AS restricciones
FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
JOIN pg_attribute a ON a.attrelid=c.oid AND a.attnum>0 AND NOT a.attisdropped
LEFT JOIN pg_attrdef d ON d.adrelid=c.oid AND d.adnum=a.attnum
WHERE n.nspname='taller' AND c.relkind='r'
ORDER BY c.relname,a.attnum;
