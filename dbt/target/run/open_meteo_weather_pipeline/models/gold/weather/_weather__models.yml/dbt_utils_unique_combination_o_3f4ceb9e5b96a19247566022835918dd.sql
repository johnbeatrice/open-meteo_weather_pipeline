
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  





with validation_errors as (

    select
        weather_location_id, observation_date_utc
    from "memory"."main"."historical_location_weather_extremes"
    group by weather_location_id, observation_date_utc
    having count(*) > 1

)

select *
from validation_errors



  
  
      
    ) dbt_internal_test