SELECT p.name         AS `Name`,
       p.wca_id       AS `WCA ID`,
       SUM(r.pos = 1) AS `Gold medals`,
       SUM(r.pos = 2) AS `Silver medals`,
       SUM(r.pos = 3) AS `Bronze medals`,
       COUNT(*)       AS `Total medals`
FROM   results r
       JOIN persons p ON p.wca_id = r.person_id AND p.sub_id = 1
WHERE  r.round_type_id IN ('c', 'f')
       AND r.pos IN (1, 2, 3)
       AND r.best > 0
       AND r.country_id = 'Italy'
GROUP  BY p.wca_id, p.name
ORDER  BY `Gold medals` DESC, `Silver medals` DESC, `Bronze medals` DESC, p.name
LIMIT  50