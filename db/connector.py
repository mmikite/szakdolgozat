import sqlite3

def get_connection(db_path="db/Chinook_Sqlite.sqlite"):
    try:
        conn = sqlite3.connect(db_path)
        conn.row_factory = sqlite3.Row
        return conn
    except Exception as e:
        print(f"Adatbázis-kapcsolat hiba: {e}")
        return None

def run_sql_script(conn, script_path):
    try:
        with open(script_path, 'r', encoding='utf-8') as file:
            sql_script = file.read()
        cursor = conn.cursor()
        cursor.execute(sql_script)
        rows = cursor.fetchall()
        for row in rows:
            print(dict(row))
        conn.commit()
        print(f"A script '{script_path}' sikeresen lefutott.")
    except Exception as e:
        print(f"Hiba a script futtatásakor: {e}")

if __name__ == "__main__":
    conn = get_connection()
    if conn:
        run_sql_script(conn, "sql/test_simple.sql")
        conn.close()
