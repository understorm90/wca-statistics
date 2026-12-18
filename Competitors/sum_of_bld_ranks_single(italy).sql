-- Italian ranks are computed from results: the ranks tables are empty on the statistics website
-- Competitors without a result in an event get the number of ranked Italians + 1
WITH italian_ranks AS (
    SELECT r.event_id,
           r.person_id,
           RANK() OVER (PARTITION BY r.event_id ORDER BY MIN(r.best)) AS italian_rank
    FROM   results r
    WHERE  r.country_id = 'Italy'
           AND r.best > 0
           AND r.event_id IN ('333bf', '333mbf', '444bf', '555bf')
    GROUP  BY r.event_id, r.person_id
), last_ranks AS (
    SELECT event_id, COUNT(*) + 1 AS last_rank
    FROM   italian_ranks
    GROUP  BY event_id
)
SELECT p.name AS `Name`,
       p.wca_id AS `WCA ID`,
       SUM(IFNULL(r.italian_rank, e.last_rank)) AS `Sum of Italian ranks`,
       MAX(CASE WHEN e.event_id = '333bf' THEN IFNULL(r.italian_rank, e.last_rank) END) AS `3x3 blindfolded`,
       MAX(CASE WHEN e.event_id = '333mbf' THEN IFNULL(r.italian_rank, e.last_rank) END) AS `3x3 multi-blind`,
       MAX(CASE WHEN e.event_id = '444bf' THEN IFNULL(r.italian_rank, e.last_rank) END) AS `4x4 blindfolded`,
       MAX(CASE WHEN e.event_id = '555bf' THEN IFNULL(r.italian_rank, e.last_rank) END) AS `5x5 blindfolded`
FROM   persons p
       CROSS JOIN last_ranks e
       LEFT JOIN italian_ranks r ON r.person_id = p.wca_id AND r.event_id = e.event_id
WHERE  p.sub_id = 1
       AND p.country_id = 'Italy'
GROUP  BY p.wca_id, p.name
ORDER  BY `Sum of Italian ranks`, p.name
LIMIT  50