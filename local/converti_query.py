"""Converte una query del sito statistics.worldcubeassociation.org (MySQL) per DuckDB e la esegue.

Uso:
  python converti_query.py query.sql             esegue la query e salva i risultati
  python converti_query.py --mostra query.sql    mostra solo la query convertita

I risultati (.csv) e la query convertita (.sql) finiscono nella cartella "risultati".
Le differenze fra le tabelle e le funzioni mancanti sono gestite da carica_wca.sql.
"""
import glob
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

QUI = Path(__file__).resolve().parent
DB = QUI / "wca.duckdb"
RISULTATI = QUI / "risultati"

# USE serve solo se la query viene incollata nell'interfaccia di DuckDB.
# Come sul sito, i confronti fra testi ignorano maiuscole e accenti.
INIZIO = "USE wca;\nSET default_collation = 'NOCASE.NOACCENT';\n"

TOKEN = re.compile(
    r"""(?P<stringa>'(?:[^'\\]|\\.|'')*'|"(?:[^"\\]|\\.|"")*")
      |(?P<nome>`[^`]*`)
      |(?P<commento>--[^\n]*|\#[^\n]*|/\*.*?\*/)
      |(?P<spazio>\s+)
      |(?P<parola>\w+)
      |(?P<altro>.)""",
    re.X | re.S,
)


# Parole dopo le quali una stringa e' un valore e non un alias (SELECT r3 '3x3')
PRIMA_DI_UN_VALORE = set(
    "SELECT DISTINCT ALL IN LIKE THEN ELSE WHEN CASE AND OR NOT XOR BETWEEN ESCAPE BY ON WHERE HAVING "
    "INTERVAL DATE TIME TIMESTAMP DIV MOD IS LIMIT BINARY".split()
)


def tokenizza(sql):
    return [(m.lastgroup, m.group()) for m in TOKEN.finditer(sql)]


def testo(tokens):
    return "".join(t for _, t in tokens)


def valore_stringa(token):
    """Contenuto di una stringa MySQL: '...' oppure "...", con gli escape \\' e \\\\."""
    q = token[0]
    s = token[1:-1].replace(q * 2, q)
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t", "%": "\\%", "_": "\\_"}.get(m.group(1), m.group(1)), s, flags=re.S)


def stringa(s):
    return "'" + s.replace("'", "''") + "'"


def alias(out):
    """Vero se una stringa scritta a questo punto e' il nome di una colonna."""
    for tipo, t in reversed(out):
        if tipo not in ("spazio", "commento"):
            return t == ")" or tipo in ("nome", "stringa") or (tipo == "parola" and t.upper() not in PRIMA_DI_UN_VALORE)
    return False


def precedente(out):
    """Ultima parola o simbolo gia' scritto, ignorando spazi e commenti."""
    for tipo, t in reversed(out):
        if tipo not in ("spazio", "commento"):
            return t.upper()
    return ""


def successivo(tokens, i):
    while i < len(tokens) and tokens[i][0] in ("spazio", "commento"):
        i += 1
    return i


def chiusura(tokens, i):
    """Indice della parentesi che chiude quella in posizione i."""
    livello = 0
    for j in range(i, len(tokens)):
        if tokens[j] == ("altro", "("):
            livello += 1
        elif tokens[j] == ("altro", ")"):
            livello -= 1
            if livello == 0:
                return j
    raise ValueError("parentesi non chiusa")


def group_concat(tokens):
    """GROUP_CONCAT([DISTINCT] expr [ORDER BY chiave [ASC|DESC]] [SEPARATOR 's'])."""
    separatore, ordine, livello, i_ordine, i_sep = "','", "", 0, None, None
    for i, (tipo, t) in enumerate(tokens):
        if tipo == "altro" and t in "()":
            livello += 1 if t == "(" else -1
        elif livello == 0 and tipo == "parola":
            if t.upper() == "ORDER":
                i_ordine = i
            elif t.upper() == "SEPARATOR":
                i_sep = i
    fine = len(tokens)
    if i_sep is not None:
        separatore = stringa(valore_stringa(tokens[successivo(tokens, i_sep + 1)][1]))
        fine = i_sep
    if i_ordine is not None:
        i_by = successivo(tokens, i_ordine + 1)
        ordine = testo(converti_tokens(tokens[i_by + 1:fine])).strip()
        fine = i_ordine
    inizio = successivo(tokens, 0)
    distinto = tokens[inizio][1].upper() == "DISTINCT"
    expr = testo(converti_tokens(tokens[inizio + 1 if distinto else inizio:fine])).strip()
    chiave, verso = re.match(r"(.*?)(?:\s+(ASC|DESC))?$", ordine, re.S | re.I).groups()
    if distinto and ordine and chiave != expr:
        # DuckDB non ordina un DISTINCT per un'altra colonna: si ordinano le coppie (chiave, valore)
        coppie = f"list(DISTINCT {{'k': {chiave}, 'v': {expr}}}) FILTER (WHERE {expr} IS NOT NULL)"
        return f"array_to_string([x.v FOR x IN list_sort({coppie}, '{(verso or 'ASC').upper()}')], {separatore})"
    return f"string_agg({'DISTINCT ' if distinto else ''}{expr}, {separatore}{' ORDER BY ' + ordine if ordine else ''})"


