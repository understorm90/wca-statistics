SELECT table_name AS `Table`,
       table_rows AS `Approximate rows`
FROM   information_schema.tables
WHERE  table_type = 'BASE TABLE'
       AND table_schema = DATABASE()
ORDER  BY table_name