
    
    



select forecast_timestamp_utc
from "memory"."main"."stg_hourly_weather"
where forecast_timestamp_utc is null


