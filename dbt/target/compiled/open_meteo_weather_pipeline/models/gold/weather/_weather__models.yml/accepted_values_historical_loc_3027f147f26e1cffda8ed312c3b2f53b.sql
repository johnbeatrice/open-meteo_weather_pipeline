
    
    

with all_values as (

    select
        season as value_field,
        count(*) as n_records

    from "memory"."main"."historical_location_weather_extremes"
    group by season

)

select *
from all_values
where value_field not in (
    'Winter','Spring','Summer','Fall'
)


