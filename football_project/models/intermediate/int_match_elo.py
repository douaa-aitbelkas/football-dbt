import pandas as pd

K = 30            # coefficient K
INITIAL = 1500.0  # Elo initial de toute nouvelle sélection


def model(dbt, session):
    dbt.config(materialized="table")

    matches = dbt.ref("int_matches").df()
    matches = matches.sort_values(["match_date", "match_key"]).reset_index(drop=True)

    ratings = {}
    rows = []
    for m in matches.itertuples(index=False):
        home = ratings.get(m.home_team, INITIAL)
        away = ratings.get(m.away_team, INITIAL)

        # résultat attendu de l'équipe à domicile, sans bonus de terrain
        expected_home = 1.0 / (1.0 + 10 ** ((away - home) / 400.0))

        if m.home_score > m.away_score:
            score_home = 1.0
        elif m.home_score < m.away_score:
            score_home = 0.0
        else:
            score_home = 0.5

        delta = K * (score_home - expected_home)
        ratings[m.home_team] = home + delta
        ratings[m.away_team] = away - delta

        rows.append((m.match_key, home, away, home + delta, away - delta, expected_home))

    return pd.DataFrame(
        rows,
        columns=[
            "match_key",
            "home_elo_pre",
            "away_elo_pre",
            "home_elo_post",
            "away_elo_post",
            "home_expected_score",
        ],
    )
