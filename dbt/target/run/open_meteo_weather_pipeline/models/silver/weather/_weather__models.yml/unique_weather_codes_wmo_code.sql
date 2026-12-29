
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    wmo_code as unique_field,
    count(*) as n_records

from "memory"."main"."weather_codes"
where wmo_code is not null
group by wmo_code
having count(*) > 1



  
  
      
    ) dbt_internal_test