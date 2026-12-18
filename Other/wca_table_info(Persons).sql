SELECT column_name    AS `Column`,
       column_type    AS `Type`,
       is_nullable    AS `Nullable`,
       column_key     AS `Key`,
       column_default AS `Default value`
FROM   information_schema.columns
WHERE  table_schema = DATABASE()
       AND table_name = 'persons'
ORDER  BY ordinal_position