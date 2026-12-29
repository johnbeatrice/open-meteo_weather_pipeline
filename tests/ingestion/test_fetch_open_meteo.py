import json
from datetime import datetime, timezone
from unittest.mock import MagicMock, patch
import pytest
import requests

# Update this import to match your exact module & entry-point function name
from include.ingestion.extract_weather_api import run_ingestion


@pytest.fixture
def sample_open_meteo_payload():
    """Minimal valid Open-Meteo JSON response structure."""
    return [
        {
            "latitude": 34.05,
            "longitude": -118.24,
            "elevation": 89.0,
            "timezone": "GMT",
            "hourly": {
                "time": ["2026-12-20T00:00", "2026-12-20T01:00"],
                "temperature_2m": [18.5, 17.9],
                "precipitation": [0.0, 0.0],
                "weather_code":,
            },
        }
    ]


@patch("include.ingestion.extract_weather_api.boto3.client")
@patch("include.ingestion.extract_weather_api.requests.get")
def test_run_ingestion_dual_writes_archive_and_latest(
    mock_get, mock_boto_client, sample_open_meteo_payload, monkeypatch
):
    """Verifies API data is uploaded to both the Hive-partitioned archive path and _latest pointer."""
    monkeypatch.setenv("MINIO_ROOT_USER", "testuser")
    monkeypatch.setenv("MINIO_ROOT_PASSWORD", "testpass")
    monkeypatch.setenv("S3_ENDPOINT", "localhost:9000")

    # Mock HTTP response from Open-Meteo
    mock_response = MagicMock()
    mock_response.status_code = 200
    mock_response.json.return_value = sample_open_meteo_payload
    mock_response.raise_for_status.return_value = None
    mock_get.return_value = mock_response

    # Mock S3 client
    mock_s3 = MagicMock()
    mock_boto_client.return_value = mock_s3

    run_ingestion()

    # Verify API was called
    mock_get.assert_called_once()

    # Verify S3 put_object wrote valid JSON to the warehouse bucket
    assert mock_s3.put_object.called, "Expected s3.put_object to write raw JSON to Bronze."
    put_kwargs = mock_s3.put_object.call_args.kwargs
    assert put_kwargs["Bucket"] == "warehouse"
    assert "bronze/weather_data/" in put_kwargs["Key"]
    assert json.loads(put_kwargs["Body"]) == sample_open_meteo_payload

    # Verify either a second put_object or copy_object updated the _latest pointer
    wrote_latest_via_put = any(
        "_latest/" in call.kwargs.get("Key", "")
        for call in mock_s3.put_object.call_args_list
    )
    wrote_latest_via_copy = any(
        "_latest/" in call.kwargs.get("Key", "")
        for call in mock_s3.copy_object.call_args_list
    )
    assert wrote_latest_via_put or wrote_latest_via_copy, (
        "Expected dual-write to update the _latest/ pointer file in MinIO."
    )


@patch("include.ingestion.extract_weather_api.boto3.client")
@patch("include.ingestion.extract_weather_api.requests.get")
def test_run_ingestion_raises_on_api_failure(mock_get, mock_boto_client, monkeypatch):
    """Ensures HTTP errors bubble up so Airflow marks the task failed and triggers retries."""
    monkeypatch.setenv("MINIO_ROOT_USER", "testuser")
    monkeypatch.setenv("MINIO_ROOT_PASSWORD", "testpass")
    monkeypatch.setenv("S3_ENDPOINT", "localhost:9000")

    mock_response = MagicMock()
    mock_response.raise_for_status.side_effect = requests.exceptions.HTTPError("503 Server Error")
    mock_get.return_value = mock_response

    mock_s3 = MagicMock()
    mock_boto_client.return_value = mock_s3

    with pytest.raises(requests.exceptions.HTTPError):
        run_ingestion()

    # Ensure no empty or broken file was uploaded to S3 when the API failed
    mock_s3.put_object.assert_not_called()
