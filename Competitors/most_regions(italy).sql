-- The WCA database has no regions: they come from the city, so add new cities to the list below
-- Missing regions: only regions that have hosted at least one competition
WITH italian_competitions AS (
    SELECT id,
           CASE
               WHEN city IN ('Francavilla al Mare') THEN 'Abruzzo'
               WHEN city IN ('Catanzaro Lido', 'Lamezia Terme') THEN 'Calabria'
               WHEN city IN ('Acerra', 'Benevento', 'Capodrise', 'Casagiove', 'Salerno', 'San Sebastiano Al Vesuvio', 'Sessa Aurunca') THEN 'Campania'
               WHEN city IN ('Bagnolo in Piano', 'Carpi', 'Castenaso', 'Crevalcore', 'Fiorano Modenese', 'Forlì', 'Piacenza') THEN 'Emilia-Romagna'
               WHEN city IN ('San Daniele del Friuli', 'Trieste', 'Venzone') THEN 'Friuli-Venezia Giulia'
               WHEN city IN ('Anzio', 'Guidonia Montecelio', 'Latina', 'Monterotondo', 'Nepi', 'Roma', 'Rome') THEN 'Lazio'
               WHEN city IN ('Genova', 'Sarzana') THEN 'Liguria'
               WHEN city IN ('Bergamo', 'Buccinasco', 'Case Nuove', 'Casorezzo', 'Cenate Sotto', 'Corsico', 'Desio', 'Gallarate', 'Gessate', 'Ispra', 'Legnano', 'Lodi', 'Malegno', 'Mantova', 'Milan', 'Milano', 'Monza', 'Muggiò', 'Treviglio', 'Varese', 'Viganò', 'Vigevano') THEN 'Lombardia'
               WHEN city IN ('Pesaro') THEN 'Marche'
               WHEN city IN ('Biella', 'Ivrea', 'Turin') THEN 'Piemonte'
               WHEN city IN ('Brindisi', 'Foggia', 'Lecce', 'Lucera', 'Manduria', 'Rodi Garganico', 'San Severo', 'San Vito dei Normanni') THEN 'Puglia'
               WHEN city IN ('Cagliari') THEN 'Sardegna'
               WHEN city IN ('Catania', 'Lipari', 'Misterbianco', 'Palermo', 'Paternò', 'San Giuseppe Jato', 'San Gregorio di Catania', 'Santa Maria La Stella', 'Valverde') THEN 'Sicilia'
               WHEN city IN ('Firenze', 'Florence', 'Montecatini Terme', 'Montemurlo') THEN 'Toscana'
               WHEN city IN ('Bolzano', 'Borgo Valsugana', 'Cles', 'Laives', 'Povo', 'Rovereto', 'Villazzano') THEN 'Trentino-Alto Adige'
               WHEN city IN ('Foligno', 'Giano Dell''Umbria') THEN 'Umbria'
               WHEN city IN ('Aosta', 'Saint Vincent') THEN 'Valle d''Aosta'
               WHEN city IN ('Belluno', 'Campiglia dei Berici', 'Cavarzere', 'Cerea', 'Dosson di Casier', 'Dueville', 'Feltre', 'Illasi', 'Minerbe', 'Monticello Conte Otto', 'Rovigo', 'Schio', 'Vedelago', 'Verona') THEN 'Veneto'
           END AS region
    FROM   (SELECT id,
                   TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(city_name, '(', 1), ',', 1)) AS city
            FROM   competitions
            WHERE  country_id = 'Italy') c
), visits AS (
    SELECT r.person_id, i.region, COUNT(DISTINCT i.id) AS n_competitions
    FROM   italian_competitions i
           JOIN results r ON r.competition_id = i.id
    WHERE  i.region IS NOT NULL
    GROUP  BY r.person_id, i.region
), regions AS (
    SELECT DISTINCT region FROM visits
), top_competitors AS (
    SELECT p.name, p.wca_id, p.country_id,
           COUNT(*) AS n_regions,
           SUM(v.n_competitions) AS n_competitions,
           GROUP_CONCAT(v.region ORDER BY v.region SEPARATOR ', ') AS region_list
    FROM   visits v
           JOIN persons p ON p.wca_id = v.person_id AND p.sub_id = 1
    GROUP  BY p.wca_id, p.name, p.country_id
    ORDER  BY n_regions DESC, n_competitions DESC, p.name
    LIMIT  50
)
SELECT t.name           AS `Name`,
       t.wca_id         AS `WCA ID`,
       t.country_id     AS `Nationality`,
       t.n_regions      AS `Regions visited`,
       t.n_competitions AS `Competitions in Italy`,
       t.region_list    AS `Region list`,
       IFNULL((SELECT GROUP_CONCAT(g.region ORDER BY g.region SEPARATOR ', ')
        FROM   regions g
        WHERE  g.region NOT IN (SELECT v.region FROM visits v WHERE v.person_id = t.wca_id)), '-') AS `Missing regions`
FROM   top_competitors t
ORDER  BY t.n_regions DESC, t.n_competitions DESC, t.name
LIMIT  50