
    
    

select
    weather_location_id as unique_field,
    count(*) as n_records

from "memory"."main"."weather_locations"
where weather_location_id is not null
group by weather_location_id
having count(*) > 1


