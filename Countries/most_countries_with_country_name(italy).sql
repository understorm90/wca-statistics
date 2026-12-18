SELECT p.name                       AS `Name`,
       p.wca_id                     AS `WCA ID`,
       COUNT(DISTINCT c.country_id) AS `Countries visited`,
       GROUP_CONCAT(DISTINCT c.country_id ORDER BY c.country_id SEPARATOR ', ') AS `Country list`
FROM   results r
       JOIN competitions c ON c.id = r.competition_id
       JOIN persons p ON p.wca_id = r.person_id AND p.sub_id = 1
WHERE  r.country_id = 'Italy'
       AND c.country_id NOT REGEXP '^X[A-Z]$'
GROUP  BY p.wca_id, p.name
ORDER  BY `Countries visited` DESC, p.name
LIMIT  50