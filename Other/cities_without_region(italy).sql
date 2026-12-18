-- Cities missing from the lists in most_regions(italy) and most_competitions_by_province(italy)
-- If a city shows up here, add it to both queries and to the list below
SELECT city            AS `City`,
       COUNT(*)        AS `Competitions`,
       MIN(start_date) AS `First competition`,
       MAX(start_date) AS `Last competition`
FROM   (SELECT start_date,
               TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(city_name, '(', 1), ',', 1)) AS city
        FROM   competitions
        WHERE  country_id = 'Italy'
               AND cancelled_at IS NULL) c
WHERE  city NOT IN ('Multiple cities',
                    'Acerra', 'Anzio', 'Aosta', 'Bagnolo in Piano', 'Belluno', 'Benevento', 'Bergamo', 'Biella',
                    'Bolzano', 'Borgo Valsugana', 'Brindisi', 'Buccinasco', 'Cagliari', 'Campiglia dei Berici',
                    'Capodrise', 'Carpi', 'Casagiove', 'Case Nuove', 'Casorezzo', 'Castenaso', 'Catania',
                    'Catanzaro Lido', 'Cavarzere', 'Cenate Sotto', 'Cerea', 'Cles', 'Corsico', 'Crevalcore',
                    'Desio', 'Dosson di Casier', 'Dueville', 'Feltre', 'Fiorano Modenese', 'Firenze', 'Florence',
                    'Foggia', 'Foligno', 'Forlì', 'Francavilla al Mare', 'Gallarate', 'Genova', 'Gessate',
                    'Giano Dell''Umbria', 'Guidonia Montecelio', 'Illasi', 'Ispra', 'Ivrea', 'Laives',
                    'Lamezia Terme', 'Latina', 'Lecce', 'Legnano', 'Lipari', 'Lodi', 'Lucera', 'Malegno',
                    'Manduria', 'Mantova', 'Milan', 'Milano', 'Minerbe', 'Misterbianco', 'Montecatini Terme',
                    'Montemurlo', 'Monterotondo', 'Monticello Conte Otto', 'Monza', 'Muggiò', 'Nepi', 'Palermo',
                    'Paternò', 'Pesaro', 'Piacenza', 'Povo', 'Rodi Garganico', 'Roma', 'Rome', 'Rovereto',
                    'Rovigo', 'Saint Vincent', 'Salerno', 'San Daniele del Friuli', 'San Giuseppe Jato',
                    'San Gregorio di Catania', 'San Sebastiano Al Vesuvio', 'San Severo', 'San Vito dei Normanni',
                    'Santa Maria La Stella', 'Sarzana', 'Schio', 'Sessa Aurunca', 'Treviglio', 'Trieste', 'Turin',
                    'Valverde', 'Varese', 'Vedelago', 'Venzone', 'Verona', 'Viganò', 'Vigevano', 'Villazzano')
GROUP  BY city
ORDER  BY `Competitions` DESC, city
LIMIT  50