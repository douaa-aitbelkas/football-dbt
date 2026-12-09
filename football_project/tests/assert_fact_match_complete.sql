-- Test métier : aucun match perdu entre la couche intermediate et la table de faits.
select 1
where (select count(*) from {{ ref('fact_match') }})
   <> (select count(*) from {{ ref('int_matches') }})
