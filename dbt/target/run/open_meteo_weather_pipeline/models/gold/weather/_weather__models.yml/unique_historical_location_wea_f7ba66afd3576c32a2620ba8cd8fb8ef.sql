
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    historical_location_extreme_id as unique_field,
    count(*) as n_records

from "memory"."main"."historical_location_weather_extremes"
where historical_location_extreme_id is not null
group by historical_location_extreme_id
having count(*) > 1



  
  
      
    ) dbt_internal_test