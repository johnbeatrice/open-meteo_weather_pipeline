from datetime import datetime, timedelta
from airflow.decorators import dag, task
from airflow.providers.standard.operators.bash import BashOperator
import os
from airflow.providers.docker.operators.docker import DockerOperator


DBT_PROJECT_DIR = "/opt/airflow/dbt"

default_args = {
    "owner": "data-engineering",
    "depends_on_past": False,
    "retries": 2,
    "retry_delay": timedelta(minutes=2),
}


@dag(
    dag_id="weather_pipeline",
    description="Ingests Open-Meteo hourly weather data to MinIO Bronze and transforms Staging, Silver, and Gold Parquet layers via dbt-duckdb.",
    default_args=default_args,
    start_date=datetime(2026, 12, 1),
    schedule="@hourly",  # Adjust to "@daily" or "0 */6 * * *" depending on forecast cadence
    catchup=False,
    max_active_runs=1,
    tags=["weather", "dbt", "duckdb", "freight"],
)

def weather_pipeline():
    @task(task_id="ingest_open_meteo_to_bronze")
    def ingest_weather():
        """
        Fetches hourly forecast data for LA-to-Chicago waypoints from Open-Meteo
        and writes both a Hive-partitioned archive JSON and the _latest file to MinIO.
        """
        # Import inside task so DAG parsing stays lightweight
        from include.scripts.ingest_weather_api import extract_and_insert_weather

        return extract_and_insert_weather()

   
    # 1. Staging: Materializes in-memory table & runs ingestion contract tests
    # 2. Silver: Loads wmo_weather_codes seed + builds & tests 3NF Silver Parquet models
    # 3. Gold: Builds & tests denormalized daily weather + Hive-partitioned historical extremes
    # dbt_all_layers = BashOperator(
    #     task_id="dbt_build_all_layers",
    #     bash_command=(
    #         bash_command=f"cd {DBT_PROJECT_DIR} && dbt build --select +gold.weather",
    #     ),
    # )

    dbt_all_layers = DockerOperator(
    task_id="dbt_build_all_layers",
    image="custom-dbt:latest",
    command="dbt build --select +gold.weather",
    network_mode="my-docker-network",
    auto_remove="force",
    mount_tmp_dir=False,
    environment={
            "MINIO_ROOT_USER": os.getenv("MINIO_ROOT_USER", ""),
            "MINIO_ROOT_PASSWORD": os.getenv("MINIO_ROOT_PASSWORD", ""),
            "S3_ENDPOINT": "silo-warehouse:9000",
        },
)

    # Define pipeline execution order
    ingest_weather() >> dbt_all_layers


weather_pipeline()
