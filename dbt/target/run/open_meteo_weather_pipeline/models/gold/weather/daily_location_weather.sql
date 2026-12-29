
      create or replace view "memory"."main"."daily_location_weather__dbt_int" as (
        select * from read_parquet('s3://warehouse/gold/weather_data/daily_location_weather.parquet', union_by_name=False)
        -- if relation is empty, filter by all columns having null values
        
      );
    