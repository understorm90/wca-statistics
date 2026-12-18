SELECT p.name                                        AS `Name`,
       p.wca_id                                      AS `WCA ID`,
       r3.world_rank + r4.world_rank + r5.world_rank AS `Sum of world ranks`,
       r3.world_rank                                 AS `3x3 world rank`,
       r4.world_rank                                 AS `4x4 world rank`,
       r5.world_rank                                 AS `5x5 world rank`
FROM   persons p
       JOIN ranks_single r3 ON r3.person_id = p.wca_id AND r3.event_id = '333'
       JOIN ranks_single r4 ON r4.person_id = p.wca_id AND r4.event_id = '444'
       JOIN ranks_single r5 ON r5.person_id = p.wca_id AND r5.event_id = '555'
WHERE  p.sub_id = 1
       AND p.country_id = 'Italy'
ORDER  BY `Sum of world ranks`, p.name
LIMIT  50