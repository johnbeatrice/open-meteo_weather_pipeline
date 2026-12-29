
      create or replace view "memory"."main"."historical_location_weather_extremes__dbt_int" as (
        select * from read_parquet('s3://warehouse/gold/weather_data/historical_location_weather_extremes/*/*.parquet', union_by_name=False)
        -- if relation is empty, filter by all columns having null values
        
      );
    