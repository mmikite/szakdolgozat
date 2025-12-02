import time
import pandas as pd
from db.connector import get_connection


def measure_runtime_metrics(sql: str, db_path) -> dict:
    conn = get_connection(db_path)
    if conn is None:
        return {"runtime_ms": None, "row_count": None, "executed_successfully": False}

    start = time.perf_counter()
    try:
        df = pd.read_sql_query(sql, conn)
        runtime_ms = round((time.perf_counter() - start) * 1000, 3)
        row_count = len(df)
        success = True
    except Exception as e:
        print(f"Lekérdezés hiba: {e}")
        df = pd.DataFrame()
        runtime_ms = None
        row_count = None
        success = False
    finally:
        conn.close()

    return {
        "metrics": {
            "runtime_ms": runtime_ms,
            "row_count": row_count,
            "executed_successfully": success
        },
        "result_df": df
    }
