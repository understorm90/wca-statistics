SELECT p.name                     AS `Name`,
       p.wca_id                   AS `WCA ID`,
       COUNT(DISTINCT r.event_id) AS `Events with a podium`,
       GROUP_CONCAT(DISTINCT e.name ORDER BY e.`rank` SEPARATOR ', ') AS `Event list`
FROM   results r
       JOIN events e ON e.id = r.event_id
       JOIN persons p ON p.wca_id = r.person_id AND p.sub_id = 1
WHERE  r.round_type_id IN ('c', 'f')
       AND r.pos IN (1, 2, 3)
       AND r.best > 0
       AND r.country_id = 'Italy'
GROUP  BY p.wca_id, p.name
ORDER  BY `Events with a podium` DESC, p.name
LIMIT  50