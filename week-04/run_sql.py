import sqlite3
import sys

import pandas as pd

pd.set_option("display.width", 200)
pd.set_option("display.max_columns", 20)

sql_file = sys.argv[1]
with open(sql_file, encoding="utf-8") as f:
    text = f.read()

conn = sqlite3.connect("data/retail.db")
for query in text.split(";"):
    code_lines = [line for line in query.splitlines() if not line.strip().startswith("--")]
    if "".join(code_lines).strip() == "":
        continue
    print(query.strip().splitlines()[0])
    print(pd.read_sql(query, conn).head(10))
    print()
conn.close()