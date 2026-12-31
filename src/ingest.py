import hashlib
import os
from pathlib import Path

import pandas as pd
import psycopg
from dotenv import load_dotenv

PROJECT_ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = PROJECT_ROOT / "data" / "source" / "psni_collisions"
YEARS = range(2013, 2026)

METADATA_COLUMNS = {"source_year", "source_file", "source_sha256"}

TABLES = {
    "collisions": {
        "key": ("source_year", "a_ref"),
        "expected_columns": METADATA_COLUMNS | {
            "a_year", "a_ref", "a_type", "a_veh", "a_cas",
            "a_wkday", "a_day", "a_month", "a_hour", "a_min",
            "a_gd1", "a_gd2", "a_ctype", "a_speed", "a_jdet", "a_jcont",
            "a_pedhum", "a_pedphys", "a_light", "a_weat", "a_roadsc",
            "a_speccs", "a_chaz", "a_scene", "a_dcu", "a_district",
        },
        "collision_schema_fix": True,
    },
    "casualties": {
        "key": ("source_year", "a_ref", "c_id"),
        "expected_columns": METADATA_COLUMNS | {
            "a_year", "a_ref", "v_id", "c_id", "c_class", "c_sex",
            "c_agegroup", "c_sever", "c_loc", "c_move", "c_school",
            "c_pcv", "c_pedinj", "c_vtype",
        },
        "collision_schema_fix": False,
    },
    "vehicles": {
        "key": ("source_year", "a_ref", "v_id"),
        "expected_columns": METADATA_COLUMNS | {
            "a_year", "a_ref", "v_id", "v_type", "v_tow", "v_man",
            "v_loc", "v_junc", "v_skid", "v_hit", "v_leave",
            "v_hitoff", "v_impact", "v_sex", "v_agegroup", "v_hitr",
            "v_forreg",
        },
        "collision_schema_fix": False,
    },
}


def connect() -> psycopg.Connection:
    """Open a connection to the local Docker Postgres using .env credentials."""
    load_dotenv(PROJECT_ROOT / ".env")
    return psycopg.connect(
        host="127.0.0.1",
        port=15432,
        dbname=os.environ["POSTGRES_DB"],
        user=os.environ["POSTGRES_USER"],
        password=os.environ["POSTGRES_PASSWORD"],
    )


def build_insert_sql(table_name: str, config: dict) -> tuple[str, list[str]]:
    """Build an idempotent upsert statement for one raw table."""
    key_columns = config["key"]
    columns = sorted(config["expected_columns"])
    placeholders = ", ".join(["%s"] * len(columns))

    update_columns = [column for column in columns if column not in key_columns]
    update_clause = ",\n    ".join(
        f"{column} = EXCLUDED.{column}" for column in update_columns
    )
    key_clause = ", ".join(key_columns)

    sql = f"""
INSERT INTO raw.{table_name} ({", ".join(columns)})
VALUES ({placeholders})
ON CONFLICT ({key_clause})
DO UPDATE SET
    {update_clause},
    loaded_at = now()
"""
    return sql, columns


def read_source_csv(year: int, table_name: str, config: dict) -> tuple[pd.DataFrame, Path]:
    """Read one annual CSV as text and add provenance columns."""
    csv_path = DATA_DIR / str(year) / f"{table_name}.csv"
    df = pd.read_csv(
        csv_path,
        dtype=str,
        keep_default_na=False,
        encoding="utf-8-sig",
    )

    # Postgres folds unquoted names to lowercase.
    df.columns = [column.lower() for column in df.columns]

    if config["collision_schema_fix"]:
        # 2013-2014 have a_dcu; 2015-2025 have a_district
        for column in ("a_dcu", "a_district"):
            if column not in df.columns:
                df[column] = None

    df["source_year"] = year
    df["source_file"] = csv_path.relative_to(PROJECT_ROOT).as_posix()
    df["source_sha256"] = hashlib.sha256(csv_path.read_bytes()).hexdigest()
    return df, csv_path


def log_run_start(conn: psycopg.Connection, target_table: str, year: int,
                  source_file: str, source_sha256: str) -> int:
    with conn.cursor() as cur:
        cur.execute(
            """
            INSERT INTO raw.ingest_runs
                (current_status, target_table, source_year, source_file, source_sha256)
            VALUES ('running', %s, %s, %s, %s)
            RETURNING run_id
            """,
            (target_table, year, source_file, source_sha256),
        )
        return cur.fetchone()[0]


def log_run_finish(conn: psycopg.Connection, run_id: int, status: str,
                   rows_read: int | None = None, rows_loaded: int | None = None,
                   error_message: str | None = None) -> None:
    with conn.cursor() as cur:
        cur.execute(
            """
            UPDATE raw.ingest_runs
            SET finished_at = now(), current_status = %s,
                rows_read = %s, rows_loaded = %s, error_message = %s
            WHERE run_id = %s
            """,
            (status, rows_read, rows_loaded, error_message, run_id),
        )


def load_table(conn: psycopg.Connection, year: int, table_name: str, config: dict) -> int:
    """Load one year of one table and return the number of CSV rows read."""
    df, _ = read_source_csv(year, table_name, config)

    expected = config["expected_columns"]
    missing = expected - set(df.columns)
    extra = set(df.columns) - expected
    if missing or extra:
        raise ValueError(
            f"{year} {table_name}: unexpected columns. "
            f"Missing: {missing}; extra: {extra}"
        )

    source_file = df["source_file"].iloc[0]
    source_sha256 = df["source_sha256"].iloc[0]
    run_id = log_run_start(conn, table_name, year, source_file, source_sha256)

    sql, columns = build_insert_sql(table_name, config)
    rows = list(df[columns].itertuples(index=False, name=None))

    try:
        with conn.cursor() as cur:
            cur.executemany(sql, rows)
        log_run_finish(conn, run_id, "completed", len(rows), len(rows))
        conn.commit()
    except Exception as exc:
        # Undo any partial load of this file, then record the failure.
        conn.rollback()
        log_run_finish(conn, run_id, "failed", error_message=str(exc))
        conn.commit()
        raise
    return len(rows)


def run_ingest(conn: psycopg.Connection) -> dict[str, int]:
    """Load all years of all tables. Safe to re-run: rows are upserted on the primary key."""
    totals = {}
    for table_name, config in TABLES.items():
        table_rows = 0
        for year in YEARS:
            table_rows += load_table(conn, year, table_name, config)
        totals[table_name] = table_rows
        print(f"{table_name}: processed {table_rows} CSV rows")
    return totals


def main() -> None:
    with connect() as conn:
        run_ingest(conn)
        with conn.cursor() as cur:
            for table_name in TABLES:
                cur.execute(f"SELECT count(*) FROM raw.{table_name}")
                print(f"raw.{table_name}: {cur.fetchone()[0]} rows")


if __name__ == "__main__":
    main()
