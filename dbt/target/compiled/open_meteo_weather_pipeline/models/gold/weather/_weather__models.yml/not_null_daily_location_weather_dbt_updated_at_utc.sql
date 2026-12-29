
    
    



select dbt_updated_at_utc
from "memory"."main"."daily_location_weather"
where dbt_updated_at_utc is null


