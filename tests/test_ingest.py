import pandas as pd

from src.ingest import DATA_DIR, PROJECT_ROOT, TABLES, YEARS, run_ingest

INVENTORY = PROJECT_ROOT / "docs" / "audit_outputs" / "source_inventory.csv"

# Totals from the phase 0 audit, checked against the database after loading.
EXPECTED_TOTALS = {
    "collisions": 70652,
    "casualties": 109562,
    "vehicles": 131116,
}


def test_source_keys_are_unique():
    # Why: the loader uses ON CONFLICT on the primary key, so duplicate keys in
    # a source file would be silently merged into one row and the row count
    # would drop without any error. This checks the source files themselves.
    # How: open each yearly CSV, take the key columns for that table
    # (source_year, a_ref, and c_id or v_id), and assert no key repeats.
    for table_name, config in TABLES.items():
        key_columns = list(config["key"])
        for year in YEARS:
            path = DATA_DIR / str(year) / f"{table_name}.csv"
            df = pd.read_csv(path, dtype=str, keep_default_na=False, encoding="utf-8-sig")
            df.columns = [column.lower() for column in df.columns]
            source_keys = [column for column in key_columns if column != "source_year"]
            assert not df.duplicated(subset=source_keys).any(), (
                f"duplicate keys in {year} {table_name}"
            )


def test_row_counts_match_audit(db):
    # Why: the audit counted every source file independently before any code
    # loaded it into Postgres. Those counts are the ground truth for "no rows
    # lost or invented", both in total and year by year.
    # How: compare count(*) per table with the audit totals, then compare
    # count(*) per year and table with the rows column in source_inventory.csv.
    cur = db.cursor()
    for table_name, expected in EXPECTED_TOTALS.items():
        cur.execute(f"SELECT count(*) FROM raw.{table_name}")
        assert cur.fetchone()[0] == expected, f"total count wrong for {table_name}"

    inventory = pd.read_csv(INVENTORY)
    inventory = inventory[inventory["table"].isin(TABLES)].copy()
    inventory["rows"] = inventory["rows"].astype(int)

    for _, row in inventory.iterrows():
        cur.execute(
            f"SELECT count(*) FROM raw.{row['table']} WHERE source_year = %s",
            (int(row["year"]),),
        )
        assert cur.fetchone()[0] == row["rows"], (
            f"count wrong for {row['year']} {row['table']}"
        )


def test_reingest_is_idempotent(db):
    # Why: the ingestion is meant to be safe to run again. A second run must
    # not add duplicate rows or change any stored values.
    # How: record each table's row count and a hash of all its data columns
    # (everything except loaded_at, which is set to now() on every upsert),
    # run the whole ingest a second time, and check counts and hashes match.
    def snapshot():
        cur = db.cursor()
        state = {}
        for table_name, config in TABLES.items():
            columns = sorted(config["expected_columns"])
            keys = ", ".join(config["key"])
            cur.execute(f"SELECT count(*) FROM raw.{table_name}")
            count = cur.fetchone()[0]
            column_sql = ", ".join(f"t.{column}" for column in columns)
            cur.execute(
                f"""
                SELECT md5(string_agg(row({column_sql})::text, '' ORDER BY {keys}))
                FROM raw.{table_name} AS t
                """
            )
            state[table_name] = (count, cur.fetchone()[0])
        db.commit()
        return state

    before = snapshot()
    run_ingest(db)
    after = snapshot()
    assert after == before


def test_district_column_loaded_for_both_schemas(db):
    # Why: the collisions file changed schema in 2015. 2013-2014 have a_dcu,
    # 2015-2025 have a_district. If the loader put values in the wrong column
    # or dropped them, row counts would still pass, so this checks the values.
    # How: for each year, count non-null a_dcu and a_district rows in
    # raw.collisions and assert only the column that exists in that year's
    # source file is filled.
    cur = db.cursor()
    for year in YEARS:
        cur.execute(
            """
            SELECT count(*) FILTER (WHERE a_dcu IS NOT NULL),
                   count(*) FILTER (WHERE a_district IS NOT NULL)
            FROM raw.collisions
            WHERE source_year = %s
            """,
            (year,),
        )
        dcu_rows, district_rows = cur.fetchone()
        if year <= 2014:
            assert dcu_rows > 0 and district_rows == 0, f"district columns wrong for {year}"
        else:
            assert district_rows > 0 and dcu_rows == 0, f"district columns wrong for {year}"
