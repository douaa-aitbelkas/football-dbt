-- Test métier : l'Elo est un jeu à somme nulle (ce que gagne une équipe, l'autre le perd).
select match_key
from {{ ref('fact_match') }}
where abs((home_elo_post - home_elo_pre) + (away_elo_post - away_elo_pre)) > 0.0001
   or home_expected_score < 0
   or home_expected_score > 1
