import os
import psycopg
from dotenv import load_dotenv

load_dotenv()

with psycopg.connect(
    host="127.0.0.1",
    port=15432,
    dbname=os.environ["POSTGRES_DB"],
    user=os.environ["POSTGRES_USER"],
    password=os.environ["POSTGRES_PASSWORD"],
) as conn:
    with conn.cursor() as cur:
        cur.execute("SELECT current_database(), current_user, count(*) FROM raw.collisions")
        print(cur.fetchone())