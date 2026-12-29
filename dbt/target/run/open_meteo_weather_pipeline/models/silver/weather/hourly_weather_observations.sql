
      create or replace view "memory"."main"."hourly_weather_observations__dbt_int" as (
        select * from read_parquet('s3://warehouse/silver/weather_data/hourly_weather_observations.parquet', union_by_name=False)
        -- if relation is empty, filter by all columns having null values
        
      );
    