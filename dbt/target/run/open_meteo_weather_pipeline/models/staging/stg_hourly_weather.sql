
      create or replace view "memory"."main"."stg_hourly_weather__dbt_int" as (
        select * from read_parquet('s3://warehouse/staging/weather_data/weather_la_to_chi_latest.parquet', union_by_name=False)
        -- if relation is empty, filter by all columns having null values
        
      );
    