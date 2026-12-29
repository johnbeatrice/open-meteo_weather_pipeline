
    
    



select dbt_updated_at_utc
from "memory"."main"."stg_hourly_weather"
where dbt_updated_at_utc is null


