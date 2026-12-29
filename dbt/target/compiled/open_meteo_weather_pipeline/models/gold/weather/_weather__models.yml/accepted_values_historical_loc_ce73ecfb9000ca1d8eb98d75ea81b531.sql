
    
    

with all_values as (

    select
        worst_daily_hazard_severity as value_field,
        count(*) as n_records

    from "memory"."main"."historical_location_weather_extremes"
    group by worst_daily_hazard_severity

)

select *
from all_values
where value_field not in (
    'Normal','Caution','Severe'
)


