import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv() #read .env into environment variables
url = os.getenv("DATABASE_URL")
assert url is not None, "DATABASE_URL is not set, check your .env file"

url = url.replace("postgresql://", "postgresql+psycopg2://", 1)
engine = create_engine(url)

with engine.connect() as conn:
    version = conn.execute(text("SELECT version();")).scalar()
    db_name = conn.execute(text("SELECT current_database();")).scalar()
    
print("Connected to:", db_name)
print(version[:40])