-- World ranks are computed from results: the ranks tables are empty on the statistics website
-- Competitors without a result in an event get the number of ranked people + 1
WITH world_ranks AS (
    SELECT event_id,
           person_id,
           RANK() OVER (PARTITION BY event_id ORDER BY MIN(best)) AS world_rank
    FROM   results
    WHERE  best > 0
           AND event_id IN ('222', '333', '444', '555', '666', '777', '333bf', '333mbf', '333fm', '333oh', 'clock', 'minx', 'pyram', 'skewb', 'sq1', '444bf', '555bf', '333ft', 'magic', 'mmagic')
    GROUP  BY event_id, person_id
), last_ranks AS (
    SELECT event_id, COUNT(*) + 1 AS last_rank
    FROM   world_ranks
    GROUP  BY event_id
)
SELECT p.name AS `Name`,
       p.wca_id AS `WCA ID`,
       SUM(IFNULL(r.world_rank, e.last_rank)) AS `Sum of world ranks`,
       MAX(CASE WHEN e.event_id = '222' THEN IFNULL(r.world_rank, e.last_rank) END) AS `2x2`,
       MAX(CASE WHEN e.event_id = '333' THEN IFNULL(r.world_rank, e.last_rank) END) AS `3x3`,
       MAX(CASE WHEN e.event_id = '444' THEN IFNULL(r.world_rank, e.last_rank) END) AS `4x4`,
       MAX(CASE WHEN e.event_id = '555' THEN IFNULL(r.world_rank, e.last_rank) END) AS `5x5`,
       MAX(CASE WHEN e.event_id = '666' THEN IFNULL(r.world_rank, e.last_rank) END) AS `6x6`,
       MAX(CASE WHEN e.event_id = '777' THEN IFNULL(r.world_rank, e.last_rank) END) AS `7x7`,
       MAX(CASE WHEN e.event_id = '333bf' THEN IFNULL(r.world_rank, e.last_rank) END) AS `3x3 blindfolded`,
       MAX(CASE WHEN e.event_id = '333mbf' THEN IFNULL(r.world_rank, e.last_rank) END) AS `3x3 multi-blind`,
       MAX(CASE WHEN e.event_id = '333fm' THEN IFNULL(r.world_rank, e.last_rank) END) AS `3x3 fewest moves`,
       MAX(CASE WHEN e.event_id = '333oh' THEN IFNULL(r.world_rank, e.last_rank) END) AS `3x3 one-handed`,
       MAX(CASE WHEN e.event_id = 'clock' THEN IFNULL(r.world_rank, e.last_rank) END) AS `Clock`,
       MAX(CASE WHEN e.event_id = 'minx' THEN IFNULL(r.world_rank, e.last_rank) END) AS `Megaminx`,
       MAX(CASE WHEN e.event_id = 'pyram' THEN IFNULL(r.world_rank, e.last_rank) END) AS `Pyraminx`,
       MAX(CASE WHEN e.event_id = 'skewb' THEN IFNULL(r.world_rank, e.last_rank) END) AS `Skewb`,
       MAX(CASE WHEN e.event_id = 'sq1' THEN IFNULL(r.world_rank, e.last_rank) END) AS `Square-1`,
       MAX(CASE WHEN e.event_id = '444bf' THEN IFNULL(r.world_rank, e.last_rank) END) AS `4x4 blindfolded`,
       MAX(CASE WHEN e.event_id = '555bf' THEN IFNULL(r.world_rank, e.last_rank) END) AS `5x5 blindfolded`,
       MAX(CASE WHEN e.event_id = '333ft' THEN IFNULL(r.world_rank, e.last_rank) END) AS `3x3 with feet`,
       MAX(CASE WHEN e.event_id = 'magic' THEN IFNULL(r.world_rank, e.last_rank) END) AS `Magic`,
       MAX(CASE WHEN e.event_id = 'mmagic' THEN IFNULL(r.world_rank, e.last_rank) END) AS `Master Magic`
FROM   persons p
       CROSS JOIN last_ranks e
       LEFT JOIN world_ranks r ON r.person_id = p.wca_id AND r.event_id = e.event_id
WHERE  p.sub_id = 1
       AND p.country_id = 'Italy'
GROUP  BY p.wca_id, p.name
ORDER  BY `Sum of world ranks`, p.name
LIMIT  50