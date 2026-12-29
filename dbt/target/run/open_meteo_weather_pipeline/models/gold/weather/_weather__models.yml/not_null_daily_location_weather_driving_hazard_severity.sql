
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select driving_hazard_severity
from "memory"."main"."daily_location_weather"
where driving_hazard_severity is null



  
  
      
    ) dbt_internal_test