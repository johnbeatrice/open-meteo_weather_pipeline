
    
    

select
    weather_forecast_pk as unique_field,
    count(*) as n_records

from "memory"."main"."stg_hourly_weather"
where weather_forecast_pk is not null
group by weather_forecast_pk
having count(*) > 1


