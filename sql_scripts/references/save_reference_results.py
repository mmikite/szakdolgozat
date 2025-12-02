import os
import glob
import pandas as pd
import sqlite3

# --- Az adatbázis kapcsolat --- 
def get_connection(db_path="db/Chinook_Sqlite.sqlite"):
    """
    Létrehozza az SQLite adatbázis kapcsolatot.
    Ha a fájl nem létezik, automatikusan létrejön.
    """
    try:
        conn = sqlite3.connect(db_path)
        conn.row_factory = sqlite3.Row  # szebb oszlopnevekhez
        return conn
    except Exception as e:
        print(f"❌ Adatbázis-kapcsolat hiba: {e}")
        return None

# --- CONFIG ---
OUTPUT_DIR = "./References/reference_results/"
os.makedirs(OUTPUT_DIR, exist_ok=True)

# --- MAIN LOGIC ---
def save_reference_queries_from_files():
    current_dir = os.path.dirname(os.path.abspath(__file__))
    sql_files = glob.glob(os.path.join(current_dir, "*.sql"))

    if not sql_files:
        print("❌ Nincs .sql fájl a mappában!")
        return

    conn = get_connection()
    if not conn:
        return

    for sql_file in sql_files:
        name = os.path.splitext(os.path.basename(sql_file))[0]
        print(f"Running and saving reference query: {name}")
        try:
            with open(sql_file, "r", encoding="utf-8") as f:
                query = f.read()
            df = pd.read_sql_query(query, conn)
            file_path = os.path.join(OUTPUT_DIR, f"{name}.pkl")
            df.to_pickle(file_path)
            print(f"✅ Saved {name} with {len(df)} rows to {file_path}")
        except Exception as e:
            print(f"❌ Error running {name}: {e}")

    conn.close()
    print("All reference results processed.")

if __name__ == "__main__":
    save_reference_queries_from_files()
