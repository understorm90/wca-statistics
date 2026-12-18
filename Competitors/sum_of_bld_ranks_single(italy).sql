-- Competitors without a result in an event get the last world rank + 1
SELECT p.name AS `Name`,
       p.wca_id AS `WCA ID`,
       SUM(IFNULL(r.world_rank, e.last_rank)) AS `Sum of world ranks`,
       MAX(CASE WHEN e.event_id = '333bf' THEN IFNULL(r.world_rank, e.last_rank) END) AS `3x3 blindfolded`,
       MAX(CASE WHEN e.event_id = '333mbf' THEN IFNULL(r.world_rank, e.last_rank) END) AS `3x3 multi-blind`,
       MAX(CASE WHEN e.event_id = '444bf' THEN IFNULL(r.world_rank, e.last_rank) END) AS `4x4 blindfolded`,
       MAX(CASE WHEN e.event_id = '555bf' THEN IFNULL(r.world_rank, e.last_rank) END) AS `5x5 blindfolded`
FROM   persons p
       CROSS JOIN (SELECT event_id, COUNT(*) + 1 AS last_rank
                   FROM   ranks_single
                   WHERE  event_id IN ('333bf', '333mbf', '444bf', '555bf')
                   GROUP  BY event_id) e
       LEFT JOIN ranks_single r ON r.person_id = p.wca_id AND r.event_id = e.event_id
WHERE  p.sub_id = 1
       AND p.country_id = 'Italy'
GROUP  BY p.wca_id, p.name
ORDER  BY `Sum of world ranks`, p.name
LIMIT  50