
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    weather_location_id as unique_field,
    count(*) as n_records

from "memory"."main"."weather_locations"
where weather_location_id is not null
group by weather_location_id
having count(*) > 1



  
  
      
    ) dbt_internal_test