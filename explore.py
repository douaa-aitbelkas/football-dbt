import duckdb

con = duckdb.connect("football.duckdb", read_only=True)

def show(titre, sql, max_rows=40):
    cur = con.execute(sql)
    cols = [d[0] for d in cur.description]
    rows = cur.fetchall()
    print("\n== " + titre)
    print(" | ".join(cols))
    for r in rows[:max_rows]:
        print(" | ".join(str(x) for x in r))
    if len(rows) > max_rows:
        print(f"... ({len(rows)} lignes au total)")

# --- Table results ---
show("Q1 Période et nombre de matchs",
     "SELECT MIN(date), MAX(date), COUNT(*) FROM raw.results")
show("Q2 Date du dernier match avec un score",
     "SELECT MAX(date) FROM raw.results WHERE home_score IS NOT NULL")
show("Q3 Matchs sans score (nombre, première et dernière date)",
     "SELECT COUNT(*), MIN(date), MAX(date) FROM raw.results "
     "WHERE home_score IS NULL OR away_score IS NULL")
show("Q4 Groupes de doublons (même date, mêmes équipes)",
     "SELECT COUNT(*) FROM (SELECT 1 FROM raw.results "
     "GROUP BY date, home_team, away_team HAVING COUNT(*) > 1)")
show("Q5 Nombre de sélections distinctes",
     "SELECT COUNT(DISTINCT t) FROM (SELECT home_team t FROM raw.results "
     "UNION SELECT away_team FROM raw.results)")
show("Q6 Nombre de tournois distincts",
     "SELECT COUNT(DISTINCT tournament) FROM raw.results")
show("Q7 Les 15 tournois les plus fréquents",
     "SELECT tournament, COUNT(*) n FROM raw.results GROUP BY 1 ORDER BY 2 DESC LIMIT 15")
show("Q8 Part des matchs amicaux (%)",
     "SELECT ROUND(100.0 * SUM(CASE WHEN tournament = 'Friendly' THEN 1 ELSE 0 END) "
     "/ COUNT(*), 1) FROM raw.results")
show("Q9 Matchs sur terrain neutre ou non",
     "SELECT neutral, COUNT(*) FROM raw.results GROUP BY 1")
show("Q10 Matchs par décennie",
     "SELECT (year(CAST(date AS DATE)) // 10) * 10 AS decennie, COUNT(*) AS matchs "
     "FROM raw.results GROUP BY 1 ORDER BY 1")
show("Q11 Sélections actives par décennie",
     "SELECT (year(CAST(date AS DATE)) // 10) * 10 AS decennie, COUNT(DISTINCT team) AS selections "
     "FROM (SELECT date, home_team AS team FROM raw.results "
     "UNION ALL SELECT date, away_team FROM raw.results) GROUP BY 1 ORDER BY 1")

# --- Autres tables ---
show("Q12 Anciens noms (former_names)",
     "SELECT * FROM raw.former_names")
show("Q13 Séances de tirs au but",
     "SELECT COUNT(*) FROM raw.shootouts")
show("Q14 Tirs au but sans match correspondant dans results",
     "SELECT COUNT(*) FROM raw.shootouts s LEFT JOIN raw.results r "
     "ON s.date = r.date AND s.home_team = r.home_team AND s.away_team = r.away_team "
     "WHERE r.date IS NULL")
show("Q15 Buteurs : lignes, penalties, buts contre son camp",
     "SELECT COUNT(*), SUM(CASE WHEN penalty THEN 1 ELSE 0 END), "
     "SUM(CASE WHEN own_goal THEN 1 ELSE 0 END) FROM raw.goalscorers")
show("Q16 Matchs de goalscorers sans correspondance dans results",
     "SELECT COUNT(*) FROM (SELECT DISTINCT date, home_team, away_team FROM raw.goalscorers) g "
     "LEFT JOIN raw.results r ON g.date = r.date AND g.home_team = r.home_team "
     "AND g.away_team = r.away_team WHERE r.date IS NULL")

con.close()