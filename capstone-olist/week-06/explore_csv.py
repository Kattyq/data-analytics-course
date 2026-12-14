from pathlib import Path
import pandas as pd

DATA_DIR = Path("capstone-olist/data") #folder with the 9 CSV files

for path in sorted(DATA_DIR.glob("*.csv")): # every CSV file, in alphabetical order
    df = pd.read_csv(path)
    print(f"=== {path.name}: {len(df):,} rows, {df.shape[1]} columns")
    print (" ", list(df.columns))