





with validation_errors as (

    select
        weather_location_id, observation_date_utc
    from "memory"."main"."historical_location_weather_extremes"
    group by weather_location_id, observation_date_utc
    having count(*) > 1

)

select *
from validation_errors


