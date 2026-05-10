import sqlite3
import os

db_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'competition.db')
sql_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'database_sqlite.sql')

if os.path.exists(db_path):
    os.remove(db_path)

conn = sqlite3.connect(db_path)
cursor = conn.cursor()

with open(sql_path, 'r', encoding='utf-8') as f:
    sql = f.read()

cursor.executescript(sql)
conn.commit()

tables = [t[0] for t in cursor.execute(
    "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
).fetchall()]

print('SQLite database created successfully')
print('Database path:', db_path)
print('Tables:', tables)

for table in tables:
    cols = cursor.execute(f"PRAGMA table_info({table})").fetchall()
    print(f"\n--- {table} ---")
    for col in cols:
        print(f"  {col[1]:20s} {col[2]:15s} NOT_NULL={bool(col[3])}")

conn.close()
