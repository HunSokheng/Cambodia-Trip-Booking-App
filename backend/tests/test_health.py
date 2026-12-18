from fastapi.testclient import TestClient
from app.main import app


def test_liveness():
    with TestClient(app) as client:
        response = client.get("/health/live")
    assert response.status_code == 200
    assert response.json() == {"status": "alive"}


def test_readiness():
    with TestClient(app) as client:
        response = client.get("/health/ready")
    assert response.status_code == 200
    assert response.json() == {"status": "ready"}


def test_auth_register_and_login():
    with TestClient(app) as client:
        email = "api-test@example.org"
        client.post("/v1/auth/register", json={
            "email": email, "full_name": "Test Traveller", "password": "A-Long-Test-Password-2026"
        })
        response = client.post("/v1/auth/login", json={
            "email": email, "password": "A-Long-Test-Password-2026"
        })
        assert response.status_code == 200
        token = response.json()["access_token"]
        profile = client.get("/v1/me", headers={"Authorization": f"Bearer {token}"})
        assert profile.status_code == 200
        assert profile.json()["email"] == email


def test_catalog_does_not_publish_unpublished_records():
    with TestClient(app) as client:
        response = client.get("/v1/trips")
    assert response.status_code == 200
    assert response.json() == []
