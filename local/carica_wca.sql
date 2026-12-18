-- Carica l'export TSV della WCA in DuckDB con lo stesso schema del sito
-- statistics.worldcubeassociation.org, per provare in locale le stesse query.
-- Si lancia con carica_wca.cmd (trascinaci sopra la cartella con i file .tsv).
CREATE TEMP MACRO wca(t) AS TABLE
  SELECT * FROM read_csv('WCA_export_' || t || '.tsv', delim='\t', quote='', header=true, sample_size=-1, nullstr='NULL');

CREATE OR REPLACE TABLE championships   AS FROM wca('championships');
CREATE OR REPLACE TABLE continents      AS FROM wca('continents');
CREATE OR REPLACE TABLE countries       AS FROM wca('countries');
CREATE OR REPLACE TABLE eligible_country_iso2s_for_championship AS FROM wca('eligible_country_iso2s_for_championship');
CREATE OR REPLACE TABLE events          AS FROM wca('events');
CREATE OR REPLACE TABLE formats         AS FROM wca('formats');
CREATE OR REPLACE TABLE persons         AS FROM wca('persons');
CREATE OR REPLACE TABLE result_attempts AS FROM wca('result_attempts');
CREATE OR REPLACE TABLE round_types     AS FROM wca('round_types');
CREATE OR REPLACE TABLE scrambles       AS FROM wca('scrambles');

-- Nell'export la colonna si chiama person_country_id, sul sito country_id
CREATE OR REPLACE TABLE results AS
  SELECT * RENAME (person_country_id AS country_id) FROM wca('results');

-- Sul sito le date sono start_date / end_date / cancelled_at.
-- La data di annullamento non e' nell'export: si usa la data della gara.
CREATE OR REPLACE TABLE competitions AS
  SELECT * EXCLUDE (cancelled, year, month, day, end_year, end_month, end_day)
           RENAME (latitude_microdegrees AS latitude, longitude_microdegrees AS longitude),
         make_date(year::INT, month::INT, day::INT) AS start_date,
         make_date(end_year::INT, end_month::INT, end_day::INT) AS end_date,
         CASE WHEN cancelled = 1 THEN make_date(year::INT, month::INT, day::INT)::TIMESTAMP END AS cancelled_at
  FROM wca('competitions');

-- Sul sito ranks_single e ranks_average sono vuote: lo sono anche qui, cosi' l'errore si vede subito.
-- I ranking ufficiali dell'export restano in official_ranks_*, utili per i controlli (solo in locale).
CREATE OR REPLACE TABLE official_ranks_single  AS FROM wca('ranks_single');
CREATE OR REPLACE TABLE official_ranks_average AS FROM wca('ranks_average');
CREATE OR REPLACE TABLE ranks_single  AS FROM official_ranks_single  LIMIT 0;
CREATE OR REPLACE TABLE ranks_average AS FROM official_ranks_average LIMIT 0;

-- Funzioni di MySQL che in DuckDB mancano
CREATE OR REPLACE MACRO curdate() AS current_date;
CREATE OR REPLACE MACRO substring_index(s, d, n) AS
  CASE WHEN n > 0 THEN array_to_string(string_split(s, d)[1:n], d)
       WHEN n < 0 THEN array_to_string(string_split(s, d)[greatest(len(string_split(s, d)) + n + 1, 1):], d)
       ELSE '' END;

-- Funzioni di aiuto del sito
CREATE OR REPLACE MACRO wca_statistics_person_link_format(person_id, person_name) AS
  '<a href="https://www.worldcubeassociation.org/persons/' || person_id || '">' || coalesce(person_name, person_id) || '</a>';
CREATE OR REPLACE MACRO wca_statistics_competition_link_format(competition_id, competition_name) AS
  '<a href="https://www.worldcubeassociation.org/competitions/' || competition_id || '">' || competition_name || '</a>';
CREATE OR REPLACE MACRO wca_statistics_time_format(t, event_id, result_type) AS
  CASE WHEN t = 0 THEN '-'
       WHEN t = -1 THEN 'DNF'
       WHEN t = -2 THEN 'DNS'
       WHEN event_id = '333fm' AND result_type = 'average' THEN printf('%.2f', t / 100)
       WHEN event_id = '333fm' THEN t::VARCHAR
       WHEN event_id = '333mbf' THEN
         (99 - t // 10000000 + t % 100)::VARCHAR || '/' || (99 - t // 10000000 + 2 * (t % 100))::VARCHAR || ' ('
         || CASE WHEN (t // 100) % 100000 >= 3600 THEN ((t // 100) % 100000 // 3600)::VARCHAR || ':' ELSE '' END
         || printf('%02d:%02d', ((t // 100) % 100000 // 60 % 60)::INT, ((t // 100) % 100000 % 60)::INT) || ')'
       WHEN t >= 360000 THEN printf('%d:%02d:%02d.%02d', (t // 360000)::INT, (t // 6000 % 60)::INT, (t // 100 % 60)::INT, (t % 100)::INT)
       WHEN t >= 6000 THEN printf('%d:%02d.%02d', (t // 6000)::INT, (t // 100 % 60)::INT, (t % 100)::INT)
       ELSE printf('%d.%02d', (t // 100)::INT, (t % 100)::INT) END;

SELECT table_name AS tabella, estimated_size AS righe FROM duckdb_tables() ORDER BY table_name;
