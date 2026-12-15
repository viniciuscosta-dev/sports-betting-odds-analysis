"""Exporta as tabelas da base SQLite de futebol (Kaggle) para CSV.

Uso:
    python "sql reader.py" [caminho/para/database.sqlite]

Por padrão procura a base em data/database.sqlite e grava
data/football_data.csv e data/betfront.csv.
"""
import csv
import sqlite3
import sys
from pathlib import Path

DATA_DIR = Path(__file__).resolve().parent / "data"
DB_PATH = Path(sys.argv[1]) if len(sys.argv) > 1 else DATA_DIR / "database.sqlite"

if not DB_PATH.exists():
    sys.exit(f"Base SQLite não encontrada em {DB_PATH}. Veja o README para baixá-la.")

conn = sqlite3.connect(DB_PATH)
cursor = conn.cursor()

for table in ("football_data", "betfront"):
    cursor.execute(f"SELECT * FROM {table}")
    out_path = DATA_DIR / f"{table}.csv"
    with open(out_path, "w", newline="", encoding="UTF-8") as csv_file:
        csv_writer = csv.writer(csv_file)
        csv_writer.writerow([col[0] for col in cursor.description])
        csv_writer.writerows(cursor.fetchall())
    print(f"{table} -> {out_path}")

conn.close()
