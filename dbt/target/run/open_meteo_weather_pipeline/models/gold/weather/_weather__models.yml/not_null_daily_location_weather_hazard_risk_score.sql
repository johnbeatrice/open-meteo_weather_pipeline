
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select hazard_risk_score
from "memory"."main"."daily_location_weather"
where hazard_risk_score is null



  
  
      
    ) dbt_internal_test