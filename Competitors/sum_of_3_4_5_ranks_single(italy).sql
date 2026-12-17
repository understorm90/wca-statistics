SELECT name Name, wca_id, country_id Country, r3 + r4 + r5 Sum, 
    r3 '3x3',
    r4 '4x4',
    r5 '5x5'
FROM (SELECT p.wca_id, p.name, p.country_id,
        (SELECT world_rank FROM ranks_single WHERE person_id = p.wca_id AND event_id = '333') r3,
        (SELECT world_rank FROM ranks_single WHERE person_id = p.wca_id AND event_id = '444') r4,
        (SELECT world_rank FROM ranks_single WHERE person_id = p.wca_id AND event_id = '555') r5
    FROM persons p WHERE p.sub_id = 1 AND p.country_id = 'Italy') r
WHERE
    r3 IS NOT NULL
    AND r4 IS NOT NULL
    AND r5 IS NOT NULL
    AND country_id = 'Italy'
ORDER BY Sum ASC
LIMIT 20