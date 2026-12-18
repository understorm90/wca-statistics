-- The WCA database has no provinces: they come from the city, so add new cities to the list below
SELECT SUBSTRING_INDEX(place, '|', 1)  AS `Province`,
       SUBSTRING_INDEX(place, '|', -1) AS `Region`,
       COUNT(*)                        AS `Competitions`,
       SUM(start_date > CURDATE())     AS `Upcoming`,
       MIN(start_date)                 AS `First competition`,
       MAX(start_date)                 AS `Last competition`,
       GROUP_CONCAT(DISTINCT city ORDER BY city SEPARATOR ', ') AS `Cities`
FROM   (
    SELECT start_date, city,
           CASE
               WHEN city IN ('Aosta', 'Saint Vincent') THEN 'Aosta|Valle d''Aosta'
               WHEN city IN ('Belluno', 'Feltre') THEN 'Belluno|Veneto'
               WHEN city IN ('Benevento') THEN 'Benevento|Campania'
               WHEN city IN ('Bergamo', 'Cenate Sotto', 'Treviglio') THEN 'Bergamo|Lombardia'
               WHEN city IN ('Biella') THEN 'Biella|Piemonte'
               WHEN city IN ('Castenaso', 'Crevalcore') THEN 'Bologna|Emilia-Romagna'
               WHEN city IN ('Bolzano', 'Laives') THEN 'Bolzano|Trentino-Alto Adige'
               WHEN city IN ('Malegno') THEN 'Brescia|Lombardia'
               WHEN city IN ('Brindisi', 'San Vito dei Normanni') THEN 'Brindisi|Puglia'
               WHEN city IN ('Cagliari') THEN 'Cagliari|Sardegna'
               WHEN city IN ('Capodrise', 'Casagiove', 'Sessa Aurunca') THEN 'Caserta|Campania'
               WHEN city IN ('Catania', 'Misterbianco', 'Paternò', 'San Gregorio di Catania', 'Santa Maria La Stella', 'Valverde') THEN 'Catania|Sicilia'
               WHEN city IN ('Catanzaro Lido', 'Lamezia Terme') THEN 'Catanzaro|Calabria'
               WHEN city IN ('Francavilla al Mare') THEN 'Chieti|Abruzzo'
               WHEN city IN ('Firenze', 'Florence') THEN 'Firenze|Toscana'
               WHEN city IN ('Foggia', 'Lucera', 'Rodi Garganico', 'San Severo') THEN 'Foggia|Puglia'
               WHEN city IN ('Forlì') THEN 'Forlì-Cesena|Emilia-Romagna'
               WHEN city IN ('Genova') THEN 'Genova|Liguria'
               WHEN city IN ('Sarzana') THEN 'La Spezia|Liguria'
               WHEN city IN ('Latina') THEN 'Latina|Lazio'
               WHEN city IN ('Lecce') THEN 'Lecce|Puglia'
               WHEN city IN ('Viganò') THEN 'Lecco|Lombardia'
               WHEN city IN ('Lodi') THEN 'Lodi|Lombardia'
               WHEN city IN ('Mantova') THEN 'Mantova|Lombardia'
               WHEN city IN ('Lipari') THEN 'Messina|Sicilia'
               WHEN city IN ('Buccinasco', 'Casorezzo', 'Corsico', 'Gessate', 'Legnano', 'Milan', 'Milano') THEN 'Milano|Lombardia'
               WHEN city IN ('Carpi', 'Fiorano Modenese') THEN 'Modena|Emilia-Romagna'
               WHEN city IN ('Desio', 'Monza', 'Muggiò') THEN 'Monza e Brianza|Lombardia'
               WHEN city IN ('Acerra', 'San Sebastiano Al Vesuvio') THEN 'Napoli|Campania'
               WHEN city IN ('Palermo', 'San Giuseppe Jato') THEN 'Palermo|Sicilia'
               WHEN city IN ('Vigevano') THEN 'Pavia|Lombardia'
               WHEN city IN ('Foligno', 'Giano Dell''Umbria') THEN 'Perugia|Umbria'
               WHEN city IN ('Pesaro') THEN 'Pesaro e Urbino|Marche'
               WHEN city IN ('Piacenza') THEN 'Piacenza|Emilia-Romagna'
               WHEN city IN ('Montecatini Terme') THEN 'Pistoia|Toscana'
               WHEN city IN ('Montemurlo') THEN 'Prato|Toscana'
               WHEN city IN ('Bagnolo in Piano') THEN 'Reggio Emilia|Emilia-Romagna'
               WHEN city IN ('Anzio', 'Guidonia Montecelio', 'Monterotondo', 'Roma', 'Rome') THEN 'Roma|Lazio'
               WHEN city IN ('Rovigo') THEN 'Rovigo|Veneto'
               WHEN city IN ('Salerno') THEN 'Salerno|Campania'
               WHEN city IN ('Manduria') THEN 'Taranto|Puglia'
               WHEN city IN ('Ivrea', 'Turin') THEN 'Torino|Piemonte'
               WHEN city IN ('Borgo Valsugana', 'Cles', 'Povo', 'Rovereto', 'Villazzano') THEN 'Trento|Trentino-Alto Adige'
               WHEN city IN ('Dosson di Casier', 'Vedelago') THEN 'Treviso|Veneto'
               WHEN city IN ('Trieste') THEN 'Trieste|Friuli-Venezia Giulia'
               WHEN city IN ('San Daniele del Friuli', 'Venzone') THEN 'Udine|Friuli-Venezia Giulia'
               WHEN city IN ('Case Nuove', 'Gallarate', 'Ispra', 'Varese') THEN 'Varese|Lombardia'
               WHEN city IN ('Cavarzere') THEN 'Venezia|Veneto'
               WHEN city IN ('Cerea', 'Illasi', 'Minerbe', 'Verona') THEN 'Verona|Veneto'
               WHEN city IN ('Campiglia dei Berici', 'Dueville', 'Monticello Conte Otto', 'Schio') THEN 'Vicenza|Veneto'
               WHEN city IN ('Nepi') THEN 'Viterbo|Lazio'
           END AS place
    FROM   (SELECT start_date,
                   TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(city_name, '(', 1), ',', 1)) AS city
            FROM   competitions
            WHERE  country_id = 'Italy'
                   AND cancelled_at IS NULL) c
) d
WHERE  place IS NOT NULL
GROUP  BY place
ORDER  BY `Competitions` DESC, `Province`
LIMIT  50