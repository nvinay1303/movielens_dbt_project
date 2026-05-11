{{
    config(materialized = 'table')
}}

with fact_ratings as (
    select * from {{ref("fact_ratings")}}
),
seed_dates as (
    select * from {{ref("seed_movie_release_dates")}}
)

select 
    f.*,
    CASE WHEN d.release_date IS NULL THEN 'unknown' ELSE 'known' END as release_info_available

from    fact_ratings f
left join seed_dates d
on f.movie_id = d.movie_id