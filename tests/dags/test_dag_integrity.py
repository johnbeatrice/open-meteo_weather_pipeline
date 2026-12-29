import pytest
from airflow.models import DagBag


@pytest.fixture(scope="session")
def dag_bag():
    """Loads all DAGs from the dags/ directory once per test session."""
    return DagBag(dag_folder="dags/", include_examples=False)


def test_no_import_errors(dag_bag):
    """Fails if any DAG file has syntax errors, broken imports, or cycle errors."""
    assert len(dag_bag.import_errors) == 0, f"DAG import errors: {dag_bag.import_errors}"


def test_dags_loaded(dag_bag):
    """Ensures at least one DAG is discovered in dags/."""
    assert len(dag_bag.dags) > 0, "No DAGs were loaded from dags/"


def test_dag_metadata_standards(dag_bag):
    """Enforces production hygiene: non-default owner, UI tags, catchup=False, and retries."""
    for dag_id, dag in dag_bag.dags.items():
        assert dag.owner != "airflow", f"DAG '{dag_id}' must not use the default 'airflow' owner."
        assert len(dag.tags) > 0, f"DAG '{dag_id}' must define at least one UI tag."
        assert dag.catchup is False, f"DAG '{dag_id}' should have catchup=False."
        for task in dag.tasks:
            assert task.retries >= 1, f"Task '{task.task_id}' in '{dag_id}' must configure retries."


def test_weather_pipeline_structure(dag_bag):
    """Verifies task presence and upstream/downstream dependency order for weather_pipeline."""
    dag = dag_bag.get_dag("weather_pipeline")
    assert dag is not None, "weather_pipeline DAG not found in DagBag."

    task_ids = {task.task_id for task in dag.tasks}
    assert "ingest_open_meteo_to_bronze" in task_ids

    ingest_task = dag.get_task("ingest_open_meteo_to_bronze")
    assert len(ingest_task.downstream_task_ids) >= 1, (
        "ingest_open_meteo_to_bronze must trigger downstream dbt transformation tasks."
    )
