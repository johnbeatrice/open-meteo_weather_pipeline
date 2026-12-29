
    
    

with all_values as (

    select
        driving_hazard_severity as value_field,
        count(*) as n_records

    from "memory"."main"."daily_location_weather"
    group by driving_hazard_severity

)

select *
from all_values
where value_field not in (
    'Normal','Caution','Severe'
)


