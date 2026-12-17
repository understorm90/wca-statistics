SELECT person_name,
       sum( case when pos = 1 then 1 else 0 end ) Golds,
       sum( case when pos = 2 then 1 else 0 end ) Silvers,
       sum( case when pos = 3 then 1 else 0 end ) Bronzes
FROM   results
WHERE  round_type_id IN ( 'c', 'f' )
       AND best > 0
       AND country_id = 'Italy'
GROUP  BY person_name
ORDER  BY Golds DESC
LIMIT  20