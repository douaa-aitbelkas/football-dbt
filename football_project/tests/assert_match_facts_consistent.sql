-- Test métier : buts cohérents et une seule issue par match.
select match_key
from {{ ref('fact_match') }}
where total_goals <> home_score + away_score
   or goal_difference <> home_score - away_score
   or is_home_win + is_draw + is_away_win <> 1
   or home_score < 0
   or away_score < 0
