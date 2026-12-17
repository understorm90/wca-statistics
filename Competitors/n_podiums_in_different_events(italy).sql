SELECT person_id               AS WCAid,
       person_name             AS name,
       COUNT(DISTINCT event_id) AS nPodiumsInDifferentEvents
FROM   results r
       JOIN competitions comp ON r.competition_id = comp.id
       JOIN countries c ON r.country_id = c.id
WHERE  r.round_type_id IN ( 'f', 'c' )
       AND r.pos IN ( 1, 2, 3 )
       AND r.best > 0
       AND r.country_id = 'Italy'
GROUP BY r.person_id, r.person_name
ORDER BY nPodiumsInDifferentEvents DESC 