SELECT p.name                           AS `Name`,
       p.wca_id                         AS `WCA ID`,
       COUNT(DISTINCT r.competition_id) AS `Competitions`
FROM   results r
       JOIN persons p ON p.wca_id = r.person_id AND p.sub_id = 1
WHERE  r.country_id = 'Italy'
GROUP  BY p.wca_id, p.name
ORDER  BY `Competitions` DESC, p.name
LIMIT  50