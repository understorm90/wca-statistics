"""Rigenera i link del README dal contenuto dei file .sql. Uso: python update_readme.py"""
import re
import sys
from pathlib import Path
from urllib.parse import quote_plus, unquote_plus

repo = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent
readme = repo / "README.md"
text = readme.read_bytes().decode("utf-8")

BASE = "https://statistics.worldcubeassociation.org/database-query?sqlQuery="
link_re = re.compile(r"\[(?P<name>[^\]]+)\]\(" + re.escape(BASE) + r"(?P<q>[^)\s]*)\)")


def encode(sql):
    return quote_plus(sql.replace("\r\n", "\n").rstrip(), safe="*")


def repl(m):
    name = m.group("name")
    files = [f for f in repo.glob(f"*/{name}.sql") if f.parent.name != "local"]
    if len(files) != 1:
        print(f"!! {name}: trovati {len(files)} file, link lasciato invariato")
        return m.group(0)
    sql = files[0].read_bytes().decode("utf-8")
    new_q = encode(sql)
    same = unquote_plus(m.group("q")) == sql.replace("\r\n", "\n").rstrip()
    print(f"{'uguale  ' if same else 'CAMBIATO'} {name}  <- {files[0].relative_to(repo)}")
    return f"[{name}]({BASE}{new_q})"


new_text = link_re.sub(repl, text)

# Ogni file .sql deve avere un link nel README
linked = {m.group("name") for m in link_re.finditer(new_text)}
for f in sorted(repo.glob("*/*.sql")):
    if f.parent.name != "local" and f.stem not in linked:
        print("senza link nel README:", f.relative_to(repo))

if new_text != text:
    readme.write_bytes(new_text.encode("utf-8"))
    print("README aggiornato")
