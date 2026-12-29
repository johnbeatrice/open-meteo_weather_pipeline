
      create or replace view "memory"."main"."weather_locations__dbt_int" as (
        select * from read_parquet('s3://warehouse/silver/weather_data/weather_locations.parquet', union_by_name=False)
        -- if relation is empty, filter by all columns having null values
        
      );
    