from pathlib import Path
import pandas as pd

DATA_DIR = Path("capstone-olist/data")

def check_key(file_name, columns):
    """Print whether the given columns uniquely identify every row."""
    df = pd.read_csv(DATA_DIR / file_name)
    n_unique = len(df.drop_duplicates(subset=columns)) #убирает строки, у которых совпадают значения в этих столбцах; len(...) считает, сколько осталось. Если осталось столько же строк, сколько было, повторов нет, ключ уникален.
    status = "UNIQUE" if n_unique == len(df) else "NOT unique"
    print(f"{file_name:<38} {str(columns):<36} {n_unique:>7,} of {len(df):>7,} {status}")
    
check_key("olist_customers_dataset.csv", ["customer_id"])
check_key("olist_customers_dataset.csv", ["customer_unique_id"])
check_key("olist_orders_dataset.csv", ["order_id"])
check_key("olist_order_items_dataset.csv", ["order_id", "order_item_id"])
check_key("olist_order_payments_dataset.csv", ["order_id", "payment_sequential"])
check_key("olist_order_reviews_dataset.csv", ["review_id"])
check_key("olist_order_reviews_dataset.csv", ["review_id", "order_id"])
check_key("olist_products_dataset.csv", ["product_id"])
check_key("olist_sellers_dataset.csv", ["seller_id"])
check_key("product_category_name_translation.csv", ["product_category_name"])