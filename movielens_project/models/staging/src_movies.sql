with raw_movies as (
    select *
    from {{source('movielens', 'r_movies')}}
)

select 
        movieId as movie_id,
        title as movie_name,
        genres
from raw_movies