def converti_tokens(tokens):
    out, i = [], 0
    while i < len(tokens):
        tipo, t = tokens[i]
        if tipo == "nome":  # `nome` -> "nome"
            out.append((tipo, '"' + t[1:-1].replace('"', '""') + '"'))
        elif tipo == "commento" and t.startswith("#"):
            out.append((tipo, "--" + t[1:]))
        elif tipo == "stringa":
            s = valore_stringa(t)
            if precedente(out) == "SIMILAR TO":
                # REGEXP cerca in qualsiasi punto e ignora le maiuscole, SIMILAR TO vuole tutta la stringa
                out.append((tipo, stringa(f"(?is).*(?:{s}).*")))
            elif alias(out):
                out.append((tipo, '"' + s.replace('"', '""') + '"'))
            else:
                out.append((tipo, stringa(s)))
        elif tipo == "parola" and t.upper() in ("REGEXP", "RLIKE"):
            out.append((tipo, "SIMILAR TO"))
        elif tipo == "parola" and t.upper() == "GROUP_CONCAT":
            apre = successivo(tokens, i + 1)
            chiude = chiusura(tokens, apre)
            out.append((tipo, group_concat(tokens[apre + 1:chiude])))
            i = chiude
        else:
            out.append((tipo, t))
        i += 1
    return out


def converti(sql):
    sql = sql.replace("\r\n", "\n").strip().rstrip(";").rstrip()
    return testo(converti_tokens(tokenizza(sql)))


def trova_duckdb():
    exe = shutil.which("duckdb")
    if exe:
        return exe
    trovati = glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Microsoft\WinGet\Packages\DuckDB.cli*\duckdb.exe"))
    if not trovati:
        sys.exit("DuckDB non trovato. Installalo con: winget install DuckDB.cli")
    return trovati[0]


def esegui(file_sql):
    if not DB.exists():
        sys.exit(f"Manca {DB.name}: trascina la cartella dell'export TSV su carica_wca.cmd")
    RISULTATI.mkdir(exist_ok=True)
    convertita = RISULTATI / file_sql.name
    if convertita.resolve() == file_sql.resolve():
        sys.exit("Questa e' gia' una query convertita: usa quella originale.")
    convertita.write_text(INIZIO + converti(file_sql.read_text(encoding="utf-8-sig")) + ";\n", encoding="utf-8")
    base = [trova_duckdb(), "-no-agent", "-readonly"]
    csv = subprocess.run(base + ["-csv", str(DB), "-f", str(convertita)], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if csv.returncode or csv.stderr:
        errore = csv.stderr.decode("utf-8", "replace")
        if "already open" in errore or "Cannot open file" in errore:
            errore = "Il database e' aperto altrove: chiudi la finestra di apri_wca.cmd e riprova."
        sys.exit(errore)
    # BOM: senza, Excel sbaglia le lettere accentate
    (RISULTATI / (file_sql.stem + ".csv")).write_bytes(b"\xef\xbb\xbf" + csv.stdout)
    subprocess.run(base + ["-box", str(DB), "-f", str(convertita)])
    print(f"\nSalvato in: {RISULTATI / (file_sql.stem + '.csv')}")


if __name__ == "__main__":
    argomenti = [a for a in sys.argv[1:] if a != "--mostra"]
    if len(argomenti) != 1:
        sys.exit(__doc__)
    sorgente = Path(argomenti[0])
    if "--mostra" in sys.argv:
        sys.stdout.buffer.write((converti(sorgente.read_text(encoding="utf-8-sig")) + "\n").encode("utf-8"))
    else:
        esegui(sorgente)
