
    
    



select dbt_updated_at_utc
from "memory"."main"."historical_location_weather_extremes"
where dbt_updated_at_utc is null


