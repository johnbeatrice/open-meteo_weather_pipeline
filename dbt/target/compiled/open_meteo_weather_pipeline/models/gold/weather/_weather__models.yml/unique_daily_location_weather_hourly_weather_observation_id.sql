
    
    

select
    hourly_weather_observation_id as unique_field,
    count(*) as n_records

from "memory"."main"."daily_location_weather"
where hourly_weather_observation_id is not null
group by hourly_weather_observation_id
having count(*) > 1


