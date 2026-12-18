# Contesto del progetto

Promemoria per chi riprende in mano il progetto, persona o Claude. Claude Code lo legge da solo quando si apre questa cartella. Rispondere in italiano.

## Obiettivo

Raccolta di statistiche sulle gare WCA (cubo di Rubik), soprattutto italiane. Nel `README.md` ogni query è un link cliccabile che la apre su https://statistics.worldcubeassociation.org/database-query (serve il login WCA, che fa l'utente).

## Struttura

- `Competitors/`, `Countries/`, `Other/`: le query `.sql`, scritte per il sito (MySQL 8). Sono l'unica versione: non crearne una seconda per DuckDB.
- `update_readme.py`: rigenera i link del README dai file `.sql`.
- `local/`: prova delle query in locale con DuckDB.
  - `carica_wca.cmd`: ci si trascina la cartella dell'export TSV; crea `wca.duckdb` usando `carica_wca.sql`.
  - `esegui_query.cmd`: ci si trascina un `.sql`; usa `converti_query.py`, che lo converte e lo esegue.
  - `apri_wca.cmd`: interfaccia web di DuckDB su http://localhost:4213.
  - `wca.duckdb` e `risultati/` sono esclusi da git.

## Aggiungere o modificare una query

1. Scrivere il file `.sql` nella cartella giusta, con nome in inglese: `nome_query(italy).sql`.
2. Provarla: `python local/converti_query.py "Competitors/nome_query(italy).sql"`. Con `--mostra` stampa solo la conversione.
3. Se è nuova, aggiungere la riga nel README copiandone una esistente e cambiando il nome fra parentesi quadre, che deve coincidere con il nome del file.
4. Lanciare `python update_readme.py`.
5. Provare il link sul sito: solo lì si vedono i timeout e gli errori di MySQL.

## Convenzioni

- Colonne con nomi chiari in inglese fra apici inversi, per esempio `` `WCA ID` ``, `` `Gold medals` ``.
- `LIMIT 50`, e a pari merito ordine alfabetico per nome.
- Niente colonna con la posizione: la aggiunge il sito.
- Messaggi di commit in inglese, con l'iniziale minuscola. Si lavora direttamente su `main`, senza creare branch. Commit e push solo su richiesta.

## Cose da sapere sul database del sito

- Usa l'esportazione "developer" della WCA. Tabelle e colonne sono in snake_case (`results`, `person_id`); i vecchi nomi CamelCase non funzionano più.
- `ranks_single`, `ranks_average` e le tabelle `concise_*` sono **vuote**: i ranking vanno calcolati da `results` con `RANK()`.
- Le query si fermano dopo **2 minuti**. I ranking mondiali su molti eventi vanno in timeout, perciò le `sum_of_*` usano il ranking italiano.
- Il ranking italiano ufficiale conta la nazionalità al momento della gara: `results.country_id = 'Italy'`, non `persons.country_id`.
- `persons.wca_id` è il codice WCA (`persons.id` è un'altra cosa). Serve `sub_id = 1` per avere solo i dati attuali di chi ha cambiato nome o nazionalità.
- I paesi `XA`, `XE`, `XW` ecc. sono gare in più nazioni: si escludono con `NOT REGEXP '^X[A-Z]$'`.
- Il sito inserisce la query in `select * from (...) alias`: due colonne con lo stesso nome danno errore.
- Evitare `:parola` nelle query, commenti compresi: il sito lo interpreta come un parametro da compilare.
- Schema completo: `db/schema.rb` nel repository GitHub `thewca/worldcubeassociation.org`. Codice del sito: `thewca/statistics`.

## Regioni e province

Non esistono nel database: si ricavano dalla città con elenchi scritti a mano. `cities_without_region(italy)` mostra le città che mancano; il risultato vuoto è quello giusto. Una città nuova va aggiunta in **tre** file: `most_regions(italy)`, `most_competitions_by_province(italy)` e `cities_without_region(italy)`. Poi si lancia `update_readme.py`.

## Database locale

- `carica_wca.sql` adatta l'export allo schema del sito: rinomina le colonne, crea `start_date` e `cancelled_at`, lascia vuoti i ranking e aggiunge le funzioni MySQL mancanti.
- I ranking ufficiali restano in `official_ranks_single` e `official_ranks_average`: servono per i controlli, sul sito non esistono.
- Windows fa aprire `wca.duckdb` a un solo programma per volta: chiudere la finestra di `apri_wca.cmd` prima di lanciare altro.
- Se una query funziona sul sito ma non in locale, va corretto `converti_query.py` (sintassi) o `carica_wca.sql` (funzioni e tabelle), non la query.
- Serve Python 3.8 o successivo, senza pacchetti aggiuntivi. DuckDB è installato con winget e può non essere nel PATH.

## Stato al 18/12/2026

Tutte le 11 query funzionano, sia in locale sia sul sito. Nessun lavoro in sospeso.
