
    
    

select
    hourly_weather_observation_id as unique_field,
    count(*) as n_records

from "memory"."main"."hourly_weather_observations"
where hourly_weather_observation_id is not null
group by hourly_weather_observation_id
having count(*) > 1


