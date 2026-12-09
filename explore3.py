import duckdb

con = duckdb.connect("football.duckdb", read_only=True)

def show(titre, cur):
    cols = [d[0] for d in cur.description]
    rows = cur.fetchall()
    print("\n== " + titre)
    print(" | ".join(cols))
    for r in rows:
        print(" | ".join(str(x) for x in r))
    if not rows:
        print("(aucune ligne)")

# 1) Le doublon
show("DOUBLON : lignes concernées", con.execute("""
    SELECT r.* FROM raw.results r
    JOIN (SELECT date, home_team, away_team FROM raw.results
          GROUP BY 1,2,3 HAVING COUNT(*) > 1) d
      ON r.date = d.date AND r.home_team = d.home_team AND r.away_team = d.away_team
"""))

# 2) Le tir au but sans match
orph = con.execute("""
    SELECT s.* FROM raw.shootouts s
    LEFT JOIN raw.results r
      ON s.date = r.date AND s.home_team = r.home_team AND s.away_team = r.away_team
    WHERE r.date IS NULL
""")
cols = [d[0] for d in orph.description]
rows = orph.fetchall()
print("\n== TIR AU BUT SANS MATCH")
print(" | ".join(cols))
for row in rows:
    print(" | ".join(str(x) for x in row))
    d, h, a = row[0], row[1], row[2]
    show("Matchs de results proches (3 jours) avec une de ces équipes", con.execute("""
        SELECT * FROM raw.results
        WHERE date BETWEEN CAST(? AS DATE) - INTERVAL 3 DAY
                       AND CAST(? AS DATE) + INTERVAL 3 DAY
          AND (home_team IN (?, ?) OR away_team IN (?, ?))
        ORDER BY date
    """, [d, d, h, a, h, a]))

con.close()