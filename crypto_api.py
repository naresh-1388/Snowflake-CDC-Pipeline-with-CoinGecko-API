import os
import requests
import json
from dotenv import load_dotenv
import snowflake.connector

load_dotenv()

# API Call
url = "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd"

response = requests.get(url)

data = response.json()

# Snowflake Connection
conn = snowflake.connector.connect(
    user=os.getenv("SNOWFLAKE_USER"),
    password=os.getenv("SNOWFLAKE_PASSWORD"),
    account=os.getenv("SNOWFLAKE_ACCOUNT"),
    warehouse=os.getenv("SNOWFLAKE_WAREHOUSE"),
    database=os.getenv("SNOWFLAKE_DATABASE"),
    schema=os.getenv("SNOWFLAKE_SCHEMA"),
    role=os.getenv("SNOWFLAKE_ROLE")
)

cur = conn.cursor()

cur.execute(
"""
INSERT INTO RAW_CRYPTO(RAW_DATA)
SELECT PARSE_JSON(%s)
""",
(json.dumps(data),)
)

conn.commit()

print("Data Loaded Successfully")

cur.close()
conn.close()