-- Italian ranks are computed from results: the ranks tables are empty on the statistics website
WITH italian_ranks AS (
    SELECT r.event_id,
           r.person_id,
           RANK() OVER (PARTITION BY r.event_id ORDER BY MIN(r.best)) AS italian_rank
    FROM   results r
    WHERE  r.country_id = 'Italy'
           AND r.best > 0
           AND r.event_id IN ('333', '444', '555')
    GROUP  BY r.event_id, r.person_id
)
SELECT p.name                                              AS `Name`,
       p.wca_id                                            AS `WCA ID`,
       r3.italian_rank + r4.italian_rank + r5.italian_rank AS `Sum of Italian ranks`,
       r3.italian_rank                                     AS `3x3 Italian rank`,
       r4.italian_rank                                     AS `4x4 Italian rank`,
       r5.italian_rank                                     AS `5x5 Italian rank`
FROM   persons p
       JOIN italian_ranks r3 ON r3.person_id = p.wca_id AND r3.event_id = '333'
       JOIN italian_ranks r4 ON r4.person_id = p.wca_id AND r4.event_id = '444'
       JOIN italian_ranks r5 ON r5.person_id = p.wca_id AND r5.event_id = '555'
WHERE  p.sub_id = 1
       AND p.country_id = 'Italy'
ORDER  BY `Sum of Italian ranks`, p.name
LIMIT  50