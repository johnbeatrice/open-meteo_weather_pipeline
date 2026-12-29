
    
    



select dbt_updated_at_utc
from "memory"."main"."weather_codes"
where dbt_updated_at_utc is null


