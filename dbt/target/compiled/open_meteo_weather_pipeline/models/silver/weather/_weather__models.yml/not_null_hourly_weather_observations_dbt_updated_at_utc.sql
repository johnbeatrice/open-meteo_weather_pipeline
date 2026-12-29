
    
    



select dbt_updated_at_utc
from "memory"."main"."hourly_weather_observations"
where dbt_updated_at_utc is null


