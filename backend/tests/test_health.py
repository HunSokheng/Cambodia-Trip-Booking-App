from fastapi.testclient import TestClient
from app.main import app


def test_liveness():
    with TestClient(app) as client:
        response = client.get("/health/live")
    assert response.status_code == 200
    assert response.json() == {"status": "alive"}


def test_catalog_does_not_publish_unpublished_records():
    with TestClient(app) as client:
        response = client.get("/v1/trips")
    assert response.status_code == 200
    assert response.json() == []
