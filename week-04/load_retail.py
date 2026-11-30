import sqlite3

import pandas as pd

df = pd.read_excel("data/Online Retail.xlsx", dtype={"InvoiceNo": str, "StockCode": str})
df["InvoiceDate"] = df["InvoiceDate"].dt.strftime("%Y-%m-%d %H:%M:%S")
df["CustomerID"] = df["CustomerID"].astype("Int64")
print(df.shape)
print(df.head(3))

conn = sqlite3.connect("data/retail.db")
df.to_sql("retail", conn, if_exists="replace", index=False)
conn.close()
print("Готово: таблица retail в data/retail.db")