import os
import time
from pathlib import Path

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

DATA_DIR = Path("capstone-olist/data")

# (table name in PostgreSQL, CSV file): parents first, children after
TABLES = [
    ("customers", "olist_customers_dataset.csv"),
    ("sellers", "olist_sellers_dataset.csv"),
    ("product_category_name_translation", "product_category_name_translation.csv"),
    ("products", "olist_products_dataset.csv"),
    ("orders", "olist_orders_dataset.csv"),
    ("order_items", "olist_order_items_dataset.csv"),
    ("order_payments", "olist_order_payments_dataset.csv"),
    ("order_reviews", "olist_order_reviews_dataset.csv"),
    ("geolocation", "olist_geolocation_dataset.csv"),
]

load_dotenv()
url = os.getenv("DATABASE_URL")
assert url is not None, "DATABASE_URL is not set, check your .env file"
engine = create_engine(url.replace("postgresql://", "postgresql+psycopg2://", 1))

for table, file_name in TABLES:
    start = time.time()
    df = pd.read_csv(DATA_DIR / file_name)
    df.to_sql(table, engine, if_exists="append", index=False, method="multi", chunksize=5000)
    print(f"{table:<34} {len(df):>9,} rows  {time.time() - start:6.1f} s")

# Control check: count rows inside the database itself
with engine.connect() as conn:
    n_orders = conn.execute(text("SELECT COUNT(*) FROM orders")).scalar()
assert n_orders == 99441, f"expected 99441 orders, got {n_orders}"
print("Check passed: 99,441 orders in PostgreSQL")