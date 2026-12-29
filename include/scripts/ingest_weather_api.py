import os
import io
import json
from datetime import datetime
from dotenv import load_dotenv

import requests
import boto3
from botocore.exceptions import ClientError


def extract_and_insert_weather():
    """
    Fetches raw weather payloads from an API endpoint and lands the
    unaltered JSON object directly into the S3/Silo Bronze storage layer.
    """
    # load environment variables from .env file into program memory
    load_dotenv()

    # 1. Pipeline Constants & Context Configurations
    # This api url gets weather data for 11 cities across 2 shipping routes
    API_URL = "https://api.open-meteo.com/v1/forecast?latitude=35.02,35.08,35.2,35.47,38.63,40.48,36.17,39.74,41.26,41.59,41.52&longitude=-111.65,-106.65,-101.85,-97.52,-90.2,-89,-115.14,-104.99,-95.94,-93.62,-90.58&hourly=temperature_2m,precipitation,snowfall,snow_depth,weather_code,visibility,dew_point_2m,relative_humidity_2m,wind_speed_10m,wind_gusts_10m,wind_direction_10m&forecast_days=1"
    BUCKET_NAME = "warehouse"
    
    # Generate an audit timestamp for the directory partition structure (Year/Month/Day/Hour) (UTC)
    now = datetime.utcnow()
    # create partition path formatted like: year=2026/month=12/day=03/hour=09
    partition_path = now.strftime("year=%Y/month=%m/day=%d/hour=%H")
    filename = f"weather_la_to_chi_{now.strftime('%Y%m%d_%H%M%S')}.json"
    # full path example: 
    # s3://warehouse/bronze/weather_data/year=2026/month=11/day=11/hour=00/weather_la_to_chi_20261111_003520.json

    
    # Construct the final, scannable Bronze storage target path
    s3_target_key = f"bronze/weather_data/{partition_path}/{filename}"
    # The temp "_latest" path that the dbt staging model will read from
    s3_latest_target_key = "bronze/weather_data/_latest/weather_la_to_chi_latest.json"


    # print(f"🚀 Initializing API Extraction pipeline from: {API_URL}")
    print(f"🚀 Initializing API Extraction pipeline.")

    # 2. Fetch data from the API endpoint
    try:
        response = requests.get(API_URL, timeout=10)
        response.raise_for_status()  # Throws an exception for 4xx or 5xx HTTP error codes
        
        # Assign the returned JSON payload directly to a variable
        raw_weather_json = response.json()
        print("✅ API payload successfully retrieved.")
        
    except requests.exceptions.RequestException as e:
        print(f"❌ ERROR: Failed to extract data from weather API endpoint. Details: {e}")
        raise

    # 3. Initialize the S3/Silo client connection using standard platform environment mappings
    # It reads standard AWS keys automatically, but explicitly overrides endpoints for local development
    s3_client = boto3.client(
        "s3",
        endpoint_url=os.getenv("S3_ENDPOINT", "http://localhost:9000"),
        aws_access_key_id=os.getenv("MINIO_ROOT_USER"),
        aws_secret_access_key=os.getenv("MINIO_ROOT_PASSWORD"),
        region_name=os.getenv("AWS_REGION", "us-east-1"),
        config=boto3.session.Config(signature_version="s3v4")
    )

    # 4. Stream the variable into an in-memory JSON file block and upload it to the storage layer
    try:
        # # Convert the json variable into a prettified string and wrap it in a bytes buffer (simulating a file object)
        # json_file_buffer = io.BytesIO(json.dumps(raw_weather_json, indent=4).encode("utf-8"))
        
        # print(f"📦 Streaming object to storage target bucket: s3://{BUCKET_NAME}/{s3_target_key}")
        
        # # Upload the file stream directly to your S3 bucket path
        # s3_client.upload_fileobj(
        #     Fileobj=json_file_buffer,
        #     Bucket=BUCKET_NAME,
        #     Key=s3_target_key
        # )

         # 1. Write the historical archive file first
        s3_client.put_object(
            Bucket=BUCKET_NAME,
            Key=s3_target_key,
            # Body=raw_weather_json,
            Body=json.dumps(raw_weather_json).encode("utf-8"),
            ContentType="application/json"
        )
    
        # 2. write to the _latest path that the dbt staging model will read from
        s3_client.copy_object(
            Bucket=BUCKET_NAME,
            CopySource={"Bucket": BUCKET_NAME, "Key": s3_target_key},
            Key=s3_latest_target_key
        )
        print("🎉 SUCCESS: Raw weather file successfully materialized into Bronze layer.")
        
    except ClientError as e:
        print(f"❌ ERROR: Failed to stream object into the S3 storage architecture. Details: {e}")
        raise

# Confirm that file was uploaded to s3 bucket successfully
    try:
        # This only checks metadata—it is incredibly fast and cheap
        response = s3_client.head_object(Bucket=BUCKET_NAME, Key=s3_target_key)
        print(f"✅ Success! File exists. Size: {response['ContentLength']} bytes.")
    
    except ClientError as e:
        # If the server responds with a 404, the file isn't there
        if e.response["ResponseMetadata"]["HTTPStatusCode"] == 404:
            print("❌ File does not exist in the bucket.")
        else:
            # Something else went wrong (e.g., bad credentials, network down)
            print(f"Error checking file: {e}")


if __name__ == "__main__":
    # Allows for direct testing from the terminal
    extract_and_insert_weather()
