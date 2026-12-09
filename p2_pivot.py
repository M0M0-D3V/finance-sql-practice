import os

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine

load_dotenv()

engine = create_engine(f"mysql+pymysql://{os.getenv('DB_USER')}:{os.getenv('DB_PASSWORD')}@localhost/finance_practice")

df = pd.read_sql("SELECT * FROM gl_entries", engine)
print(df.head())
print(df.columns.tolist())

split = pd.pivot_table(
  df,
  index=['dept', 'month'],
  columns='category',
  values='amount',
  aggfunc='sum',
  fill_value=0,
)

print(split.head())