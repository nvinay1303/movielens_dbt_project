-- this overrides any config specfied; this is considered an incremental table; defined at script elvel
{{
    config(
        materialized = 'incremental',
        on_schema_change = 'fail'
    )
}}

with src_ratings as (

    select * from {{ref('src_ratings')}}

)

select    
    user_id,
    movie_id,
    rating,
    rating_timestamp

from src_ratings
where rating is not null

-- allows insertion/updation of data based on changes in the source (base) table
-- Only bring in rows newer than the latest timestamp already in the table.
{% if is_incremental() %} --This block only runs on subsequent executions (not on the very first run when the table doesn't exist yet)
    and rating_timestamp>(select MAX(rating_timestamp) from {{this}}) --  {{this}} refers to the current model's table in the database (i.e., the already-existing destination table).
{% endif %}