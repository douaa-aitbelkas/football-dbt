import duckdb

con = duckdb.connect("football.duckdb", read_only=True)
con.execute("""
    COPY (
        SELECT team AS team_name,
               COUNT(*) AS matches,
               MIN(year(CAST(date AS DATE))) AS first_year,
               MAX(year(CAST(date AS DATE))) AS last_year,
               '' AS confederation
        FROM (SELECT date, home_team AS team FROM raw.results
              UNION ALL
              SELECT date, away_team FROM raw.results)
        GROUP BY team
        ORDER BY matches DESC
    ) TO 'teams.csv' (HEADER, DELIMITER ',')
""")
con.close()
print("teams.csv créé")