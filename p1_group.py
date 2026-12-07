import os

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine

load_dotenv()

engine = create_engine(f"mysql+pymysql://{os.getenv('DB_USER')}:{os.getenv('DB_PASSWORD')}@localhost/finance_practice")

df = pd.read_sql("SELECT * FROM gl_entries", engine)
# print(df.shape)
# print(df.columns.tolist())
# print(df.head())

monthly = (
  df.groupby(["dept", "month"])["amount"]
    .sum()
    .reset_index()
    .sort_values(["dept", "month"])
)
# print(monthly)
# print(len(monthly))

g = monthly.groupby("dept")["amount"]

monthly["prev_month"] = g.shift(1)         # LAG
monthly["mom_change"] = monthly["amount"] - monthly["prev_month"]
monthly["running_total"] = g.cumsum()       # SUM() OVER (... ORDER BY month)
print(monthly)