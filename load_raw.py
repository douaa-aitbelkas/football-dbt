import duckdb

con = duckdb.connect("football.duckdb")
con.execute("CREATE SCHEMA IF NOT EXISTS raw")

for name in ["results", "shootouts", "goalscorers", "former_names"]:
    con.execute(f"""
        CREATE OR REPLACE TABLE raw.{name} AS
        SELECT * FROM read_csv_auto('raw_data/{name}.csv',
                                    header=true, nullstr='NA')
    """)
    n = con.execute(f"SELECT COUNT(*) FROM raw.{name}").fetchone()[0]
    print(f"raw.{name} : {n} lignes")

con.close()