with dim_movies as (
    select * from {{ ref('dim_movies') }}
)

select
    movie_id,
    movie_title,
    TRIM(f.value::STRING) as genre
from    dim_movies,
        LATERAL FLATTEN(input => genre_array) f
