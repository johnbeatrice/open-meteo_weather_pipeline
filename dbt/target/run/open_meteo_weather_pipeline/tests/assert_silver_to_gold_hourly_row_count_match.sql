
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with silver_count as (
    select count(*) as cnt from "memory"."main"."hourly_weather_observations"
),

gold_count as (
    select count(*) as cnt from "memory"."main"."daily_location_weather"
)

select
    silver_count.cnt as silver_rows,
    gold_count.cnt as gold_rows
from silver_count
cross join gold_count
where silver_count.cnt != gold_count.cnt
  
  
      
    ) dbt_internal_test