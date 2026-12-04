import sqlite3
from pathlib import Path

raiz = Path(r"C:\Projetos\gestao-ativos-ti")
db_path = raiz / "ativos_ti.db"
schema_path = raiz / "sql" / "schema.sql"

with sqlite3.connect(db_path) as conn:
    conn.executescript(schema_path.read_text(encoding="utf-8"))

print("ativos_ti.db gerado com sucesso!")