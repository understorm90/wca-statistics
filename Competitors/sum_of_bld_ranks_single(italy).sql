SELECT name Name, wca_id, country_id Country, r3bf + r3mbf + 444bf + 555bf Sum, 
    r3bf '3x3 blindfolded',
    r3mbf '3x3 multibld',
    444bf '4x4 blindfolded',
    555bf '5x5 blindfolded'
FROM (
    SELECT p.wca_id,
        p.name,
        p.country_id,
        (SELECT IFNULL((SELECT world_rank FROM ranks_single WHERE person_id = p.wca_id AND event_id = '333bf'),(SELECT COUNT(world_rank)+1 FROM ranks_single where event_id = '333bf'))) r3bf,
        (SELECT IFNULL((SELECT world_rank FROM ranks_single WHERE person_id = p.wca_id AND event_id = '333mbf'),(SELECT COUNT(world_rank)+1 FROM ranks_single where event_id = '333mbf'))) r3mbf,
        (SELECT IFNULL((SELECT world_rank FROM ranks_single WHERE person_id = p.wca_id AND event_id = '444bf'),(SELECT COUNT(world_rank)+1 FROM ranks_single where event_id = '444bf'))) 444bf,
        (SELECT IFNULL((SELECT world_rank FROM ranks_single WHERE person_id = p.wca_id AND event_id = '555bf'),(SELECT COUNT(world_rank)+1 FROM ranks_single where event_id = '555bf'))) 555bf
    FROM persons p WHERE p.sub_id = 1 AND p.country_id = 'Italy') r
WHERE country_id = 'Italy'
ORDER BY Sum ASC