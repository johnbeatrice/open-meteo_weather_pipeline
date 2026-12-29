
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        time_of_day as value_field,
        count(*) as n_records

    from "memory"."main"."daily_location_weather"
    group by time_of_day

)

select *
from all_values
where value_field not in (
    'Night','Morning','Afternoon','Evening'
)



  
  
      
    ) dbt_internal_test