"""Check Oracle connectivity and list project tables/columns.
Run from the project folder: python test_connection.py
"""
import sys
import tomllib
from pathlib import Path
import oracledb

try:
    secrets_path = Path(__file__).parent / ".streamlit" / "secrets.toml"
    if not secrets_path.exists():
        raise FileNotFoundError("Missing .streamlit/secrets.toml. Copy secrets.toml.example and fill in your local credentials.")
    with secrets_path.open("rb") as file:
        cfg = tomllib.load(file)["oracle"]
    with oracledb.connect(
        user=cfg["user"], password=cfg["password"], host=cfg["host"],
        port=int(cfg["port"]), service_name=cfg["service_name"],
    ) as connection:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
                FROM USER_TAB_COLUMNS
                WHERE TABLE_NAME IN (
                    'FLATOWNER', 'MAINTENANCEBILL', 'PAYMENT', 'COMPLAINT',
                    'VENDOR', 'WORKORDER', 'NOTICE'
                )
                ORDER BY TABLE_NAME, COLUMN_ID
            """)
            rows = cursor.fetchall()
    if not rows:
        print("Connected successfully, but no project table columns were found in this schema.")
        print("Check that SQL Developer and this script use the same user and service.")
        sys.exit(2)
    seen = set()
    for table, column, data_type in rows:
        seen.add(table)
        print(f"{table:18} {column:20} {data_type}")
    expected = {'FLATOWNER','MAINTENANCEBILL','PAYMENT','COMPLAINT','VENDOR','WORKORDER','NOTICE'}
    print("\nMissing project tables:", ", ".join(sorted(expected-seen)) or "none")
except Exception as exc:
    print(f"Oracle connection/schema check failed: {exc}")
    sys.exit(1)
